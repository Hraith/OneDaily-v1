import router from '@ohos.router';
import { Habit } from '../models/Habit';
import { StoreService } from '../services/StoreService';
import { HabitCard } from '../components/HabitCard';
import { ProgressBar } from '../components/ProgressBar';
import { DateUtils } from '../utils/DateUtils';

@Entry
@Component
struct Index {
  @State habits: Habit[] = [];
  @State streaks: Map<string, number> = new Map();
  @State checkedToday: Set<string> = new Set();
  @State isDrawerOpen: boolean = false;
  @State isLoading: boolean = true;
  @State refreshKey: number = 0;

  private storeService: StoreService = StoreService.getInstance();

  aboutToAppear() {
    this.loadData();
  }

  onPageShow() {
    this.refreshKey++;
    this.loadData();
  }

  async loadData() {
    this.isLoading = true;

    while (!this.storeService.isInitialized()) {
      await new Promise<void>((resolve: (value: void) => void) => {
        setTimeout(resolve, 50);
      });
    }

    try {
      const habitList = await this.storeService.getHabits();
      this.habits = habitList;

      const newStreaks = new Map<string, number>();
      const newChecked = new Set<string>();

      for (let i = 0; i < habitList.length; i++) {
        const habit = habitList[i];
        newStreaks.set(habit.id, await this.storeService.getStreak(habit.id));
        if (await this.storeService.isCheckedToday(habit.id)) {
          newChecked.add(habit.id);
        }
      }

      this.streaks = newStreaks;
      this.checkedToday = newChecked;
    } catch (err) {
      this.habits = [];
    }

    this.isLoading = false;
  }

  async handleCheckIn(habit: Habit) {
    const today = DateUtils.getToday();
    const isCurrentlyChecked = this.checkedToday.has(habit.id);

    try {
      await this.storeService.checkIn(habit.id, today, !isCurrentlyChecked);
      await this.loadData();
    } catch (err) {
      console.error('checkIn failed');
    }
  }

  openDrawer() {
    this.isDrawerOpen = true;
  }

  closeDrawer() {
    this.isDrawerOpen = false;
  }

  goToAddHabit() {
    router.pushUrl({ url: 'pages/AddHabit' });
  }

  goToHabitDetail(habitId: string) {
    router.pushUrl({ url: 'pages/HabitDetail', params: { habitId: habitId } });
  }

  goToStatistics() {
    this.closeDrawer();
    router.pushUrl({ url: 'pages/Statistics' });
  }

  goToSettings() {
    this.closeDrawer();
    router.pushUrl({ url: 'pages/Settings' });
  }

  build() {
    Stack({ alignContent: Alignment.Start }) {
      Column() {
        Row() {
          Text('☰')
            .fontSize(28)
            .fontColor('#4A4A4A')
            .onClick(() => {
              this.openDrawer();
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
            .onClick(() => {
              this.goToAddHabit();
            });
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#FFF8F0');

        this.buildContent();
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#FFF8F0');

      if (this.isDrawerOpen) {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('rgba(0, 0, 0, 0.3)')
          .onClick(() => {
            this.closeDrawer();
          });
      }

      Column() {
        Text('习惯管理')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#4A4A4A')
          .margin({ top: 60, bottom: 30 });

        Text('📊 统计数据')
          .fontSize(18)
          .fontColor('#4A4A4A')
          .width('100%')
          .padding({ top: 16, bottom: 16 })
          .onClick(() => {
            this.goToStatistics();
          });

        Divider();

        Text('⚙️ 设置')
          .fontSize(18)
          .fontColor('#4A4A4A')
          .width('100%')
          .padding({ top: 16, bottom: 16 })
          .onClick(() => {
            this.goToSettings();
          });

        Divider();

        Text('ℹ️ 关于')
          .fontSize(18)
          .fontColor('#4A4A4A')
          .width('100%')
          .padding({ top: 16, bottom: 16 });

        Blank();

        Text('v1.0.0')
          .fontSize(12)
          .fontColor('#9B9B9B')
          .margin({ bottom: 30 });
      }
      .width('70%')
      .height('100%')
      .backgroundColor('#FFFFFF')
      .padding({ left: 25, right: 25 })
      .alignItems(HorizontalAlign.Start)
      .translate({ x: this.isDrawerOpen ? '0vp' : '-100%', y: 0, z: 0 });
    }
    .width('100%')
    .height('100%');
  }

  @Builder
  buildContent() {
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
      Scroll() {
        Column() {
          ForEach(this.habits, (habit: Habit) => {
            Column() {
              HabitCard({
                habit: habit,
                streak: this.streaks.get(habit.id) || 0,
                isChecked: this.checkedToday.has(habit.id),
                onCheckIn: () => {
                  this.handleCheckIn(habit);
                }
              })
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 8, bottom: 8 })
            .onClick(() => {
              this.goToHabitDetail(habit.id);
            });
          });
        }
        .width('100%');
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
}