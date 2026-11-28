/**
 * CHANGELOG (2025-11-29, by GitHub Copilot)
 * - Fixed: UI only shows attendance/rating from DB, never stale/pending state
 * - Fixed: No auto-select of course/date; user must choose
 * - Fixed: Null checks for selectedDate everywhere (prevents TypeError)
 * - Fixed: 'Changes pending...' only shows for real unsaved changes
 * - Fixed: After save, local state is cleared and indicator disappears
 * - Fixed: Frontend treats 404 from daily-performance as 'no data', not error
 * - Improved: UI always reflects DB, shows empty if no data
 */
import { useCallback, useEffect, useMemo, useState, useRef } from 'react';
import { useLanguage } from '@/LanguageContext';
import { Calendar as CalIcon, AlertCircle, CloudUpload } from 'lucide-react';
import { formatLocalDate, inferWeekStartsOnMonday } from '@/utils/date';
import { useDateTimeFormatter } from '@/contexts/DateTimeSettingsContext';
import type { Course, Student, TeachingScheduleEntry } from '@/types';
import apiClient from '@/api/api';
import { getPendingAttendanceSyncCount } from '@/features/attendance/utils/offlineAttendanceQueue';
import { periodsOutsideSchedule, recordedPeriodsOn, sheetPeriods } from '@/features/attendance/utils/outsideSchedule';
import { courseListedOn, courseTeachesOn, isSchoolDay } from '@/features/attendance/utils/courseSchedule';
import { useAttendanceSaveSync, type RawAttendanceRecord } from '../hooks/useAttendanceSaveSync';
import AttendanceCalendar from './AttendanceCalendar';
import AttendanceQuickActions from './AttendanceQuickActions';
import AttendanceAnalyticsSnapshot from './AttendanceAnalyticsSnapshot';
import AttendanceStudentList from './AttendanceStudentList';
import AttendancePerformanceModal from './AttendancePerformanceModal';
import AbsenceLimitsPanel from './AbsenceLimitsPanel';
import LessonLogCard from './LessonLogCard';
import LessonLogHistory from './LessonLogHistory';
import { getRuleKind } from '@/utils/categoryLabels';
import { isAbsence, isAbsenceDay } from '@/utils/attendanceRate';
import { aggregateDayStatuses } from '@/features/attendance/utils/dayStatus';
import { splitParticipationRules, type SpecialParticipationCategory } from '@/utils/participation';

// Removed hardcoded API_BASE_URL — all fetch calls now use apiClient which resolves
// the correct server URL dynamically and injects the Authorization header.

// Version marker to verify code reload (quiet unless debug)
const DEBUG_ATTENDANCE_LOGS = import.meta.env.DEV && false;
const debugAttendance = (...args: unknown[]) => {
  if (DEBUG_ATTENDANCE_LOGS) {
    console.warn('[AttendanceView]', ...args);
  }
};

debugAttendance('CODE VERSION: 2024-11-29-FIX-404-ERRORS - 404 error handling ACTIVE');

type Props = { courses: Course[]; students?: Student[] };

// Teaching schedule can arrive either as an array of entries or an object keyed by day.


type EvaluationRule = { category: string; weight?: number; deductionPercent?: number };
// A tick is stored as a daily-performance record; the grade counts ticks, not this score.
type SpecialParticipationOption = { category: SpecialParticipationCategory; scoreWhenChecked: number };

const SPECIAL_PARTICIPATION_OPTIONS: SpecialParticipationOption[] = [
  { category: 'No participation', scoreWhenChecked: 0 },
  { category: 'Minor participation (mobile usage)', scoreWhenChecked: 2 },
  { category: 'Minor participation', scoreWhenChecked: 4 },
];

const SPECIAL_PARTICIPATION_SCORE_MAP: Record<string, number> = SPECIAL_PARTICIPATION_OPTIONS.reduce(
  (acc, option) => ({ ...acc, [option.category]: option.scoreWhenChecked }),
  {}
);

const getSpecialParticipationScore = (category: string): number | null => {
  if (Object.prototype.hasOwnProperty.call(SPECIAL_PARTICIPATION_SCORE_MAP, category)) {
    return SPECIAL_PARTICIPATION_SCORE_MAP[category];
  }
  return null;
};

const ATTENDANCE_STATES = ['Present', 'Absent', 'Late', 'Excused'] as const;
type AttendanceState = typeof ATTENDANCE_STATES[number];
const isTrackedStatus = (status?: string): status is AttendanceState =>
  Boolean(status && ATTENDANCE_STATES.includes(status as AttendanceState));

