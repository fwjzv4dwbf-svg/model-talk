import AsyncStorage from '@react-native-async-storage/async-storage';
import { TimeSlot, Todo } from './types';

const TIME_SLOTS_KEY = '@todo-app/timeSlots';
const TODOS_KEY = '@todo-app/todos';

async function loadJSON<T>(key: string, fallback: T): Promise<T> {
  const raw = await AsyncStorage.getItem(key);
  if (!raw) return fallback;
  try {
    return JSON.parse(raw) as T;
  } catch {
    return fallback;
  }
}

async function saveJSON(key: string, value: unknown): Promise<void> {
  await AsyncStorage.setItem(key, JSON.stringify(value));
}

export function loadTimeSlots(): Promise<TimeSlot[]> {
  return loadJSON(TIME_SLOTS_KEY, []);
}

export function saveTimeSlots(timeSlots: TimeSlot[]): Promise<void> {
  return saveJSON(TIME_SLOTS_KEY, timeSlots);
}

export function loadTodos(): Promise<Todo[]> {
  return loadJSON(TODOS_KEY, []);
}

export function saveTodos(todos: Todo[]): Promise<void> {
  return saveJSON(TODOS_KEY, todos);
}
