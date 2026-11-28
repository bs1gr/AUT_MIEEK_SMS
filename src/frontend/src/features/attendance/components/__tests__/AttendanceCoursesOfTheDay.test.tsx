/**
 * The attendance course list holds the courses taught on the selected day (today until a day
 * is picked). Any school day can be picked; a day the selected course does not teach on clears
 * it, so the list shows that day's courses. "Show all courses" lists every course, for a
 * make-up lesson, and then keeps the selected course on any day.
 */
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { fireEvent, render, screen, waitFor } from '@testing-library/react';
import AttendanceView from '../AttendanceView';
import * as apiModule from '@/api/api';

const stableLanguageMock = { t: () => '', language: 'en' };
const stableDateTimeMock = {
  formatDate: (value: Date | string) => String(value),
  formatMonthYear: () => 'November 2026',
  formatWeekday: (value: Date) => ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'][value.getDay()],
};

vi.mock('@/api/api', () => ({
  default: { get: vi.fn(), post: vi.fn(), put: vi.fn(), delete: vi.fn() },
}));
vi.mock('@/LanguageContext', () => ({ useLanguage: () => stableLanguageMock }));
vi.mock('@/contexts/DateTimeSettingsContext', () => ({ useDateTimeFormatter: () => stableDateTimeMock }));
vi.mock('@/hooks/useAutosave', () => ({ useAutosave: () => ({ isSaving: false, isPending: false }) }));
vi.mock('@/features/attendance/utils/offlineAttendanceQueue', () => ({
  enqueueAttendanceSyncSnapshot: vi.fn(),
  getAttendanceSyncQueue: vi.fn(() => []),
  getPendingAttendanceSyncCount: vi.fn(() => 0),
  removeAttendanceSyncSnapshot: vi.fn(),
}));

const students = [
  { id: 1, first_name: 'Maria', last_name: 'Georgiou', email: 'm@example.com', student_id: 'S1', is_active: true },
];
const course = (id: number, code: string, schedule?: unknown) => ({
  id,
  course_code: code,
  course_name: `${code} course`,
  semester: 'Fall 2026',
  credits: 3,
  is_active: true,
  evaluation_rules: [],
  teaching_schedule: schedule,
});
const courses = [
  course(1, 'MON', [{ day: 'Monday', start_time: '08:00', periods: 2 }]),
  course(2, 'TUE', [{ day: 'Tuesday', start_time: '08:00', periods: 1 }]),
  course(3, 'ANY'),
];
const option = (code: string) => ({ name: `${code} - ${code} course` });

describe('the attendance course list', () => {
  beforeEach(() => {
    // Only the clock is faked, so waitFor keeps its real timers. 2026-11-23 is a Monday.
    vi.useFakeTimers({ toFake: ['Date'] });
    vi.setSystemTime(new Date(2026, 10, 23, 10, 0));
    vi.clearAllMocks();
    vi.mocked(apiModule.default.get).mockImplementation(async (url: string) => {
      if (url.includes('/enrollments/course/') && url.includes('/students')) return { data: students };
      const detail = /\/courses\/(\d+)$/.exec(url);
      if (detail) return { data: courses.find((c) => c.id === Number(detail[1])) };
      return { data: [] };
    });
  });

  afterEach(() => {
    vi.useRealTimers();
  });

  const renderView = async () => {
    render(<AttendanceView courses={courses as never} students={students as never} />);
    await screen.findByRole('option', option('MON'));
    return screen.getByTestId('attendance-course-select');
  };

  it("lists today's courses and a course without a schedule", async () => {
    await renderView();
    expect(screen.getByRole('option', option('ANY'))).toBeInTheDocument();
    expect(screen.queryByRole('option', option('TUE'))).not.toBeInTheDocument();
    expect(screen.getByText('Showing the courses taught on Mon.')).toBeInTheDocument();
  });

  it("lists the picked day's courses", async () => {
    await renderView();
    fireEvent.click(screen.getByRole('button', { name: '24' }));

    expect(await screen.findByRole('option', option('TUE'))).toBeInTheDocument();
    expect(screen.queryByRole('option', option('MON'))).not.toBeInTheDocument();
    expect(screen.getByRole('option', option('ANY'))).toBeInTheDocument();
  });

  it("opens a day the selected course does not teach on and clears the course", async () => {
    const select = await renderView();
    fireEvent.change(select, { target: { value: '1' } });
    await waitFor(() => expect(select).toHaveValue('1'));

    const tuesday = await screen.findByTestId('calendar-day-other-2026-11-24');
    expect(tuesday).toBeEnabled();
    fireEvent.click(tuesday);

    await waitFor(() => expect(select).toHaveValue(''));
    expect(screen.getByRole('option', option('TUE'))).toBeInTheDocument();
    expect(screen.queryByRole('option', option('MON'))).not.toBeInTheDocument();
  });

  it('lists every course and keeps the selected one on any day when "Show all courses" is ticked', async () => {
    const select = await renderView();
    fireEvent.click(screen.getByTestId('attendance-show-all-courses'));
    expect(screen.getByRole('option', option('TUE'))).toBeInTheDocument();

    fireEvent.change(select, { target: { value: '2' } });
    await waitFor(() => expect(select).toHaveValue('2'));
    fireEvent.click(screen.getByRole('button', { name: '23' }));

    await new Promise((resolve) => setTimeout(resolve, 100)); // let the day's loads settle
    expect(select).toHaveValue('2');
  });

  it('says so when no course is taught on the day', async () => {
    render(<AttendanceView courses={courses.slice(0, 2) as never} students={students as never} />);
    await screen.findByRole('option', option('MON'));
    fireEvent.click(screen.getByRole('button', { name: '25' })); // a Wednesday

    expect(await screen.findByTestId('attendance-no-course-on-day')).toHaveTextContent('No course is taught on Wed.');
  });
});
