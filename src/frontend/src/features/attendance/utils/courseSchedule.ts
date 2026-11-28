import type { Course } from '@/types';

type ScheduledCourse = Pick<Course, 'teaching_schedule'> | undefined;

const DAY_NAMES = ['sunday', 'monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday'];

/** Monday to Friday. Weekends are never school days. */
export const isSchoolDay = (date: Date): boolean => date.getDay() !== 0 && date.getDay() !== 6;

/** Whether the course has a weekly schedule with at least one day in it. */
export function hasTeachingSchedule(course: ScheduledCourse): boolean {
  const schedule = course?.teaching_schedule as unknown;
  if (!schedule || typeof schedule !== 'object') return false;
  return Array.isArray(schedule) ? schedule.length > 0 : Object.keys(schedule).length > 0;
}

/**
 * Whether the course teaches on the date: a school day its weekly schedule has. A course without
 * a schedule teaches on every school day. A schedule day can be written as the full English
 * name, its first three letters, or the weekday index (0 = Monday ... 6 = Sunday).
 */
export function courseTeachesOn(course: ScheduledCourse, date: Date): boolean {
  if (!isSchoolDay(date)) return false;
  if (!hasTeachingSchedule(course)) return true;

  const schedule = course!.teaching_schedule as unknown;
  const dayName = DAY_NAMES[date.getDay()];
  const weekdayIndex = String((date.getDay() + 6) % 7);
  const matches = (value: unknown) => {
    if (value === undefined || value === null) return false;
    const normalized = String(value).trim().toLowerCase();
    return normalized === dayName || normalized === dayName.slice(0, 3) || normalized === weekdayIndex;
  };

  if (Array.isArray(schedule)) {
    return schedule.some((entry) => Boolean(entry) && matches((entry as { day?: unknown }).day));
  }
  const byDay = schedule as Record<string, unknown>;
  return Object.keys(byDay).some((key) => Boolean(byDay[key]) && matches(key));
}

/**
 * Whether the attendance course list offers the course on the date: a course without a schedule
 * always (it has no day to go by), one with a schedule on its teaching days only.
 */
export const courseListedOn = (course: ScheduledCourse, date: Date): boolean =>
  !hasTeachingSchedule(course) || courseTeachesOn(course, date);
