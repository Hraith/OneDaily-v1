import router from '@ohos.router';
import { Habit, CheckIn } from '../models/Habit';
import { StoreService } from '../services/StoreService';
import { DateUtils } from '../utils/DateUtils';

interface WeeklyStat {
  date: string;
  completed: number;
  total: number;
}

@Entry
@Component
struct Statistics {
  @State habits: Habit[] = [];
  @State checkIns: CheckIn[] = [];
  @State weeklyStats: WeeklyStat[] = [];
  @State monthlyRate: number = 0;
  @State isLoading: boolean = true;

  private storeService = StoreService.getInstance();

  async aboutToAppear() {
    await this.loadData();
  }

  async loadData() {
    this.isLoading = true;
    try {
      this.habits = await this.storeService.getHabits();
      this.checkIns = await this.storeService.getCheckIns();

      this.calculateWeeklyStats();
      this.calculateMonthlyRate();
    } finally {
      this.isLoading = false;
    }
  }

  calculateWeeklyStats(): void {
    const weekDates = DateUtils.getWeekDates();
    const stats: WeeklyStat[] = [];
    for (let i = 0; i < weekDates.length; i++) {
      const date = weekDates[i];
      const dayCheckIns = this.checkIns.filter(c => c.date === date);
      const completed = dayCheckIns.filter(c => c.completed).length;
      stats.push({
        date: date,
        completed: completed,
        total: this.habits.length
      });
    }
    this.weeklyStats = stats;
  }

  calculateMonthlyRate(): void {
    const today = new Date();
    const firstDayOfMonth = new Date(today.getFullYear(), today.getMonth(), 1);
    const monthCheckIns = this.checkIns.filter(c => {
      const checkInDate = DateUtils.parseDate(c.date);
      return checkInDate >= firstDayOfMonth && c.completed;
    });

    const daysInMonth = today.getDate();
    const totalPossible = this.habits.length * daysInMonth;
    this.monthlyRate = totalPossible > 0 ? Math.round((monthCheckIns.length / totalPossible) * 100) : 0;
  }

  build() {
    Column() {
      Row() {
        Text('←')
          .fontSize(24)
          .fontColor('#4A4A4A')
          .onClick(() => router.back());

        Text('统计数据')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#4A4A4A')
          .margin({ left: 16 });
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
      } else {
        Scroll() {
          Column() {
            Column() {
              Text('本月完成率')
                .fontSize(16)
                .fontColor('#9B9B9B')
                .alignSelf(ItemAlign.Start);

              Row() {
                Text(`${this.monthlyRate}%`)
                  .fontSize(48)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#7ED3B2');

                Text('/ 100%')
                  .fontSize(20)
                  .fontColor('#9B9B9B')
                  .margin({ left: 8 });
              }
              .margin({ top: 8 });

              Stack() {
                Divider()
                  .width('100%')
                  .height(12)
                  .backgroundColor('#E0E0E0')
                  .borderRadius(6);

                Divider()
                  .width(`${this.monthlyRate}%`)
                  .height(12)
                  .backgroundColor('#7ED3B2')
                  .borderRadius(6);
              }
              .width('100%')
              .margin({ top: 12 });
            }
            .width('100%')
            .padding(20)
            .backgroundColor('#FFFFFF')
            .borderRadius(16)
            .margin(16);

            Column() {
              Text('本周趋势')
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor('#4A4A4A')
                .alignSelf(ItemAlign.Start)
                .margin({ bottom: 16 });

              Row() {
                ForEach(this.weeklyStats, (stat: WeeklyStat) => {
                  Column() {
                    Column() {
                      Divider()
                        .width(24)
                        .height(`${stat.total > 0 ? (stat.completed / stat.total * 80) : 0}px`)
                        .backgroundColor('#7ED3B2')
                        .borderRadius(4);
                    }
                    .height(80)
                    .justifyContent(FlexAlign.End);

                    Text(stat.date.substring(5))
                      .fontSize(12)
                      .fontColor('#9B9B9B')
                      .margin({ top: 8 });
                  }
                  .layoutWeight(1);
                });
              }
              .width('100%');
            }
            .width('100%')
            .padding(20)
            .backgroundColor('#FFFFFF')
            .borderRadius(16)
            .margin({ left: 16, right: 16 });

            Column() {
              Text('各习惯完成情况')
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor('#4A4A4A')
                .alignSelf(ItemAlign.Start)
                .margin({ bottom: 12 });

              ForEach(this.habits, (habit: Habit) => {
                Row() {
                  Text(habit.icon)
                    .fontSize(20)
                    .margin({ right: 8 });

                  Text(habit.name)
                    .fontSize(16)
                    .fontColor('#4A4A4A')
                    .layoutWeight(1);

                  Text(`${this.getHabitCompletion(habit.id)}/30`)
                    .fontSize(14)
                    .fontColor('#9B9B9B');
                }
                .width('100%')
                .padding({ top: 8, bottom: 8 });
              });
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(16)
            .margin(16);
          }
        }
        .width('100%')
        .layoutWeight(1)
        .backgroundColor('#FFF8F0');
      }
    }
    .width('100%')
    .height('100%');
  }

  getHabitCompletion(habitId: string): number {
    const today = new Date();
    const firstDayOfMonth = new Date(today.getFullYear(), today.getMonth(), 1);
    return this.checkIns.filter(c =>
      c.habitId === habitId &&
      c.completed &&
      DateUtils.parseDate(c.date) >= firstDayOfMonth
    ).length;
  }
}