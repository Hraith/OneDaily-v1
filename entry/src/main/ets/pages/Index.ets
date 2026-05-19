import router from '@ohos.router';
import { Habit } from '../models/Habit';
import { StoreService } from '../services/StoreService';
import { HabitCard } from '../components/HabitCard';
import { ProgressBar } from '../components/ProgressBar';
import { DrawerPanel } from '../components/DrawerPanel';

@Entry
@Component
struct Index {
  @State habits: Habit[] = [];
  @State streaks: Map<string, number> = new Map();
  @State checkedToday: Set<string> = new Set();
  @State isDrawerOpen: boolean = false;
  @State isLoading: boolean = true;

  private storeService = StoreService.getInstance();

  async aboutToAppear() {
    await this.loadData();
  }

  async loadData() {
    this.isLoading = true;
    try {
      this.habits = await this.storeService.getHabits();

      for (const habit of this.habits) {
        const streak = await this.storeService.getStreak(habit.id);
        const isChecked = await this.storeService.isCheckedToday(habit.id);
        this.streaks.set(habit.id, streak);
        if (isChecked) {
          this.checkedToday.add(habit.id);
        }
      }
    } finally {
      this.isLoading = false;
    }
  }

  build() {
    Stack() {
      Column() {
        Row() {
          Text('☰')
            .fontSize(24)
            .onClick(() => this.isDrawerOpen = true);

          Text('每日一事')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#4A4A4A')
            .margin({ left: 16 });

          Blank();

          Text('+')
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor('#F5A623')
            .onClick(() => router.pushUrl({ url: 'pages/AddHabit' }));
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#FFF8F0');

        if (this.isLoading) {
          Row() {
            LoadingProgress()
              .width(40)
              .height(40);
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Center);
        } else if (this.habits.length === 0) {
          Column() {
            Text('还没有习惯')
              .fontSize(18)
              .fontColor('#9B9B9B');
            Text('点击右上角 + 添加第一个习惯')
              .fontSize(14)
              .fontColor('#9B9B9B')
              .margin({ top: 8 });
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Center);
        } else {
          List() {
            ForEach(this.habits, (habit: Habit) => {
              ListItem() {
                HabitCard({
                  habit: habit,
                  streak: this.streaks.get(habit.id) || 0,
                  isChecked: this.checkedToday.has(habit.id)
                })
                .onClick(() => {
                  router.pushUrl({ url: 'pages/HabitDetail', params: { habitId: habit.id } });
                })
              }
              .padding({ left: 16, right: 16, top: 6, bottom: 6 });
            });
          }
          .width('100%')
          .layoutWeight(1)
          .backgroundColor('#FFF8F0');
        }

        ProgressBar({
          completed: this.checkedToday.size,
          total: this.habits.length
        });
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#FFF8F0');

      DrawerPanel({
        isOpen: this.isDrawerOpen,
        onClose: () => this.isDrawerOpen = false,
        onNavigateToStatistics: () => {
          this.isDrawerOpen = false;
          router.pushUrl({ url: 'pages/Statistics' });
        },
        onNavigateToSettings: () => {
          this.isDrawerOpen = false;
          router.pushUrl({ url: 'pages/Settings' });
        }
      });
    }
    .width('100%')
    .height('100%');
  }
}