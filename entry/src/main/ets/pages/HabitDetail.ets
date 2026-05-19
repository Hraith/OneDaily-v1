import router from '@ohos.router';
import { Habit, CheckIn } from '../models/Habit';
import { StoreService } from '../services/StoreService';
import { DateUtils } from '../utils/DateUtils';

@Entry
@Component
struct HabitDetail {
  @State habit: Habit | null = null;
  @State checkIns: CheckIn[] = [];
  @State streak: number = 0;
  @State isLoading: boolean = true;
  @State last14Days: string[] = [];

  private storeService = StoreService.getInstance();
  private habitId: string = '';

  async aboutToAppear() {
    const params = router.getParams() as Record<string, string>;
    this.habitId = params?.habitId || '';
    await this.loadData();
    this.last14Days = this.computeLast14Days();
  }

  computeLast14Days(): string[] {
    const dates: string[] = [];
    for (let i = 13; i >= 0; i--) {
      const date = new Date();
      date.setDate(date.getDate() - i);
      dates.push(DateUtils.formatDate(date));
    }
    return dates;
  }

  async loadData() {
    this.isLoading = true;
    try {
      const habits = await this.storeService.getHabits();
      this.habit = habits.find(h => h.id === this.habitId) || null;

      if (this.habit) {
        this.checkIns = await this.storeService.getCheckInsByHabit(this.habitId);
        this.streak = await this.storeService.getStreak(this.habitId);
      }
    } finally {
      this.isLoading = false;
    }
  }

  isDateChecked(date: string): boolean {
    return this.checkIns.some(c => c.date === date && c.completed);
  }

  build() {
    Column() {
      Row() {
        Text('←')
          .fontSize(24)
          .fontColor('#4A4A4A')
          .onClick(() => router.back());

        Text(this.habit?.name || '习惯详情')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#4A4A4A')
          .margin({ left: 16 });

        Blank();

        Text('🗑️')
          .fontSize(20)
          .onClick(async () => {
            if (this.habit) {
              await this.storeService.deleteHabit(this.habit.id);
              router.back();
            }
          });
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
      } else if (this.habit) {
        Scroll() {
          Column() {
            Column() {
              Text(this.habit.icon)
                .fontSize(48);

              Text(this.habit.name)
                .fontSize(24)
                .fontWeight(FontWeight.Bold)
                .fontColor('#4A4A4A')
                .margin({ top: 8 });

              if (this.streak > 0) {
                Text(`🔥 已连续打卡 ${this.streak} 天`)
                  .fontSize(16)
                  .fontColor('#F5A623')
                  .margin({ top: 4 });
              }

              Text(`共打卡 ${this.checkIns.filter(c => c.completed).length} 次`)
                .fontSize(14)
                .fontColor('#9B9B9B')
                .margin({ top: 4 });
            }
            .width('100%')
            .padding(24)
            .backgroundColor('#FFFFFF')
            .borderRadius(16)
            .margin(16);

            Column() {
              Text('打卡记录')
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor('#4A4A4A')
                .alignSelf(ItemAlign.Start)
                .margin({ bottom: 12 });

              this.CalendarGridBuilder();
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(16)
            .margin({ left: 16, right: 16 });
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

  @Builder
  CalendarGridBuilder() {
    Flex({ wrap: FlexWrap.Wrap }) {
      ForEach(this.last14Days, (date: string) => {
        Column() {
          Text(date.substring(5))
            .fontSize(12)
            .fontColor('#9B9B9B');
          Text(this.isDateChecked(date) ? '✓' : '○')
            .fontSize(20)
            .fontColor(this.isDateChecked(date) ? '#7ED3B2' : '#E0E0E0');
        }
        .width('14.28%')
        .padding({ top: 8, bottom: 8 });
      });
    }
  }
}