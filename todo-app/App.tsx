import { useEffect, useMemo, useState } from 'react';
import {
  FlatList,
  KeyboardAvoidingView,
  Platform,
  Pressable,
  SafeAreaView,
  StatusBar as RNStatusBar,
  StyleSheet,
  Text,
  TextInput,
  View,
} from 'react-native';
import { StatusBar } from 'expo-status-bar';
import TodoRow from './components/TodoRow';
import TimeSlotCard from './components/TimeSlotCard';
import TimeSlotFormModal from './components/TimeSlotFormModal';
import { loadTimeSlots, loadTodos, saveTimeSlots, saveTodos } from './storage';
import { formatTime, isCurrentSlot, sortByStart } from './time';
import { TimeSlot, Todo } from './types';

export default function App() {
  const [timeSlots, setTimeSlots] = useState<TimeSlot[]>([]);
  const [todos, setTodos] = useState<Todo[]>([]);
  const [loaded, setLoaded] = useState(false);
  const [selectedSlotId, setSelectedSlotId] = useState<string | null>(null);
  const [isAddingSlot, setIsAddingSlot] = useState(false);
  const [newTodoText, setNewTodoText] = useState('');

  useEffect(() => {
    Promise.all([loadTimeSlots(), loadTodos()]).then(([storedSlots, storedTodos]) => {
      setTimeSlots(storedSlots);
      setTodos(storedTodos);
      setLoaded(true);
    });
  }, []);

  useEffect(() => {
    if (loaded) saveTimeSlots(timeSlots);
  }, [timeSlots, loaded]);

  useEffect(() => {
    if (loaded) saveTodos(todos);
  }, [todos, loaded]);

  const sortedSlots = useMemo(() => sortByStart(timeSlots), [timeSlots]);
  const selectedSlot = timeSlots.find((s) => s.id === selectedSlotId) ?? null;

  const todosForSlot = (slotId: string) => todos.filter((t) => t.timeSlotId === slotId);

  const addTimeSlot = (input: Omit<TimeSlot, 'id'>) => {
    setTimeSlots((prev) => [...prev, { id: Date.now().toString(), ...input }]);
    setIsAddingSlot(false);
  };

  const deleteTimeSlot = (id: string) => {
    setTimeSlots((prev) => prev.filter((s) => s.id !== id));
    setTodos((prev) => prev.filter((t) => t.timeSlotId !== id));
    setSelectedSlotId((current) => (current === id ? null : current));
  };

  const addTodo = () => {
    const title = newTodoText.trim();
    if (!title || !selectedSlotId) return;
    setTodos((prev) => [
      { id: Date.now().toString(), title, done: false, timeSlotId: selectedSlotId },
      ...prev,
    ]);
    setNewTodoText('');
  };

  const toggleTodo = (id: string) => {
    setTodos((prev) => prev.map((t) => (t.id === id ? { ...t, done: !t.done } : t)));
  };

  const deleteTodo = (id: string) => {
    setTodos((prev) => prev.filter((t) => t.id !== id));
  };

  return (
    <SafeAreaView style={styles.safeArea}>
      <StatusBar style="dark" />
      <KeyboardAvoidingView
        style={styles.flex}
        behavior={Platform.OS === 'ios' ? 'padding' : undefined}
        keyboardVerticalOffset={Platform.OS === 'ios' ? 60 : 0}
      >
        {selectedSlot ? (
          <View style={styles.flex}>
            <View style={styles.detailHeader}>
              <Pressable onPress={() => setSelectedSlotId(null)}>
                <Text style={styles.backButton}>‹ 一覧へ</Text>
              </Pressable>
              <Text style={styles.headerTitle}>{selectedSlot.title}</Text>
              <Text style={styles.headerSubtitle}>
                {formatTime(selectedSlot.start)} - {formatTime(selectedSlot.end)}
                {isCurrentSlot(selectedSlot) ? '  ・現在の時間帯' : ''}
              </Text>
            </View>

            <View style={styles.inputRow}>
              <TextInput
                style={styles.textInput}
                placeholder="タスクを入力"
                placeholderTextColor="#999"
                value={newTodoText}
                onChangeText={setNewTodoText}
                onSubmitEditing={addTodo}
                returnKeyType="done"
              />
              <Pressable style={styles.addButton} onPress={addTodo}>
                <Text style={styles.addButtonText}>追加</Text>
              </Pressable>
            </View>

            <FlatList
              data={todosForSlot(selectedSlot.id)}
              keyExtractor={(item) => item.id}
              renderItem={({ item }) => (
                <TodoRow todo={item} onToggle={toggleTodo} onDelete={deleteTodo} />
              )}
              contentContainerStyle={styles.listContent}
              ListEmptyComponent={<Text style={styles.emptyText}>タスクはありません</Text>}
            />

            <Pressable style={styles.deleteSlotButton} onPress={() => deleteTimeSlot(selectedSlot.id)}>
              <Text style={styles.deleteSlotText}>この時間帯を削除</Text>
            </Pressable>
          </View>
        ) : (
          <View style={styles.flex}>
            <View style={styles.header}>
              <Text style={styles.headerTitle}>時間帯ごとのToDo</Text>
              <Text style={styles.headerSubtitle}>時間帯をタップして中のタスクを管理します</Text>
            </View>

            <FlatList
              data={sortedSlots}
              keyExtractor={(item) => item.id}
              contentContainerStyle={styles.listContent}
              renderItem={({ item }) => (
                <TimeSlotCard
                  timeSlot={item}
                  todos={todosForSlot(item.id)}
                  onPress={() => setSelectedSlotId(item.id)}
                />
              )}
              ListEmptyComponent={
                <Text style={styles.emptyText}>まだ時間帯がありません。下の＋から追加してください</Text>
              }
            />

            <Pressable style={styles.fab} onPress={() => setIsAddingSlot(true)}>
              <Text style={styles.fabText}>＋ 時間帯を追加</Text>
            </Pressable>
          </View>
        )}
      </KeyboardAvoidingView>

      <TimeSlotFormModal
        visible={isAddingSlot}
        onCancel={() => setIsAddingSlot(false)}
        onSave={addTimeSlot}
      />
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  safeArea: {
    flex: 1,
    backgroundColor: '#f2f4f8',
    paddingTop: Platform.OS === 'android' ? RNStatusBar.currentHeight : 0,
  },
  flex: {
    flex: 1,
  },
  header: {
    paddingHorizontal: 20,
    paddingTop: 16,
    paddingBottom: 8,
  },
  headerTitle: {
    fontSize: 22,
    fontWeight: '800',
    color: '#1a1a1a',
  },
  headerSubtitle: {
    fontSize: 13,
    color: '#888',
    marginTop: 4,
  },
  detailHeader: {
    paddingHorizontal: 20,
    paddingTop: 16,
    paddingBottom: 8,
  },
  backButton: {
    fontSize: 15,
    color: '#4f7cff',
    fontWeight: '600',
    marginBottom: 8,
  },
  inputRow: {
    flexDirection: 'row',
    paddingHorizontal: 20,
    marginTop: 4,
    marginBottom: 12,
  },
  textInput: {
    flex: 1,
    backgroundColor: '#fff',
    borderRadius: 10,
    paddingHorizontal: 14,
    paddingVertical: 10,
    fontSize: 15,
    borderWidth: 1,
    borderColor: '#e2e4ea',
  },
  addButton: {
    marginLeft: 10,
    backgroundColor: '#4f7cff',
    borderRadius: 10,
    paddingHorizontal: 18,
    justifyContent: 'center',
  },
  addButtonText: {
    color: '#fff',
    fontWeight: '700',
    fontSize: 15,
  },
  listContent: {
    paddingHorizontal: 20,
    paddingBottom: 20,
  },
  emptyText: {
    textAlign: 'center',
    color: '#999',
    marginTop: 40,
    fontSize: 14,
  },
  deleteSlotButton: {
    alignSelf: 'center',
    marginBottom: 16,
    paddingVertical: 8,
    paddingHorizontal: 16,
  },
  deleteSlotText: {
    color: '#ff5252',
    fontSize: 13,
    fontWeight: '600',
  },
  fab: {
    margin: 20,
    backgroundColor: '#4f7cff',
    borderRadius: 12,
    paddingVertical: 14,
    alignItems: 'center',
  },
  fabText: {
    color: '#fff',
    fontWeight: '700',
    fontSize: 15,
  },
});
