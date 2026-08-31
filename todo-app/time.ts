import { TimeOfDay, TimeSlot } from './types';

export function parseTime(text: string): TimeOfDay | null {
  const match = /^(\d{1,2}):(\d{2})$/.exec(text.trim());
  if (!match) return null;
  const hour = Number(match[1]);
  const minute = Number(match[2]);
  if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
  return { hour, minute };
}

export function formatTime(time: TimeOfDay): string {
  return `${String(time.hour).padStart(2, '0')}:${String(time.minute).padStart(2, '0')}`;
}

function minutesOf(time: TimeOfDay): number {
  return time.hour * 60 + time.minute;
}

export function isCurrentSlot(slot: TimeSlot, now: Date = new Date()): boolean {
  const target = now.getHours() * 60 + now.getMinutes();
  const start = minutesOf(slot.start);
  const end = minutesOf(slot.end);
  if (start === end) return false;
  if (start < end) return target >= start && target < end;
  return target >= start || target < end;
}

export function sortByStart(timeSlots: TimeSlot[]): TimeSlot[] {
  return [...timeSlots].sort((a, b) => minutesOf(a.start) - minutesOf(b.start));
}
