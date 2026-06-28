import router from '@ohos.router';
import { Habit } from '../models/Habit';
import { StoreService } from '../services/StoreService';
import TipService from '../services/TipService';
import { HabitCard } from '../components/HabitCard';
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
  @State showConfirmDialog: boolean = false;
  @State confirmDialogHabit: Habit | null = null;
  @State tips: Map<string, string> = new Map();

  private storeService: StoreService = StoreService.getInstance();
  private tipService: TipService = TipService.getInstance();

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

      try {
        const newTips = new Map<string, string>();
        for (let i = 0; i < habitList.length; i++) {
          const habit = habitList[i];
          const tip = await this.tipService.getTip(habit);
          newTips.set(habit.id, tip);
        }
        this.tips = newTips;
      } catch (err) {
        this.tips = new Map();
      }
    } catch (err) {
      this.habits = [];
    }

    this.isLoading = false;
  }

  async handleCheckIn(habit: Habit) {
    const today = DateUtils.getToday();
    const isCurrentlyChecked = this.checkedToday.has(habit.id);

    if (isCurrentlyChecked) {
      this.confirmDialogHabit = habit;
      this.showConfirmDialog = true;
      return;
    }

    try {
      await this.storeService.checkIn(habit.id, today, true);
      await this.loadData();
    } catch (err) {
      console.error('checkIn failed');
    }
  }

  async confirmUncheck() {
    if (!this.confirmDialogHabit) {
      return;
    }
    const today = DateUtils.getToday();
    try {
      await this.storeService.checkIn(this.confirmDialogHabit.id, today, false);
      await this.loadData();
    } catch (err) {
      console.error('checkIn failed');
    } finally {
      this.showConfirmDialog = false;
      this.confirmDialogHabit = null;
    }
  }

  cancelUncheck() {
    this.showConfirmDialog = false;
    this.confirmDialogHabit = null;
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
    Column() {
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
                      },
                      tip: this.tips.get(habit.id) || ''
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

        if (this.showConfirmDialog) {
          Column() {
            Column() {
              Text('取消打卡')
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor('#4A4A4A');

              Text('确认取消今天的打卡吗？连续打卡天数将重新计算。')
                .fontSize(14)
                .fontColor('#9B9B9B')
                .margin({ top: 12 });

              Row() {
                Button('取消')
                  .fontSize(16)
                  .backgroundColor('#F5F5F5')
                  .fontColor('#9B9B9B')
                  .borderRadius(8)
                  .width('45%')
                  .height(44)
                  .onClick(() => this.cancelUncheck());

                Button('确认')
                  .fontSize(16)
                  .backgroundColor('#FF6B6B')
                  .fontColor('#FFFFFF')
                  .borderRadius(8)
                  .width('45%')
                  .height(44)
                  .onClick(() => this.confirmUncheck());
              }
              .width('100%')
              .margin({ top: 24 })
              .justifyContent(FlexAlign.SpaceBetween);
            }
            .width('80%')
            .padding(24)
            .backgroundColor('#FFFFFF')
            .borderRadius(16);
        }
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0, 0, 0, 0.4)')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center);
        }
      }
      .width('100%')
      .layoutWeight(1);

      Column() {
        Text('今日进度：' + this.checkedToday.size + '/' + this.habits.length)
          .fontSize(14)
          .fontColor('#4A4A4A');

        Stack() {
          Row()
            .width('100%')
            .height(8)
            .backgroundColor('#E0E0E0')
            .borderRadius(4);

          Row()
            .width(this.habits.length > 0 ? (this.checkedToday.size / this.habits.length * 100) + '%' : '0%')
            .height(8)
            .backgroundColor('#7ED3B2')
            .borderRadius(4);
        }
        .width('100%')
        .height(8);
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#FFFFFF');
    }
    .width('100%')
    .height('100%');
  }
}