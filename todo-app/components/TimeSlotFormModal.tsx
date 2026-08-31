import { useState } from 'react';
import { Modal, Pressable, StyleSheet, Text, TextInput, View } from 'react-native';
import { TimeSlot } from '../types';
import { parseTime } from '../time';

type Props = {
  visible: boolean;
  onCancel: () => void;
  onSave: (timeSlot: Omit<TimeSlot, 'id'>) => void;
};

export default function TimeSlotFormModal({ visible, onCancel, onSave }: Props) {
  const [title, setTitle] = useState('');
  const [start, setStart] = useState('09:00');
  const [end, setEnd] = useState('12:00');
  const [error, setError] = useState('');

  const reset = () => {
    setTitle('');
    setStart('09:00');
    setEnd('12:00');
    setError('');
  };

  const handleCancel = () => {
    reset();
    onCancel();
  };

  const handleSave = () => {
    const trimmedTitle = title.trim();
    const startTime = parseTime(start);
    const endTime = parseTime(end);
    if (!trimmedTitle) {
      setError('時間帯名を入力してください');
      return;
    }
    if (!startTime || !endTime) {
      setError('時間はHH:MM形式で入力してください(例: 09:00)');
      return;
    }
    onSave({ title: trimmedTitle, start: startTime, end: endTime });
    reset();
  };

  return (
    <Modal visible={visible} animationType="slide" transparent>
      <View style={styles.overlay}>
        <View style={styles.card}>
          <Text style={styles.title}>時間帯を追加</Text>
          <TextInput
            style={styles.input}
            placeholder="例: 午前ワーク"
            placeholderTextColor="#999"
            value={title}
            onChangeText={setTitle}
          />
          <View style={styles.timeRow}>
            <View style={styles.timeField}>
              <Text style={styles.timeLabel}>開始</Text>
              <TextInput
                style={styles.input}
                placeholder="09:00"
                value={start}
                onChangeText={setStart}
                keyboardType="numbers-and-punctuation"
              />
            </View>
            <View style={styles.timeField}>
              <Text style={styles.timeLabel}>終了</Text>
              <TextInput
                style={styles.input}
                placeholder="12:00"
                value={end}
                onChangeText={setEnd}
                keyboardType="numbers-and-punctuation"
              />
            </View>
          </View>
          {error ? <Text style={styles.error}>{error}</Text> : null}
          <View style={styles.buttons}>
            <Pressable style={styles.cancel} onPress={handleCancel}>
              <Text style={styles.cancelText}>キャンセル</Text>
            </Pressable>
            <Pressable style={styles.save} onPress={handleSave}>
              <Text style={styles.saveText}>保存</Text>
            </Pressable>
          </View>
        </View>
      </View>
    </Modal>
  );
}

const styles = StyleSheet.create({
  overlay: {
    flex: 1,
    backgroundColor: 'rgba(0,0,0,0.4)',
    justifyContent: 'flex-end',
  },
  card: {
    backgroundColor: '#fff',
    borderTopLeftRadius: 20,
    borderTopRightRadius: 20,
    padding: 20,
  },
  title: {
    fontSize: 17,
    fontWeight: '700',
    marginBottom: 12,
  },
  input: {
    backgroundColor: '#fff',
    borderRadius: 10,
    paddingHorizontal: 14,
    paddingVertical: 10,
    fontSize: 15,
    borderWidth: 1,
    borderColor: '#e2e4ea',
    marginBottom: 10,
  },
  timeRow: {
    flexDirection: 'row',
    gap: 10,
  },
  timeField: {
    flex: 1,
  },
  timeLabel: {
    fontSize: 12,
    color: '#888',
    marginBottom: 4,
  },
  error: {
    color: '#ff5252',
    fontSize: 13,
    marginBottom: 8,
  },
  buttons: {
    flexDirection: 'row',
    justifyContent: 'flex-end',
    gap: 12,
    marginTop: 8,
  },
  cancel: {
    paddingVertical: 10,
    paddingHorizontal: 16,
  },
  cancelText: {
    color: '#888',
    fontWeight: '600',
  },
  save: {
    backgroundColor: '#4f7cff',
    borderRadius: 10,
    paddingVertical: 10,
    paddingHorizontal: 20,
  },
  saveText: {
    color: '#fff',
    fontWeight: '700',
  },
});