const AttendanceView: React.FC<Props> = ({ courses, students }) => {



  const { t, language } = useLanguage();
  const { formatDate, formatMonthYear, formatWeekday } = useDateTimeFormatter();
  // Do not auto-select course/date until user chooses
  const [selectedDate, setSelectedDate] = useState<Date | null>(null);
  const [currentMonth, setCurrentMonth] = useState<Date>(new Date());
  const [selectedCourse, setSelectedCourse] = useState<number | ''>('');
  const [localCourses, setLocalCourses] = useState<Course[]>(courses || []);
  const [coursesWithEnrollment, setCoursesWithEnrollment] = useState<Set<number>>(new Set());
  // The course list holds only the courses taught on the selected day (today until one is
  // picked); ticked, it holds every course, for a make-up lesson outside the schedule.
  const [showAllCourses, setShowAllCourses] = useState(false);
  const [attendanceRecords, setAttendanceRecords] = useState<Record<string, string>>({});
  const [attendanceRecordIds, setAttendanceRecordIds] = useState<Record<string, number>>({}); // Track API record IDs
  const [dailyPerformance, setDailyPerformance] = useState<Record<string, number>>({});
  const [dailyPerformanceIds, setDailyPerformanceIds] = useState<Record<string, number>>({}); // Track API record IDs
  const [pendingPerformanceDeleteKeys, setPendingPerformanceDeleteKeys] = useState<Set<string>>(new Set());

  // Persisted state from backend (used to detect dirty/pending changes)
  const [persistedAttendanceRecords, setPersistedAttendanceRecords] = useState<Record<string, string>>({});
  const [persistedDailyPerformance, setPersistedDailyPerformance] = useState<Record<string, number>>({});

  const [evaluationCategories, setEvaluationCategories] = useState<EvaluationRule[]>([]);
  const [enrolledStudents, setEnrolledStudents] = useState<Student[]>([]);
  const [activeStudentIds, setActiveStudentIds] = useState<Set<number>>(new Set());
  const [toast, setToast] = useState<{ message: string; type: 'success' | 'error' } | null>(null);
  const [showPerformanceModal, setShowPerformanceModal] = useState(false);
  const [selectedStudentForPerformance, setSelectedStudentForPerformance] = useState<Student | null>(null);
  const [datesWithAttendance, setDatesWithAttendance] = useState<Set<string>>(new Set());
  const [expandedStudents, setExpandedStudents] = useState<Set<number>>(new Set());
  const [showPeriodBreakdown, setShowPeriodBreakdown] = useState(false);
  const [pendingSyncCount, setPendingSyncCount] = useState<number>(() => getPendingAttendanceSyncCount());
  // Bumped whenever the lesson-log card saves, so the course's lesson-log history reloads.
  const [lessonLogRefreshKey, setLessonLogRefreshKey] = useState(0);
  const handleLessonLogSaved = useCallback(() => setLessonLogRefreshKey((count) => count + 1), []);
  const todayStr = formatLocalDate(new Date());

  // Request deduplication - prevent concurrent duplicate requests
  const activeRequestsRef = useRef<Set<string>>(new Set());
  const courseDetailsFetchedRef = useRef<Set<number>>(new Set());
  const coursesFetchAttemptedRef = useRef(false);
  // debounce timer (currently unused in this refactor)
  // const attendanceFetchTimeoutRef = useRef<NodeJS.Timeout | undefined>(undefined);

  const dayNamesShort = useMemo(
    () => (t('dayNames') ? t('dayNames').split(',').map((day: string) => day.trim()) : ['Sun','Mon','Tue','Wed','Thu','Fri','Sat']),
    [t]
  );
  const weekStartsOnMonday = useMemo(
    () => inferWeekStartsOnMonday(dayNamesShort, language === 'el'),
    [dayNamesShort, language]
  );
  const selectedDateStr = useMemo(() => selectedDate ? formatLocalDate(selectedDate) : '', [selectedDate]);
  const isHistoricalMode = Boolean(selectedDateStr && selectedDateStr !== todayStr);
  const fullDayNames = useMemo(() => ['Sunday','Monday','Tuesday','Wednesday','Thursday','Friday','Saturday'], []);
  const localeOverride = language === 'el' ? 'el-GR' : 'en-US';

  const getWeekdayIndex = (d: Date) => {
    const weekday = d.getDay();
    return weekday === 0 ? 6 : weekday - 1;
  };

  useEffect(() => {
    const hydrateActiveStudentIds = async () => {
      if (Array.isArray(students) && students.length > 0) {
        setActiveStudentIds(new Set(students.filter((s) => s.is_active !== false).map((s) => s.id)));
        return;
      }

      try {
        // Trailing slash: SMS Lite answers the slash-less path with 404 (its SPA catch-all
        // matches before the router's slash redirect); the other editions redirect.
        const response = await apiClient.get('/students/?limit=1000');
        const payload = response.data;
        const items: Student[] = Array.isArray(payload)
          ? payload
          : Array.isArray(payload?.items)
            ? payload.items
            : [];
        setActiveStudentIds(new Set(items.filter((s) => s.is_active !== false).map((s) => s.id)));
      } catch (err) {
        console.error('[AttendanceView] Failed to hydrate active students map:', err);
        setActiveStudentIds(new Set());
      }
    };

    hydrateActiveStudentIds();
  }, [students]);

  useEffect(() => {
    const recallCourse = sessionStorage.getItem('attendance_recall_course');
    const recallDate = sessionStorage.getItem('attendance_recall_date');

    if (recallCourse) {
      const courseId = Number(recallCourse);
      if (Number.isFinite(courseId) && courseId > 0) {
        setSelectedCourse(courseId);
      }
    }

    if (recallDate) {
      const parsed = new Date(recallDate);
      if (!Number.isNaN(parsed.getTime())) {
        setSelectedDate(parsed);
        setCurrentMonth(new Date(parsed.getFullYear(), parsed.getMonth(), 1));
      }
    }

    sessionStorage.removeItem('attendance_recall_course');
    sessionStorage.removeItem('attendance_recall_date');
  }, []);


  const getScheduleEntriesForDate = useCallback((course: Course, dateObj: Date): TeachingScheduleEntry[] => {
    const matchesScheduleDay = (value: unknown, dateObjInner: Date) => {
      if (value === undefined || value === null) return false;
      const normalized = String(value).trim().toLowerCase();
      const weekdayIndex = getWeekdayIndex(dateObjInner);
      const dayName = fullDayNames[dateObjInner.getDay()];
      return (
        normalized === dayName.toLowerCase() ||
        normalized === dayName.slice(0, 3).toLowerCase() ||
        normalized === String(weekdayIndex)
      );
    };

    if (!course?.teaching_schedule) return [];
    const schedule = course.teaching_schedule as unknown;
    const entries: TeachingScheduleEntry[] = [];
    if (Array.isArray(schedule)) {
      (schedule as TeachingScheduleEntry[]).forEach((entry) => {
        if (entry && matchesScheduleDay(entry.day, dateObj)) {
          entries.push(entry);
        }
      });
    } else if (typeof schedule === 'object') {
      const weekday = fullDayNames[dateObj.getDay()];
      const keysToCheck = [weekday, weekday.toLowerCase(), String(getWeekdayIndex(dateObj))];
      keysToCheck.forEach((key) => {
        const value = (schedule as Record<string, TeachingScheduleEntry | undefined>)[key];
        if (value) {
          entries.push({ ...value, day: weekday });
        }
      });
    }
    return entries;
  }, [fullDayNames]);

  const periodCount = useMemo(() => {
    if (!selectedCourse || !selectedDate) return 1;
    const course = localCourses.find((c) => c.id === selectedCourse);
    if (!course) return 1;
    const entries = getScheduleEntriesForDate(course, selectedDate);
    if (!entries.length) return 1;
    const total = entries.reduce((sum: number, entry: TeachingScheduleEntry) => {
      const value = Number(entry.periods ?? entry.period_count ?? entry.count ?? 1);
      if (Number.isFinite(value) && value > 0) {
        return sum + value;
      }
      return sum + 1;
    }, 0);
    return total > 0 ? total : 1;
  }, [localCourses, selectedCourse, selectedDate, getScheduleEntriesForDate]);

  // Whether the schedule has the selected date at all (a course without a schedule has every day).
  const dayInSchedule = useMemo(() => {
    if (!selectedCourse || !selectedDate) return true;
    const course = localCourses.find((c) => c.id === selectedCourse);
    const sched = course?.teaching_schedule as unknown;
    if (!course || !sched) return true;
    const empty = Array.isArray(sched) ? sched.length === 0 : Object.keys(sched as object).length === 0;
    return empty || getScheduleEntriesForDate(course, selectedDate).length > 0;
  }, [localCourses, selectedCourse, selectedDate, getScheduleEntriesForDate]);

  // Plan todo 72: the sheet shows every period that holds a record on the date, also one the
  // schedule no longer gives it (those absences still count in the limits), marked as such.
  const recordedPeriods = useMemo(
    () => recordedPeriodsOn(attendanceRecords, selectedDateStr),
    [attendanceRecords, selectedDateStr]
  );
  const activePeriods = useMemo(() => sheetPeriods(periodCount, recordedPeriods), [periodCount, recordedPeriods]);
  const outsideSchedulePeriods = useMemo(
    () => periodsOutsideSchedule(activePeriods, periodCount, dayInSchedule).filter((p) => recordedPeriods.includes(p)),
    [activePeriods, periodCount, dayInSchedule, recordedPeriods]
  );
  const hasMultiplePeriods = activePeriods.length > 1;

  // Attendance key generator (moved above effects to avoid use-before-declare errors)
  const getAttendanceKey = useCallback((studentId: number, periodNumber = 1, dateStr = selectedDateStr) =>
    `${studentId}|${periodNumber}|${dateStr}`,
    [selectedDateStr]
  );

  useEffect(() => {
    setExpandedStudents(new Set());
  }, [selectedCourse, selectedDateStr, getAttendanceKey]);

  useEffect(() => {
    if (!hasMultiplePeriods) {
      setShowPeriodBreakdown(false);
    }
  }, [hasMultiplePeriods]);

  const showToast = (message: string, type: 'success' | 'error' = 'success') => {
    setToast({ message, type });
    setTimeout(() => setToast(null), 2500);
  };

  const translateStatusLabel = (status: string) => {
    switch (status) {
      case 'Present':
        return t('present') || 'Present';
      case 'Absent':
        return t('absent') || 'Absent';
      case 'Late':
        return t('late') || 'Late';
      case 'Excused':
        return t('excused') || 'Excused';
      default:
        return status;
    }
  };

  const statusBadgeClasses: Record<string, string> = {
    Present: 'border-green-200 bg-green-50 text-green-700',
    Absent: 'border-red-200 bg-red-50 text-red-700',
    Late: 'border-yellow-200 bg-yellow-50 text-yellow-700',
    Excused: 'border-blue-200 bg-blue-50 text-blue-700',
  };

  // Daily trackable categories - both EN and translated versions for matching
  const dailyTrackableCategories = useMemo(() => [
    'Class Participation', t('classParticipation'),
    'Homework/Assignments', 'Homework', t('homework'),
    'Lab Work', t('labWork'),
    'Continuous Assessment', t('continuousAssessment'),
    'Quizzes', t('quizzes'),
    'Project', t('project'),
    'Presentation', t('presentation'),
    ...SPECIAL_PARTICIPATION_OPTIONS.map((option) => option.category),
  ], [t]);

  // Helper function to translate category names
  const translateCategory = (category: string): string => {
    const categoryMap: Record<string, string> = {
      'Class Participation': t('classParticipation') || 'Class Participation',
      'Homework/Assignments': t('homework') || 'Homework/Assignments',
      'Homework': t('homework') || 'Homework',
      'Lab Work': t('labWork') || 'Lab Work',
      'Continuous Assessment': t('continuousAssessment') || 'Continuous Assessment',
      'Quizzes': t('quizzes') || 'Quizzes',
      'Project': t('project') || 'Project',
      'Presentation': t('presentation') || 'Presentation',
      'No participation': t('noParticipationOption') || 'No participation',
      'Minor participation': t('minorParticipationOption') || 'Minor participation',
      'Minor participation (mobile usage)': t('minorParticipationMobileOption') || 'Minor participation (mobile usage)',
    };
    return categoryMap[category] || category;
  };

  const getStudentPeriodStatuses = (studentId: number) => {
    const statuses: Record<number, string> = {};
    activePeriods.forEach((period) => {
      const value = attendanceRecords[getAttendanceKey(studentId, period)];
      if (value) {
        statuses[period] = value;
      }
    });
    return statuses;
  };

  const toggleStudentPeriods = (studentId: number) => {
    setExpandedStudents((prev) => {
      const next = new Set(prev);
      if (next.has(studentId)) {
        next.delete(studentId);
      } else {
        next.add(studentId);
      }
      return next;
    });
  };

  const isStudentExpanded = (studentId: number) => expandedStudents.has(studentId);

  const getAggregatedStatus = (studentId: number) => aggregateDayStatuses(Object.values(getStudentPeriodStatuses(studentId)));

  const clearPeriodAttendance = (studentId: number, periodNumber: number) => {
    setAttendanceRecords((prev) => {
      const next = { ...prev };
      delete next[getAttendanceKey(studentId, periodNumber)];
      return next;
    });
  };

  const clearStudentAttendance = (studentId: number) => {
    setAttendanceRecords((prev) => {
      const next = { ...prev };
      activePeriods.forEach((period) => {
        delete next[getAttendanceKey(studentId, period)];
      });
      return next;
    });
  };

  const clearPerformanceForStudents = (studentIds: number[]) => {
    if (!studentIds?.length) return;
    const keysToDelete: string[] = [];
    studentIds.forEach((studentId) => {
      evaluationCategories.forEach((rule) => {
        const key = `${studentId}-${rule.category}`;
        if (dailyPerformanceIds[key]) {
          keysToDelete.push(key);
        }
      });
    });

    setDailyPerformance((prev) => {
      const updated = { ...prev };
      studentIds.forEach((studentId) => {
        evaluationCategories.forEach((rule) => {
          const key = `${studentId}-${rule.category}`;
          delete updated[key];
        });
      });
      return updated;
    });

    if (keysToDelete.length > 0) {
      setPendingPerformanceDeleteKeys((prev) => {
        const next = new Set(prev);
        keysToDelete.forEach((key) => next.add(key));
        return next;
      });
    }
  };

  const clearPerformanceForStudent = (studentId: number) => {
    clearPerformanceForStudents([studentId]);
  };

  const applyAttendanceStatus = (studentId: number, status: string, periodNumber?: number) => {
    setAttendanceRecords((prev) => {
      const next = { ...prev };
      const targetPeriods = periodNumber ? [periodNumber] : activePeriods;
      targetPeriods.forEach((period) => {
        next[getAttendanceKey(studentId, period)] = status;
      });

      // A day the student attended no period of (Absent or Excused in each) takes no rating: its
      // ratings are cleared, the autosave deletes the saved ones (plan todo 78 point 2, the owner:
      // "clear ratings already saved for that day"; Absent alone until November 2026).
      if (isAbsence(status) && isAbsenceDay(activePeriods.map((period) => next[getAttendanceKey(studentId, period)]))) {
        clearPerformanceForStudent(studentId);
      }

      return next;
    });
  };

  useEffect(() => {
    if (!selectedCourse) { setEvaluationCategories([]); return; }
    try {
      const course = localCourses.find((c) => c.id === selectedCourse);
      const { rules, deductions } = splitParticipationRules(
        (course?.evaluation_rules as EvaluationRule[] | undefined) || [],
        (category) => getRuleKind(category, t),
      );
      const dailyCats = rules.filter((rule) =>
        dailyTrackableCategories.some((cat) => rule.category?.includes(cat) || rule.category?.toLowerCase?.().includes(cat.toLowerCase()))
      );
      const observations: EvaluationRule[] = SPECIAL_PARTICIPATION_OPTIONS
        .map((option) => ({ category: option.category, weight: 0, deductionPercent: deductions[option.category] }));
      setEvaluationCategories([...dailyCats, ...observations]);
    } catch {
      setEvaluationCategories([]);
    }
  }, [selectedCourse, localCourses, dailyTrackableCategories, t]);

  // Sync local courses with props (only on initial mount or when props change)
  useEffect(() => {
    if (Array.isArray(courses) && courses.length > 0) {
      setLocalCourses((prev) => {
        const prevIds = prev.map((c) => c.id).join(',');
        const nextIds = courses.map((c) => c.id).join(',');
        if (prev.length === courses.length && prevIds === nextIds) {
          return prev;
        }
        return courses;
      });
      return;
    }

    if (!Array.isArray(courses) || courses.length === 0) {
      if (coursesFetchAttemptedRef.current) {
        return;
      }
      coursesFetchAttemptedRef.current = true;

      const fetchCourses = async () => {
        try {
          const response = await apiClient.get('/courses/?limit=999');
          const data = response.data;
          const courseList = Array.isArray(data) ? data : data.items || [];
          if (courseList.length > 0) {
            debugAttendance('Fetched courses from API:', courseList);
            setLocalCourses(courseList);
          }
        } catch (err) {
          console.error('[AttendanceView] Error fetching courses from API:', err);
        }
      };

      fetchCourses();
    }
  }, [courses]);

  // Determine which courses have at least one enrolled student
  // Only run when courses list changes length (not on every mutation)
  // const coursesLength = localCourses?.length || 0;
  const courseIds = useMemo(() => localCourses?.map(c => c.id).join(',') || '', [localCourses]);

  useEffect(() => {
    const fetchEnrollments = async () => {
      if (!localCourses || localCourses.length === 0) { setCoursesWithEnrollment(new Set()); return; }

      // Only fetch if we have a new courseIds value and haven't fetched this combo yet
      const requestKey = `enrollments-${courseIds}`;
      if (activeRequestsRef.current.has(requestKey)) {
        return;
      }

      activeRequestsRef.current.add(requestKey);

      try {
        // The selector starts closed (an empty set) until the first check completes, so courses
        // with no active enrolled students are never offered. A re-check keeps the last known
        // set instead of emptying it: selecting a course fetches its details, which replaces
        // localCourses and re-runs this effect, and an empty set made the effect below clear
        // the course the teacher had just picked.

        // A course's is_active is a stored flag that is true exactly while it has an active
        // enrollment (backend/services/course_activation.py). That answers most of the question
        // without a request per course:
        //  - an inactive course has nobody to mark, so it is never asked about;
        //  - the active ones are offered at once, and the per-course check below then removes
        //    any whose enrolled students are all deactivated.
        // Asking about every course before offering any made the selector stay empty for
        // seconds when the server is far away (one request per course, three at a time).
        const candidates = localCourses.filter((c) => c.is_active !== false);
        const knownActive = candidates.filter((c) => c.is_active === true).map((c) => c.id);
        if (knownActive.length > 0) {
          setCoursesWithEnrollment((prev) => (prev.size > 0 ? prev : new Set(knownActive)));
        }

        // Use shorter timeout (5 seconds) per request to avoid long waits on slow enrollments API
        const BATCH_SIZE = 6;
        const results: Array<{ id: number; count: number }> = [];

        for (let i = 0; i < candidates.length; i += BATCH_SIZE) {
          const batch = candidates.slice(i, i + BATCH_SIZE);
          const batchResults = await Promise.all(batch.map(async (c) => {
            try {
              // Add a 5-second timeout to enrollment checks
              const controller = new AbortController();
              const timeoutId = setTimeout(() => controller.abort(), 5000);

              try {
                const r = await apiClient.get(`/enrollments/course/${c.id}/students`, {
                  signal: controller.signal,
                });
                clearTimeout(timeoutId);
                const arr = r.data;
                debugAttendance(`Enrollments for course ${c.id}:`, arr);
                // Accept both array and object-with-items
                if (Array.isArray(arr)) {
                  const activeCount = activeStudentIds.size > 0
                    ? arr.filter((student: Student) => activeStudentIds.has(student.id)).length
                    : arr.filter((student: Student) => student.is_active !== false).length;
                  return { id: c.id, count: activeCount };
                } else if (arr && Array.isArray(arr.items)) {
                  const activeCount = activeStudentIds.size > 0
                    ? arr.items.filter((student: Student) => activeStudentIds.has(student.id)).length
                    : arr.items.filter((student: Student) => student.is_active !== false).length;
                  return { id: c.id, count: activeCount };
                } else {
                  return { id: c.id, count: 0 };
                }
              } catch (fetchErr) {
                clearTimeout(timeoutId);
                if (fetchErr instanceof Error && fetchErr.name === 'AbortError') {
                  debugAttendance(`Enrollment fetch timeout for course ${c.id}`);
                } else {
                  console.error(`[AttendanceView] Error fetching enrollments for course ${c.id}:`, fetchErr);
                }
                return { id: c.id, count: 0 };
              }
            } catch (err) {
              console.error(`[AttendanceView] Unexpected error for course ${c.id}:`, err);
              return { id: c.id, count: 0 };
            }
          }));
          results.push(...batchResults);

          // Small delay between batches to avoid rate limiting
          if (i + BATCH_SIZE < candidates.length) {
            await new Promise(resolve => setTimeout(resolve, 100));
          }
        }

        // Only courses with active enrollments are valid for attendance entry.
        const ids = new Set<number>();
        results.forEach(({ id, count }) => { if (count > 0) ids.add(id); });
        debugAttendance('coursesWithEnrollment (final):', Array.from(ids));
        setCoursesWithEnrollment(ids);
      } catch (err) {
        console.error('[AttendanceView] Error in fetchEnrollments:', err);
        // Fail closed: a course must not be available for attendance until enrollment data is known.
        setCoursesWithEnrollment(new Set());
      } finally {
        activeRequestsRef.current.delete(requestKey);
      }
    };
    fetchEnrollments();
  }, [courseIds, localCourses, activeStudentIds]); // Also include localCourses to satisfy exhaustive-deps

  // Ensure selectedCourse is within the filtered list
  useEffect(() => {
    if (!selectedCourse) return;
    if (!coursesWithEnrollment.has(selectedCourse as number)) {
      const first = localCourses.find((c) => coursesWithEnrollment.has(c.id));
      setSelectedCourse(first ? first.id : '');
    }
  }, [coursesWithEnrollment, localCourses, selectedCourse]);

  // Auto-select first course when available
  useEffect(() => {
    // Do not auto-select course
    // Only set selectedCourse if user chooses
  }, [localCourses]);

  // Keep selected course up-to-date (teaching_schedule) by fetching details
  // Only run once when course is selected, not continuously
  useEffect(() => {
    const refreshSelectedCourse = async () => {
      if (!selectedCourse) return;
      const courseId = selectedCourse as number;
      if (courseDetailsFetchedRef.current.has(courseId)) return;

      try {
        const resp = await apiClient.get(`/courses/${courseId}`);
        const detail = resp.data;
        setLocalCourses((prev) => {
          const idx = prev.findIndex((c) => c.id === courseId);
          if (idx === -1) return prev;
          const next = [...prev];
          next[idx] = { ...next[idx], ...detail };
          return next;
        });
        courseDetailsFetchedRef.current.add(courseId);
      } catch { /* noop */ }
    };
    refreshSelectedCourse();
  }, [selectedCourse]); // Only depend on selectedCourse and fetched set

  // Load enrolled students for selected course
  useEffect(() => {
    const loadEnrolled = async () => {
      if (!selectedCourse) { setEnrolledStudents([]); return; }
      try {
        const resp = await apiClient.get(`/enrollments/course/${selectedCourse}/students`);
        const data = resp.data;
        const enrolled = Array.isArray(data) ? data : [];
        const activeEnrolled = activeStudentIds.size > 0
          ? enrolled.filter((student: Student) => activeStudentIds.has(student.id))
          : enrolled.filter((student: Student) => student.is_active !== false);
        setEnrolledStudents(activeEnrolled);
      } catch {
        setEnrolledStudents([]);
      }
    };
    loadEnrolled();
  }, [selectedCourse, activeStudentIds]);

  // Fetch dates with attendance records for the current month
  useEffect(() => {
    const fetchDatesWithAttendance = async () => {
      if (!selectedCourse) {
        setDatesWithAttendance(new Set());
        return;
      }

      const year = currentMonth.getFullYear();
      const month = currentMonth.getMonth() + 1;
      const startDate = `${year}-${String(month).padStart(2, '0')}-01`;
      const lastDay = new Date(year, month, 0).getDate();
      const endDate = `${year}-${String(month).padStart(2, '0')}-${String(lastDay).padStart(2, '0')}`;

      // Request deduplication key
      const requestKey = `dates-${selectedCourse}-${year}-${month}`;

      // Prevent duplicate concurrent requests
      if (activeRequestsRef.current.has(requestKey)) {
        console.warn('[AttendanceView] Skipping duplicate dates request:', requestKey);
        return;
      }

      activeRequestsRef.current.add(requestKey);

      try {
        const data = await apiClient.get(`/attendance/course/${selectedCourse}`, { params: { start_date: startDate, end_date: endDate } });
        const attData = Array.isArray(data) ? data : (data.data ? (Array.isArray(data.data) ? data.data : []) : []);
        if (Array.isArray(attData)) {
          // Extract unique, timezone-safe dates from attendance records
          const uniqueDates = new Set<string>();
          attData.forEach((record: RawAttendanceRecord & { date?: string | undefined }) => {
              if (!record?.date) return;
              uniqueDates.add(formatLocalDate(record.date));
            });
          setDatesWithAttendance(uniqueDates);
        }
      } catch (error) {
        console.error('Failed to fetch attendance dates:', error);
        setDatesWithAttendance(new Set());
      } finally {
        activeRequestsRef.current.delete(requestKey);
      }
    };

    fetchDatesWithAttendance();
  }, [selectedCourse, currentMonth]);

  const previousMonth = () => setCurrentMonth(new Date(currentMonth.getFullYear(), currentMonth.getMonth() - 1));
  const nextMonth = () => setCurrentMonth(new Date(currentMonth.getFullYear(), currentMonth.getMonth() + 1));

  const getDaysInMonth = (date: Date, startOnMonday: boolean) => {
    const year = date.getFullYear();
    const month = date.getMonth();
    const firstDay = new Date(year, month, 1);
    const lastDay = new Date(year, month + 1, 0);
    const days: (Date | null)[] = [];
    const offset = startOnMonday ? (firstDay.getDay() + 6) % 7 : firstDay.getDay();
    for (let i = 0; i < offset; i++) days.push(null);
    for (let d = 1; d <= lastDay.getDate(); d++) days.push(new Date(year, month, d));
    return days;
  };
  const days = useMemo(() => getDaysInMonth(currentMonth, weekStartsOnMonday), [currentMonth, weekStartsOnMonday]);
  const monthYear = formatMonthYear(currentMonth);

  const isToday = (date?: Date | null) => date ? date.toDateString() === new Date().toDateString() : false;
  const isSelected = (date?: Date | null) => date && selectedDate ? date.toDateString() === selectedDate.toDateString() : false;

  // Whether the date is a teaching day of the selected course (every school day without one)
  const isTeachingDay = (date?: Date | null) => {
    if (!date) return false;
    if (!selectedCourse) return isSchoolDay(date);
    return courseTeachesOn(localCourses.find((c) => c.id === selectedCourse), date);
  };

  // Any school day opens, also one the selected course does not teach on: picking it lists that
  // day's courses (see handleSelectDate).
  const isSelectableDay = (date?: Date | null) => Boolean(date && isSchoolDay(date));

  // The courses the list offers: those with enrolments that teach on the selected day (today
  // until a day is picked); a course without a schedule always. The selected course always
  // stays, so a date with records outside the schedule (plan todo 72) keeps its course.
  const listDateStr = formatLocalDate(selectedDate ?? new Date());
  // Noon, so the weekday name cannot shift a day in the time zone the settings choose.
  const listDay = useMemo(() => new Date(`${listDateStr}T12:00:00`), [listDateStr]);
  const listDayName = formatWeekday(listDay, localeOverride);
  const courseOptions = useMemo(
    () =>
      localCourses.filter(
        (c) =>
          coursesWithEnrollment.has(c.id) &&
          (showAllCourses || c.id === selectedCourse || courseListedOn(c, listDay))
      ),
    [localCourses, coursesWithEnrollment, showAllCourses, selectedCourse, listDay]
  );

  // A day the selected course does not teach on (and holds no records of it) clears the course,
  // so the list shows that day's courses. With every course listed, the course stays: a make-up
  // lesson is recorded on the day it took place.
  const handleSelectDate = (date: Date) => {
    setSelectedDate(date);
    if (!selectedCourse || showAllCourses) return;
    const course = localCourses.find((c) => c.id === selectedCourse);
    if (!courseTeachesOn(course, date) && !datesWithAttendance.has(formatLocalDate(date))) {
      setSelectedCourse('');
    }
  };

  const setAttendance = (studentId: number, status: string, periodNumber?: number) => {
    applyAttendanceStatus(studentId, status, periodNumber);
  };

  const selectAllAttendance = (status: string) => {
    setAttendanceRecords((prev) => {
      const next = { ...prev };
      const periods = activePeriods.length ? activePeriods : [1];
      (enrolledStudents || []).forEach((student) => {
        periods.forEach((period) => {
          next[getAttendanceKey(student.id, period)] = status;
        });
      });
      return next;
    });

    if (isAbsence(status)) {
      clearPerformanceForStudents((enrolledStudents || []).map((s) => s.id));
    }

    showToast((t('allStudentsMarked') || 'All students marked') + `: ${status}`, 'success');
  };

  const clearAllAttendance = () => {
    if (!enrolledStudents || enrolledStudents.length === 0) return;
    // Clear takes saved marks off as well since v1.18.74 (the autosave deletes them on the
    // server). One tap on the whole class's day is asked about first; a single student's
    // Clear is not.
    const periodsToClear = activePeriods.length ? activePeriods : [1];
    const studentsWithSavedMarks = enrolledStudents.filter((student) =>
      periodsToClear.some((period) => getAttendanceKey(student.id, period) in persistedAttendanceRecords)
    ).length;
    if (
      studentsWithSavedMarks > 0 &&
      !window.confirm(
        t('clearSavedConfirm', { count: studentsWithSavedMarks }) ||
          `Students with saved marks on this day: ${studentsWithSavedMarks}. Clear deletes their marks. Continue?`
      )
    ) {
      return;
    }
    setAttendanceRecords((prev) => {
      const next = { ...prev };
      const periods = activePeriods.length ? activePeriods : [1];
      enrolledStudents.forEach((student) => {
        periods.forEach((period) => {
          delete next[getAttendanceKey(student.id, period)];
        });
      });
      return next;
    });
  };

  const makeEmptyStatusCounts = () => {
    const counts: Record<string, number> = {};
    ATTENDANCE_STATES.forEach((status) => {
      counts[status] = 0;
    });
    return counts;
  };

  const attendanceAnalytics = useMemo(() => {
    const overall = makeEmptyStatusCounts();
    const perPeriod: Record<number, Record<string, number>> = {};
    activePeriods.forEach((period) => {
      perPeriod[period] = makeEmptyStatusCounts();
    });

    const studentsList = enrolledStudents || [];
    if (!studentsList.length) {
      return { overall, perPeriod, totalSlots: 0, recordedSlots: 0, pendingSlots: 0 };
    }

    let recordedSlots = 0;
    let pendingSlots = 0;

    studentsList.forEach((student) => {
      activePeriods.forEach((period) => {
        const key = getAttendanceKey(student.id, period);
        const status = attendanceRecords[key];
        if (isTrackedStatus(status)) {
          overall[status] += 1;
          perPeriod[period][status] += 1;
          recordedSlots += 1;
        } else {
          pendingSlots += 1;
        }
      });
    });

    const totalSlots = studentsList.length * activePeriods.length;

    return { overall, perPeriod, totalSlots, recordedSlots, pendingSlots };
  }, [attendanceRecords, enrolledStudents, activePeriods, getAttendanceKey]);

  const statusOrder = [...ATTENDANCE_STATES];
  const coveragePercent = attendanceAnalytics.totalSlots
    ? Math.round((attendanceAnalytics.recordedSlots / attendanceAnalytics.totalSlots) * 100)
    : 0;

  const setPerformanceScore = (studentId: number, category: string, score: number | string) => {
    const key = `${studentId}-${category}`;
    const val = typeof score === 'string' ? parseFloat(score) : score;
    setPendingPerformanceDeleteKeys((prev) => {
      if (!prev.has(key)) return prev;
      const next = new Set(prev);
      next.delete(key);
      return next;
    });
    setDailyPerformance((prev) => ({ ...prev, [key]: val }));
  };

  const clearPerformanceScore = (studentId: number, category: string) => {
    const key = `${studentId}-${category}`;
    setDailyPerformance((prev) => {
      const next = { ...prev };
      delete next[key];
      return next;
    });

    if (dailyPerformanceIds[key]) {
      setPendingPerformanceDeleteKeys((prev) => new Set(prev).add(key));
    }
  };

  const setSpecialParticipationOption = (studentId: number, category: string, checked: boolean) => {
    const key = `${studentId}-${category}`;
    const scoreWhenChecked = getSpecialParticipationScore(category);
    if (scoreWhenChecked === null) return;
    if (checked) {
      setPendingPerformanceDeleteKeys((prev) => {
        if (!prev.has(key)) return prev;
        const next = new Set(prev);
        next.delete(key);
        return next;
      });
      setDailyPerformance((prev) => ({ ...prev, [key]: scoreWhenChecked }));
      return;
    }

    clearPerformanceScore(studentId, category);
  };

  const { isAutosaving, autosavePending } = useAttendanceSaveSync({
    selectedCourse,
    selectedDate,
    selectedDateStr,
    attendanceRecords,
    attendanceRecordIds,
    dailyPerformance,
    dailyPerformanceIds,
    pendingPerformanceDeleteKeys,
    persistedAttendanceRecords,
    persistedDailyPerformance,
    pendingSyncCount,
    t,
    getAttendanceKey,
    showToast,
    activeRequestsRef,
    setAttendanceRecords,
    setAttendanceRecordIds,
    setDailyPerformance,
    setDailyPerformanceIds,
    setPendingPerformanceDeleteKeys,
    setPersistedAttendanceRecords,
    setPersistedDailyPerformance,
    setPendingSyncCount,
  });

  return (
    <div className="space-y-6">
      {toast && (
        <div className={`fixed top-4 right-4 ${toast.type === 'success' ? 'bg-green-500' : 'bg-red-500'} text-white px-4 py-2 rounded shadow-sm`}>{toast.message}</div>
      )}

      {/* Header */}
      <div className="flex items-center justify-between">
        <div className="flex items-center space-x-3">
          <div className="bg-linear-to-r/srgb from-indigo-600 to-purple-600 p-3 rounded-xl"><CalIcon className="text-white" size={24} /></div>
          <div>
            <h2 className="text-2xl font-bold text-gray-800 dark:text-gray-100">{t('enhancedAttendanceTitle') || 'Attendance & Daily Performance'}</h2>
            <p className="text-gray-600 dark:text-gray-300">{t('trackAttendanceDaily') || 'Track attendance and rate daily performance'}</p>
          </div>
        </div>
        <div className="flex flex-col sm:flex-row gap-2">
          {pendingSyncCount > 0 && (
            <div
              className="flex items-center gap-2 text-sm text-amber-700 bg-amber-50 border border-amber-200 px-3 py-2 rounded-lg"
              data-testid="attendance-offline-queue-indicator"
            >
              <AlertCircle size={16} className="text-amber-600" />
              <span>{t('queuedSyncCount', { count: pendingSyncCount }) || `${pendingSyncCount} queued for sync`}</span>
            </div>
          )}

          {/* Autosave Indicator */}
          {(isAutosaving || autosavePending) && (
            <div className="flex items-center gap-2 text-sm text-gray-600 bg-blue-50 px-3 py-2 rounded-lg">
              <CloudUpload size={16} className={isAutosaving ? 'animate-pulse text-blue-600' : 'text-gray-400'} />
              <span>{isAutosaving ? (t('saving') || 'Saving...') : (t('autosavePending') || 'Changes pending...')}</span>
            </div>
          )}
        </div>
      </div>

      {isHistoricalMode && (
        <div className="text-xs text-amber-700 bg-amber-50 border border-amber-200 px-3 py-2 rounded">
          {t('historicalModeBanner') || 'Viewing past date'} — {formatDate(selectedDateStr)}
        </div>
      )}

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Calendar */}
        <AttendanceCalendar
          t={t}
          previousMonth={previousMonth}
          nextMonth={nextMonth}
          monthYear={monthYear}
          dayNamesShort={dayNamesShort}
          days={days}
          isTeachingDay={isTeachingDay}
          isSelectableDay={isSelectableDay}
          isToday={isToday}
          isSelected={isSelected}
          datesWithAttendance={datesWithAttendance}
          setSelectedDate={handleSelectDate}
        />

        {/* Sidebar */}
        <div className="space-y-4">
          <div className="bg-white rounded-2xl shadow-sm p-6">
            <h3 className="text-lg font-bold text-gray-800 mb-3">{t('course') || 'Course'}</h3>
            <select
              name="courseId"
              aria-label={t('course') || 'Course'}
              title={t('course') || 'Course'}
              value={selectedCourse || ''}
              onChange={(e) => setSelectedCourse(e.target.value ? parseInt(e.target.value, 10) : '')}
              className="w-full px-3 py-2 border rounded"
              data-testid="attendance-course-select"
            >
              <option value="">{t('selectCourse') || 'Select course'}</option>
              {courseOptions.map((c) => (
                <option key={c.id} value={c.id}>{c.course_code} - {c.course_name}</option>
              ))}
            </select>
            {!showAllCourses && coursesWithEnrollment.size > 0 && courseOptions.length === 0 && (
              <p className="mt-2 text-sm text-gray-600" data-testid="attendance-no-course-on-day">
                {t('noCourseScheduledOn', { day: listDayName }) ||
                  `No course is taught on ${listDayName}.`}
              </p>
            )}
            <label className="mt-3 flex items-center gap-2 text-sm text-gray-700">
              <input
                type="checkbox"
                checked={showAllCourses}
                onChange={(e) => setShowAllCourses(e.target.checked)}
                data-testid="attendance-show-all-courses"
              />
              {t('showAllCourses') || 'Show all courses'}
            </label>
            {!showAllCourses && (
              <p className="mt-1 text-xs text-gray-500">
                {t('coursesOfTheDayHint', { day: listDayName }) ||
                  `Showing the courses taught on ${listDayName}.`}
              </p>
            )}
          </div>

          {evaluationCategories.length > 0 && (
            <div className="bg-linear-to-br/srgb from-purple-50 to-indigo-50 rounded-2xl shadow-sm p-6 border border-purple-200">
              <h4 className="text-md font-bold text-gray-800 mb-2">{t('dailyPerformance') || 'Daily Performance'}</h4>
              <div className="space-y-2">
                {evaluationCategories.map((rule, idx) => (
                  <div key={idx} className="bg-white rounded p-3 text-sm">
                    <p className="font-semibold text-gray-700">{translateCategory(rule.category)}</p>
                    <p className="text-xs text-gray-500">
                      {getSpecialParticipationScore(rule.category) === null
                        ? `${t('weight') || 'Weight'}: ${rule.weight}%`
                        : t('observationDeductionPerTick', { percent: rule.deductionPercent ?? 0 })}
                    </p>
                  </div>
                ))}
              </div>
            </div>
          )}
        </div>
      </div>

      {/* Quick Select All */}
      <AttendanceQuickActions
        t={t}
        selectAllAttendance={selectAllAttendance}
        clearAllAttendance={clearAllAttendance}
      />

      {/* Analytics Snapshot */}
      <AttendanceAnalyticsSnapshot
        t={t}
        coveragePercent={coveragePercent}
        attendanceAnalytics={attendanceAnalytics}
        statusOrder={statusOrder}
        statusBadgeClasses={statusBadgeClasses}
        translateStatusLabel={translateStatusLabel}
        hasMultiplePeriods={hasMultiplePeriods}
        showPeriodBreakdown={showPeriodBreakdown}
        setShowPeriodBreakdown={setShowPeriodBreakdown}
        activePeriods={activePeriods}
        enrolledStudentsCount={enrolledStudents?.length || 0}
      />

      {/* Plan todo 72: records the schedule no longer has a lesson for still count */}
      {outsideSchedulePeriods.length > 0 && (
        <div
          role="note"
          data-testid="attendance-outside-schedule"
          className="rounded-lg border border-amber-300 bg-amber-50 px-4 py-3 text-sm text-amber-900"
        >
          {dayInSchedule
            ? t('attendanceOutsideSchedulePeriods', { periods: outsideSchedulePeriods.join(', ') })
            : t('attendanceOutsideScheduleDay')}
        </div>
      )}

      {/* Student List */}
      <AttendanceStudentList
        t={t}
        formatDate={formatDate}
        selectedDate={selectedDate}
        selectedCourse={selectedCourse}
        enrolledStudents={enrolledStudents}
        evaluationCategories={evaluationCategories}
        hasMultiplePeriods={hasMultiplePeriods}
        activePeriods={activePeriods}
        outsideSchedulePeriods={outsideSchedulePeriods}
        getStudentPeriodStatuses={getStudentPeriodStatuses}
        getAggregatedStatus={getAggregatedStatus}
        isStudentExpanded={isStudentExpanded}
        toggleStudentPeriods={toggleStudentPeriods}
        setAttendance={setAttendance}
        clearPeriodAttendance={clearPeriodAttendance}
        clearStudentAttendance={clearStudentAttendance}
        setSelectedStudentForPerformance={setSelectedStudentForPerformance}
        setShowPerformanceModal={setShowPerformanceModal}
      />

      {/* Material covered and teacher's notes for the selected course, date and period (autosaved) */}
      <LessonLogCard
        t={t}
        courseId={selectedCourse}
        dateStr={selectedDateStr}
        periods={activePeriods}
        onSaved={handleLessonLogSaved}
      />

      {/* ΜΙΕΕΚ absence limit (semester-wide, per student) */}
      <AbsenceLimitsPanel
        t={t}
        courseId={selectedCourse}
        students={enrolledStudents}
        refreshKey={persistedAttendanceRecords}
      />

      {/* Every saved lesson-log entry of the course: review and edit */}
      <LessonLogHistory
        t={t}
        courseId={selectedCourse}
        formatDate={formatDate}
        language={language}
        refreshKey={lessonLogRefreshKey}
      />

      {/* Performance Modal */}
      {showPerformanceModal && selectedStudentForPerformance && (
        <AttendancePerformanceModal
          t={t}
          formatDate={formatDate}
          formatWeekday={formatWeekday}
          localeOverride={localeOverride}
          selectedDate={selectedDate}
          selectedStudentForPerformance={selectedStudentForPerformance}
          evaluationCategories={evaluationCategories}
          dailyPerformance={dailyPerformance}
          getAggregatedStatus={getAggregatedStatus}
          translateCategory={translateCategory}
          getSpecialParticipationScore={getSpecialParticipationScore}
          setPerformanceScore={setPerformanceScore}
          clearPerformanceScore={clearPerformanceScore}
          setSpecialParticipationOption={setSpecialParticipationOption}
          setShowPerformanceModal={setShowPerformanceModal}
          showToast={showToast}
        />
      )}
    </div>
  );
};

export default AttendanceView;
