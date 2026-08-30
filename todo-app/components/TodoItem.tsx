import { Pressable, StyleSheet, Text, View } from 'react-native';
import { Todo } from '../types';

type Props = {
  todo: Todo;
  onToggle: (id: string) => void;
  onDelete: (id: string) => void;
};

export default function TodoItem({ todo, onToggle, onDelete }: Props) {
  return (
    <View style={styles.row}>
      <Pressable
        style={styles.checkboxTouchArea}
        onPress={() => onToggle(todo.id)}
        hitSlop={8}
      >
        <View style={[styles.checkbox, todo.done && styles.checkboxDone]}>
          {todo.done && <Text style={styles.checkmark}>✓</Text>}
        </View>
      </Pressable>

      <Text style={[styles.title, todo.done && styles.titleDone]} numberOfLines={3}>
        {todo.title}
      </Text>

      <Pressable style={styles.deleteButton} onPress={() => onDelete(todo.id)} hitSlop={8}>
        <Text style={styles.deleteText}>削除</Text>
      </Pressable>
    </View>
  );
}

const styles = StyleSheet.create({
  row: {
    flexDirection: 'row',
    alignItems: 'center',
    backgroundColor: '#fff',
    borderRadius: 12,
    paddingVertical: 12,
    paddingHorizontal: 14,
    marginBottom: 10,
    shadowColor: '#000',
    shadowOpacity: 0.05,
    shadowRadius: 4,
    shadowOffset: { width: 0, height: 2 },
    elevation: 1,
  },
  checkboxTouchArea: {
    marginRight: 12,
  },
  checkbox: {
    width: 24,
    height: 24,
    borderRadius: 12,
    borderWidth: 2,
    borderColor: '#4f7cff',
    alignItems: 'center',
    justifyContent: 'center',
  },
  checkboxDone: {
    backgroundColor: '#4f7cff',
  },
  checkmark: {
    color: '#fff',
    fontSize: 14,
    fontWeight: 'bold',
  },
  title: {
    flex: 1,
    fontSize: 16,
    color: '#222',
  },
  titleDone: {
    textDecorationLine: 'line-through',
    color: '#aaa',
  },
  deleteButton: {
    marginLeft: 10,
    paddingVertical: 4,
    paddingHorizontal: 8,
  },
  deleteText: {
    color: '#ff5252',
    fontSize: 13,
    fontWeight: '600',
  },
});
