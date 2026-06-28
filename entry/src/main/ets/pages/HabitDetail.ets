import router from '@ohos.router';
import { Habit, CheckIn, HabitBadges, Badge } from '../models/Habit';
import { StoreService } from '../services/StoreService';
import { NotificationService } from '../services/NotificationService';
import { DateUtils } from '../utils/DateUtils';
import { BadgeItem } from '../components/BadgeItem';

@Entry
@Component
struct HabitDetail {
  @State habit: Habit | null = null;
  @State checkIns: CheckIn[] = [];
  @State streak: number = 0;
  @State isLoading: boolean = true;
  @State last14Days: string[] = [];
  @State showReminderSettings: boolean = false;
  @State habitBadges: HabitBadges | null = null;
  @State currentStreak: number = 0;
  @State currentCount: number = 0;
  @State showDeleteConfirm: boolean = false;

  private storeService: StoreService = StoreService.getInstance();
  private notificationService: NotificationService = NotificationService.getInstance();
  private habitId: string = '';

  aboutToAppear() {
    const params = router.getParams() as Record<string, string>;
    this.habitId = params?.habitId || '';
    this.loadData();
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

  private async getCheckInCount(habitId: string): Promise<number> {
    const checkIns = await this.storeService.getCheckInsByHabit(habitId);
    return checkIns.filter(c => c.completed).length;
  }

  async loadData() {
    this.isLoading = true;
    try {
      const habits = await this.storeService.getHabits();
      this.habit = habits.find(h => h.id === this.habitId) || null;

      if (this.habit) {
        this.checkIns = await this.storeService.getCheckInsByHabit(this.habitId);
        this.streak = await this.storeService.getStreak(this.habitId);
        this.habitBadges = await this.storeService.getHabitBadges(this.habitId);
        this.currentStreak = this.streak;
        this.currentCount = await this.getCheckInCount(this.habitId);
      }
    } finally {
      this.isLoading = false;
    }
  }

  isDateChecked(date: string): boolean {
    return this.checkIns.some(c => c.date === date && c.completed);
  }

  async updateReminder(enable: boolean, time: string) {
    if (!this.habit) return;

    try {
      this.habit.enableReminder = enable;
      this.habit.reminderTime = time;
      await this.storeService.saveHabit(this.habit);

      if (enable) {
        await this.notificationService.scheduleReminder(this.habit.id, this.habit.name, time);
      } else {
        await this.notificationService.cancelReminder(this.habit.id);
      }
    } catch (err) {
      console.error('updateReminder failed');
    }
  }

  showDeleteDialog() {
    this.showDeleteConfirm = true;
  }

  async confirmDelete() {
    if (this.habit) {
      await this.storeService.deleteHabit(this.habit.id);
      router.back();
    }
  }

  cancelDelete() {
    this.showDeleteConfirm = false;
  }

  build() {
    Column() {
      Row() {
        Text('<')
          .fontSize(24)
          .fontColor('#4A4A4A')
          .onClick(() => router.back());

        Text(this.habit?.name || '习惯详情')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#4A4A4A')
          .margin({ left: 16 });

        Blank();

        Text('删除')
          .fontSize(16)
          .fontColor('#FF6B6B')
          .onClick(() => this.showDeleteDialog());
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
      } else if (this.habit) {
        Scroll() {
          Column() {
            // 习惯信息卡片
            Column() {
              Text(this.habit.icon)
                .fontSize(48);

              Text(this.habit.name)
                .fontSize(24)
                .fontWeight(FontWeight.Bold)
                .fontColor('#4A4A4A')
                .margin({ top: 8 });

              if (this.streak > 0) {
                Text('🔥 已连续打卡 ' + this.streak + ' 天')
                  .fontSize(16)
                  .fontColor('#F5A623')
                  .margin({ top: 4 });
              }

              Text('共打卡 ' + this.checkIns.filter(c => c.completed).length + ' 次')
                .fontSize(14)
                .fontColor('#9B9B9B')
                .margin({ top: 4 });
            }
            .width('100%')
            .padding(24)
            .backgroundColor('#FFFFFF')
            .borderRadius(16)
            .margin(16);

            // 徽章成就卡片
            if (this.habitBadges) {
              Column() {
                Text('🏆 徽章成就')
                  .fontSize(18)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#4A4A4A')
                  .alignSelf(ItemAlign.Start)
                  .margin({ bottom: 12 });

                List() {
                  ForEach(this.habitBadges.badges, (badge: Badge) => {
                    ListItem() {
                      BadgeItem({
                        badge: badge,
                        currentValue: badge.type === 'streak' ? this.currentStreak : this.currentCount
                      })
                    }
                  });
                }
                .listDirection(Axis.Horizontal)
                .width('100%')
                .height(100);
              }
              .width('100%')
              .padding(16)
              .backgroundColor('#FFFFFF')
              .borderRadius(16)
              .margin({ left: 16, right: 16 });
            }

            // 打卡记录卡片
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
            .margin({ left: 16, right: 16, top: 16 });

            // 提醒设置卡片
            Column() {
              Row() {
                Text('提醒设置')
                  .fontSize(18)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#4A4A4A');

                Blank();

                Toggle({ type: ToggleType.Switch, isOn: this.habit.enableReminder })
                  .selectedColor('#7ED3B2')
                  .onChange((isOn: boolean) => {
                    if (this.habit) {
                      this.updateReminder(isOn, this.habit.reminderTime);
                    }
                  });
              }
              .width('100%');

              if (this.habit.enableReminder) {
                Column() {
                  Row() {
                    Text('提醒时间')
                      .fontSize(14)
                      .fontColor('#9B9B9B');

                    Blank();

                    Text(this.habit.reminderTime)
                      .fontSize(14)
                      .fontColor('#4A4A4A');
                  }
                  .width('100%')
                  .margin({ top: 8 });

                  Column() {
                    TextPicker({ range: this.generateTimeRange() })
                      .width('100%')
                      .onChange((value: string | string[]) => {
                        const selectedTime = typeof value === 'string' ? value : value[0];
                        if (this.habit) {
                          this.updateReminder(true, selectedTime);
                        }
                      });
                  }
                  .width('100%')
                  .margin({ top: 8 });
                }
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#FFFFFF')
            .borderRadius(16)
            .margin({ left: 16, right: 16, top: 16 });
          }
        }
        .width('100%')
        .layoutWeight(1)
        .backgroundColor('#FFF8F0');
      }

      if (this.showDeleteConfirm) {
        Column() {
          Column() {
            Text('删除习惯')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor('#4A4A4A');

            if (this.habit) {
              Text('确认删除「' + this.habit.name + '」吗？删除后数据将无法恢复。')
                .fontSize(14)
                .fontColor('#9B9B9B')
                .margin({ top: 12 });
            }

            Row() {
              Button('取消')
                .fontSize(16)
                .backgroundColor('#F5F5F5')
                .fontColor('#9B9B9B')
                .borderRadius(8)
                .width('45%')
                .height(44)
                .onClick(() => this.cancelDelete());

              Button('删除')
                .fontSize(16)
                .backgroundColor('#FF6B6B')
                .fontColor('#FFFFFF')
                .borderRadius(8)
                .width('45%')
                .height(44)
                .onClick(() => this.confirmDelete());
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
        .position({ x: 0, y: 0 })
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center);
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFF8F0');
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

  generateTimeRange(): string[] {
    const times: string[] = [];
    for (let h = 0; h < 24; h++) {
      for (let m = 0; m < 60; m += 30) {
        times.push(String(h).padStart(2, '0') + ':' + String(m).padStart(2, '0'));
      }
    }
    return times;
  }
}