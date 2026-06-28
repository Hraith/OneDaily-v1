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

export interface Badge {
  id: string;
  name: string;
  icon: string;
  type: 'streak' | 'count';
  threshold: number;
  unlockedAt: number;
}

export interface HabitBadges {
  habitId: string;
  badges: Badge[];
}

class StreakBadge7 implements Badge {
  id: string = 'streak_7';
  name: string = '初起步';
  icon: string = '7天';
  type: 'streak' | 'count' = 'streak';
  threshold: number = 7;
  unlockedAt: number = 0;
}
class StreakBadge30 implements Badge {
  id: string = 'streak_30';
  name: string = '小成';
  icon: string = '30天';
  type: 'streak' | 'count' = 'streak';
  threshold: number = 30;
  unlockedAt: number = 0;
}
class StreakBadge100 implements Badge {
  id: string = 'streak_100';
  name: string = '大成';
  icon: string = '100天';
  type: 'streak' | 'count' = 'streak';
  threshold: number = 100;
  unlockedAt: number = 0;
}
class CountBadge30 implements Badge {
  id: string = 'count_30';
  name: string = '30次';
  icon: string = '30次';
  type: 'streak' | 'count' = 'count';
  threshold: number = 30;
  unlockedAt: number = 0;
}
class CountBadge100 implements Badge {
  id: string = 'count_100';
  name: string = '100次';
  icon: string = '100次';
  type: 'streak' | 'count' = 'count';
  threshold: number = 100;
  unlockedAt: number = 0;
}
class CountBadge365 implements Badge {
  id: string = 'count_365';
  name: string = '365次';
  icon: string = '365次';
  type: 'streak' | 'count' = 'count';
  threshold: number = 365;
  unlockedAt: number = 0;
}

export const BADGE_DEFINITIONS: Badge[] = [
  new StreakBadge7(),
  new StreakBadge30(),
  new StreakBadge100(),
  new CountBadge30(),
  new CountBadge100(),
  new CountBadge365(),
];

export function createHabitBadges(habitId: string): HabitBadges {
  const badges: Badge[] = [];
  for (let i = 0; i < BADGE_DEFINITIONS.length; i++) {
    const src = BADGE_DEFINITIONS[i];
    badges.push({
      id: src.id,
      name: src.name,
      icon: src.icon,
      type: src.type,
      threshold: src.threshold,
      unlockedAt: 0
    });
  }
  return {
    habitId: habitId,
    badges: badges,
  };
}

export function createHabit(name: string, icon: string = '🎯', color: string = '#F5A623'): Habit {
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