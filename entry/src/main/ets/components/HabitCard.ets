import { Habit } from '../models/Habit';
import { StoreService } from '../services/StoreService';

@Component
export struct HabitCard {
  @Prop habit: Habit;
  @Prop streak: number = 0;
  @Prop isChecked: boolean = false;
  @State isLoading: boolean = false;

  private storeService = StoreService.getInstance();

  async handleCheckIn() {
    if (this.isLoading) return;
    this.isLoading = true;

    try {
      const today = new Date().toISOString().split('T')[0];
      await this.storeService.checkIn(this.habit.id, today, !this.isChecked);
    } finally {
      this.isLoading = false;
    }
  }

  build() {
    Column() {
      Row() {
        Text(this.habit.icon)
          .fontSize(24)
          .margin({ right: 8 });
        Text(this.habit.name)
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#4A4A4A');
      }
      .width('100%')
      .alignItems(VerticalAlign.Center);

      Row() {
        if (this.streak > 0) {
          Text(`🔥 连续 ${this.streak} 天`)
            .fontSize(14)
            .fontColor('#F5A623');
        } else {
          Text(`🌱 开始第 1 天`)
            .fontSize(14)
            .fontColor('#7ED3B2');
        }
      }
      .width('100%')
      .margin({ top: 8, bottom: 12 });

      Button(this.isChecked ? '已打卡 ✓' : '打卡')
        .width('100%')
        .height(40)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .backgroundColor(this.isChecked ? '#7ED3B2' : '#F5A623')
        .fontColor('#FFFFFF')
        .borderRadius(12)
        .enabled(!this.isLoading)
        .onClick(() => this.handleCheckIn());
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(16)
    .shadow({
      radius: 8,
      color: 'rgba(0, 0, 0, 0.08)',
      offsetX: 0,
      offsetY: 2
    });
  }
}