import { Pressable, StyleSheet, Text, View } from 'react-native';
import { TimeSlot, Todo } from '../types';
import { formatTime, isCurrentSlot } from '../time';

type Props = {
  timeSlot: TimeSlot;
  todos: Todo[];
  onPress: () => void;
};

export default function TimeSlotCard({ timeSlot, todos, onPress }: Props) {
  const remaining = todos.filter((t) => !t.done).length;
  const current = isCurrentSlot(timeSlot);

  return (
    <Pressable style={[styles.card, current && styles.cardCurrent]} onPress={onPress}>
      <View style={styles.top}>
        <Text style={styles.title}>{timeSlot.title}</Text>
        <Text style={styles.time}>
          {formatTime(timeSlot.start)} - {formatTime(timeSlot.end)}
        </Text>
      </View>
      {todos.length > 0 && (
        <Text style={styles.count}>
          未完了 {remaining} / 全 {todos.length} 件
        </Text>
      )}
      {current && <Text style={styles.badge}>現在の時間帯</Text>}
    </Pressable>
  );
}

const styles = StyleSheet.create({
  card: {
    backgroundColor: '#fff',
    borderRadius: 14,
    padding: 16,
    marginBottom: 12,
    borderWidth: 2,
    borderColor: 'transparent',
  },
  cardCurrent: {
    borderColor: '#4f7cff',
  },
  top: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'baseline',
  },
  title: {
    fontSize: 17,
    fontWeight: '700',
    color: '#1a1a1a',
  },
  time: {
    fontSize: 13,
    color: '#888',
  },
  count: {
    fontSize: 12,
    color: '#999',
    marginTop: 6,
  },
  badge: {
    fontSize: 11,
    color: '#4f7cff',
    fontWeight: '700',
    marginTop: 6,
  },
});
