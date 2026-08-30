import AsyncStorage from '@react-native-async-storage/async-storage';
import { Todo } from './types';

const STORAGE_KEY = '@todo-app/todos';

export async function loadTodos(): Promise<Todo[]> {
  const raw = await AsyncStorage.getItem(STORAGE_KEY);
  if (!raw) return [];
  try {
    return JSON.parse(raw) as Todo[];
  } catch {
    return [];
  }
}

export async function saveTodos(todos: Todo[]): Promise<void> {
  await AsyncStorage.setItem(STORAGE_KEY, JSON.stringify(todos));
}
