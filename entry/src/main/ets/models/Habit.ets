export interface Habit {
  id: string;
  name: string;
  description: string;
  icon: string;
  color: string;
  createdAt: number;
  reminderTime: string;
  enableReminder: boolean;
}

export interface CheckIn {
  id: string;
  habitId: string;
  date: string; // YYYY-MM-DD
  completed: boolean;
  note: string;
}

export function createHabit(name: string, icon: string = '🎯的习惯', color: string = '#F5A623'): Habit {
  return {
    id: generateUUID(),
    name,
    description: '',
    icon,
    color,
    createdAt: Date.now(),
    reminderTime: '21:00',
    enableReminder: false
  };
}

function generateUUID(): string {
  return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, (c) => {
    const r = Math.random() * 16 | 0;
    const v = c === 'x' ? r : (r & 0x3 | 0x8);
    return v.toString(16);
  });
}