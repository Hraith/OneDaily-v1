import dataPreferences from '@ohos.data.preferences';
import { Habit, CheckIn } from '../models/Habit';
import { DateUtils } from '../utils/DateUtils';

const HABITS_KEY = 'habits';
const CHECKINS_KEY = 'checkins';

export class StoreService {
  private static instance: StoreService;
  private preferences: dataPreferences.Preferences | null = null;
  private initPromise: Promise<void> | null = null;

  static getInstance(): StoreService {
    if (!StoreService.instance) {
      StoreService.instance = new StoreService();
    }
    return StoreService.instance;
  }

  isInitialized(): boolean {
    return this.preferences !== null;
  }

  async init(context: Context): Promise<void> {
    // 防止重复初始化
    if (this.initPromise) {
      return this.initPromise;
    }

    this.initPromise = this.doInit(context);
    return this.initPromise;
  }

  private async doInit(context: Context): Promise<void> {
    try {
      this.preferences = await dataPreferences.getPreferences(context, 'onedaily');
      console.info('StoreService initialized successfully');
    } catch (e) {
      console.error('StoreService init failed:', JSON.stringify(e));
      throw e;
    }
  }

  // 确保初始化完成
  private async ensureInit(): Promise<void> {
    if (this.preferences) return;
    if (this.initPromise) {
      await this.initPromise;
    }
  }

  // Habit 操作
  async getHabits(): Promise<Habit[]> {
    await this.ensureInit();
    if (!this.preferences) return [];
    try {
      const json = await this.preferences.get(HABITS_KEY, '[]');
      const result = JSON.parse(json as string);
      return Array.isArray(result) ? result : [];
    } catch (e) {
      console.error('getHabits failed:', JSON.stringify(e));
      return [];
    }
  }

  async saveHabit(habit: Habit): Promise<void> {
    await this.ensureInit();
    if (!this.preferences) return;
    try {
      const habits = await this.getHabits();
      const index = habits.findIndex(h => h.id === habit.id);
      if (index >= 0) {
        habits[index] = habit;
      } else {
        habits.push(habit);
      }
      await this.preferences.put(HABITS_KEY, JSON.stringify(habits));
      await this.preferences.flush();
      console.info('Habit saved:', habit.name);
    } catch (e) {
      console.error('saveHabit failed:', JSON.stringify(e));
    }
  }

  async deleteHabit(habitId: string): Promise<void> {
    await this.ensureInit();
    if (!this.preferences) return;
    try {
      const habits = await this.getHabits();
      const filtered = habits.filter(h => h.id !== habitId);
      await this.preferences.put(HABITS_KEY, JSON.stringify(filtered));
      await this.preferences.flush();
    } catch (e) {
      console.error('deleteHabit failed:', JSON.stringify(e));
    }
  }

  // CheckIn 操作
  async getCheckIns(): Promise<CheckIn[]> {
    await this.ensureInit();
    if (!this.preferences) return [];
    try {
      const json = await this.preferences.get(CHECKINS_KEY, '[]');
      const result = JSON.parse(json as string);
      return Array.isArray(result) ? result : [];
    } catch (e) {
      console.error('getCheckIns failed:', JSON.stringify(e));
      return [];
    }
  }

  async checkIn(habitId: string, date: string, completed: boolean = true): Promise<void> {
    await this.ensureInit();
    if (!this.preferences) return;
    try {
      const checkIns = await this.getCheckIns();
      const index = checkIns.findIndex(c => c.habitId === habitId && c.date === date);
      if (index >= 0) {
        checkIns[index].completed = completed;
      } else {
        checkIns.push({
          id: Math.random().toString(36).substring(2),
          habitId,
          date,
          completed,
          note: ''
        });
      }
      await this.preferences.put(CHECKINS_KEY, JSON.stringify(checkIns));
      await this.preferences.flush();
    } catch (e) {
      console.error('checkIn failed:', JSON.stringify(e));
    }
  }

  async getCheckInsByHabit(habitId: string): Promise<CheckIn[]> {
    const checkIns = await this.getCheckIns();
    return checkIns.filter(c => c.habitId === habitId);
  }

  async isCheckedToday(habitId: string): Promise<boolean> {
    const checkIns = await this.getCheckInsByHabit(habitId);
    const today = DateUtils.getToday();
    return checkIns.some(c => c.date === today && c.completed);
  }

  async getStreak(habitId: string): Promise<number> {
    const checkIns = await this.getCheckInsByHabit(habitId);
    const sorted = checkIns.filter(c => c.completed).sort((a, b) => b.date.localeCompare(a.date));

    if (sorted.length === 0) return 0;

    let streak = 0;
    let currentDate = DateUtils.getToday();

    for (let i = 0; i < sorted.length; i++) {
      const checkIn = sorted[i];
      if (checkIn.date === currentDate) {
        streak++;
        currentDate = DateUtils.addDays(currentDate, -1);
      } else if (checkIn.date === DateUtils.addDays(currentDate, -1)) {
        currentDate = checkIn.date;
        streak++;
        currentDate = DateUtils.addDays(currentDate, -1);
      } else {
        break;
      }
    }

    return streak;
  }
}