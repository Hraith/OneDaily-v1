import dataPreferences from '@ohos.data.preferences';
import { Habit, CheckIn } from '../models/Habit';
import { DateUtils } from '../utils/DateUtils';
import { createHabitBadges, Badge, HabitBadges } from '../models/Habit';

const HABITS_KEY = 'habits';
const CHECKINS_KEY = 'checkins';
const HABIT_BADGES_KEY = 'habit_badges';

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
    if (this.initPromise) {
      return this.initPromise;
    }

    this.initPromise = this.doInit(context);
    return this.initPromise;
  }

  private async doInit(context: Context): Promise<void> {
    try {
      this.preferences = await dataPreferences.getPreferences(context, 'onedaily');
    } catch (e) {
      console.error('StoreService init failed');
    }
  }

  private async ensureInit(): Promise<void> {
    if (this.preferences) return;
    if (this.initPromise) {
      await this.initPromise;
    }
  }

  async getHabits(): Promise<Habit[]> {
    await this.ensureInit();
    if (!this.preferences) return [];
    try {
      const json: string = await this.preferences.get(HABITS_KEY, '[]') as string;
      const parsed: Object = JSON.parse(json);
      if (Array.isArray(parsed)) {
        return parsed as Habit[];
      }
      return [];
    } catch (e) {
      console.error('getHabits failed');
      return [];
    }
  }

  async saveHabit(habit: Habit): Promise<void> {
    await this.ensureInit();
    if (!this.preferences) return;
    try {
      const habits = await this.getHabits();
      const isNew = !habits.some(h => h.id === habit.id);
      const index = habits.findIndex(h => h.id === habit.id);
      if (index >= 0) {
        habits[index] = habit;
      } else {
        habits.push(habit);
      }
      await this.preferences.put(HABITS_KEY, JSON.stringify(habits));
      await this.preferences.flush();
      if (isNew) {
        await this.initBadgesForHabit(habit.id);
      }
    } catch (e) {
      console.error('saveHabit failed');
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
      const allBadgesJson: string = await this.preferences.get(HABIT_BADGES_KEY, '[]') as string;
      const parsed: Object = JSON.parse(allBadgesJson);
      if (Array.isArray(parsed)) {
        const allBadges = parsed as HabitBadges[];
        const filteredBadges = allBadges.filter(b => b.habitId !== habitId);
        await this.preferences.put(HABIT_BADGES_KEY, JSON.stringify(filteredBadges));
        await this.preferences.flush();
      }
    } catch (e) {
      console.error('deleteHabit failed');
    }
  }

  async getCheckIns(): Promise<CheckIn[]> {
    await this.ensureInit();
    if (!this.preferences) return [];
    try {
      const json: string = await this.preferences.get(CHECKINS_KEY, '[]') as string;
      const parsed: Object = JSON.parse(json);
      if (Array.isArray(parsed)) {
        return parsed as CheckIn[];
      }
      return [];
    } catch (e) {
      console.error('getCheckIns failed');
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
      await this.updateHabitBadges(habitId);
    } catch (e) {
      console.error('checkIn failed');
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

  private async getTotalCheckInCount(habitId: string): Promise<number> {
    const checkIns = await this.getCheckInsByHabit(habitId);
    return checkIns.filter(c => c.completed).length;
  }

  async getHabitBadges(habitId: string): Promise<HabitBadges> {
    await this.ensureInit();
    if (!this.preferences) return createHabitBadges(habitId);
    try {
      const json: string = await this.preferences.get(HABIT_BADGES_KEY, '[]') as string;
      const parsed: Object = JSON.parse(json);
      if (Array.isArray(parsed)) {
        const allBadges = parsed as HabitBadges[];
        const found = allBadges.find(b => b.habitId === habitId);
        if (found) return found;
      }
      return createHabitBadges(habitId);
    } catch (e) {
      console.error('getHabitBadges failed');
      return createHabitBadges(habitId);
    }
  }

  async updateHabitBadges(habitId: string): Promise<void> {
    await this.ensureInit();
    if (!this.preferences) return;
    try {
      const habitBadges = await this.getHabitBadges(habitId);
      const streak = await this.getStreak(habitId);
      const totalCount = await this.getTotalCheckInCount(habitId);

      let updated = false;
      for (const badge of habitBadges.badges) {
        if (badge.unlockedAt !== 0) continue;
        let shouldUnlock = false;
        if (badge.type === 'streak' && streak >= badge.threshold) {
          shouldUnlock = true;
        } else if (badge.type === 'count' && totalCount >= badge.threshold) {
          shouldUnlock = true;
        }
        if (shouldUnlock) {
          badge.unlockedAt = Date.now();
          updated = true;
        }
      }

      if (!updated) return;

      const allJson: string = await this.preferences.get(HABIT_BADGES_KEY, '[]') as string;
      const parsed: Object = JSON.parse(allJson);
      const allBadges: HabitBadges[] = Array.isArray(parsed) ? parsed as HabitBadges[] : [];
      const index = allBadges.findIndex(b => b.habitId === habitId);
      if (index >= 0) {
        allBadges[index] = habitBadges;
      } else {
        allBadges.push(habitBadges);
      }
      await this.preferences.put(HABIT_BADGES_KEY, JSON.stringify(allBadges));
      await this.preferences.flush();
    } catch (e) {
      console.error('updateHabitBadges failed');
    }
  }

  async initBadgesForHabit(habitId: string): Promise<void> {
    await this.ensureInit();
    if (!this.preferences) return;
    try {
      const allJson: string = await this.preferences.get(HABIT_BADGES_KEY, '[]') as string;
      const parsed: Object = JSON.parse(allJson);
      const allBadges: HabitBadges[] = Array.isArray(parsed) ? parsed as HabitBadges[] : [];
      if (allBadges.some(b => b.habitId === habitId)) return;
      allBadges.push(createHabitBadges(habitId));
      await this.preferences.put(HABIT_BADGES_KEY, JSON.stringify(allBadges));
      await this.preferences.flush();
    } catch (e) {
      console.error('initBadgesForHabit failed');
    }
  }
}