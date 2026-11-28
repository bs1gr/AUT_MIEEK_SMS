import { describe, expect, it } from 'vitest';
import { courseListedOn, courseTeachesOn, hasTeachingSchedule, isSchoolDay } from '../courseSchedule';

// 2026-11-23 is a Monday.
const monday = new Date(2026, 10, 23, 12);
const tuesday = new Date(2026, 10, 24, 12);
const saturday = new Date(2026, 10, 28, 12);

describe('courseSchedule', () => {
  it('knows school days', () => {
    expect(isSchoolDay(monday)).toBe(true);
    expect(isSchoolDay(saturday)).toBe(false);
  });

  it('reads every way a schedule day is written', () => {
    for (const day of ['Monday', 'monday', 'Mon', ' MONDAY ', '0']) {
      const course = { teaching_schedule: [{ day, start_time: '08:00' }] };
      expect(courseTeachesOn(course, monday)).toBe(true);
      expect(courseTeachesOn(course, tuesday)).toBe(false);
    }
    const byDay = { teaching_schedule: { Tuesday: { periods: 2 } } };
    expect(courseTeachesOn(byDay, tuesday)).toBe(true);
    expect(courseTeachesOn(byDay, monday)).toBe(false);
  });

  it('lets a course without a schedule teach on every school day, never at the weekend', () => {
    for (const course of [{}, { teaching_schedule: [] }, { teaching_schedule: {} }, undefined]) {
      expect(hasTeachingSchedule(course)).toBe(false);
      expect(courseTeachesOn(course, monday)).toBe(true);
      expect(courseTeachesOn(course, saturday)).toBe(false);
    }
  });

  it('lists a course without a schedule on any day, one with a schedule on its days only', () => {
    expect(courseListedOn({}, saturday)).toBe(true);
    const mondays = { teaching_schedule: [{ day: 'Monday', start_time: '08:00' }] };
    expect(courseListedOn(mondays, monday)).toBe(true);
    expect(courseListedOn(mondays, tuesday)).toBe(false);
    expect(courseListedOn(mondays, saturday)).toBe(false);
  });
});
