export type TimeOfDay = {
  hour: number;
  minute: number;
};

export type TimeSlot = {
  id: string;
  title: string;
  start: TimeOfDay;
  end: TimeOfDay;
};

export type Todo = {
  id: string;
  title: string;
  done: boolean;
  timeSlotId: string;
};
