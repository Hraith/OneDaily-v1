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

  aboutToAppear() {
    this.loadData();
  }

  async loadData() {
    this.isLoading = true;
    let habitList: Habit[] = [];
    try {
      habitList = await this.storeService.getHabits();
    } catch (e) {
      habitList = [];
    }

    this.habits = habitList;
    this.streaks = new Map<string, number>();
    this.checkedToday = new Set<string>();

    for (let i = 0; i < habitList.length; i++) {
      const habit = habitList[i];
      const streak = await this.storeService.getStreak(habit.id);
      const isChecked = await this.storeService.isCheckedToday(habit.id);
      this.streaks.set(habit.id, streak);
      if (isChecked) {
        this.checkedToday.add(habit.id);
      }
    }
    this.isLoading = false;
  }

  build() {
    Stack() {
      Column() {
        // 顶栏
        Row() {
          Text('☰')
            .fontSize(28)
            .fontColor('#4A4A4A')
            .padding(8)
            .onClick(() => {
              this.isDrawerOpen = true;
            })

          Text('每日一事')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor('#4A4A4A')
            .margin({ left: 12 });

          Blank();

          Text('+')
            .fontSize(32)
            .fontWeight(FontWeight.Bold)
            .fontColor('#F5A623')
            .padding(8)
            .onClick(() => {
              router.pushUrl({ url: 'pages/AddHabit' });
            });
        }
        .width('100%')
        .padding({ top: 16, bottom: 16, left: 16, right: 16 })
        .backgroundColor('#FFF8F0');

        // 内容区域
        if (this.isLoading) {
          Column() {
            LoadingProgress()
              .width(50)
              .height(50);
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center);
        } else if (this.habits.length === 0) {
          Column() {
            Text('还没有习惯')
              .fontSize(20)
              .fontColor('#9B9B9B');
            Text('点击右上角 + 添加第一个习惯')
              .fontSize(14)
              .fontColor('#9B9B9B')
              .margin({ top: 8 });
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center);
        } else {
          Column() {
            ForEach(this.habits, (habit: Habit) => {
              Column() {
                HabitCard({
                  habit: habit,
                  streak: this.streaks.get(habit.id) || 0,
                  isChecked: this.checkedToday.has(habit.id)
                })
              }
              .width('100%')
              .padding({ left: 16, right: 16, top: 8, bottom: 8 })
              .onClick(() => {
                router.pushUrl({ url: 'pages/HabitDetail', params: { habitId: habit.id } });
              });
            });
          }
          .width('100%')
          .layoutWeight(1)
          .backgroundColor('#FFF8F0');
        }

        // 底部进度
        ProgressBar({
          completed: this.checkedToday.size,
          total: this.habits.length
        });
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#FFF8F0');

      // 抽屉
      DrawerPanel({
        isOpen: this.isDrawerOpen,
        onClose: () => {
          this.isDrawerOpen = false;
        },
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