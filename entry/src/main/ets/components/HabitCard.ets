import { Habit } from '../models/Habit';
import { StoreService } from '../services/StoreService';

@Component
export struct HabitCard {
  @Prop habit: Habit;
  @Prop streak: number = 0;
  @Prop isChecked: boolean = false;
  @State isLoading: boolean = false;

  private storeService = StoreService.getInstance();

  aboutToAppear() {
  }

  async handleCheckIn() {
    if (this.isLoading) return;
    this.isLoading = true;

    try {
      const date = new Date();
      const year = date.getFullYear();
      const month = String(date.getMonth() + 1).padStart(2, '0');
      const day = String(date.getDate()).padStart(2, '0');
      const today = year + '-' + month + '-' + day;

      await this.storeService.checkIn(this.habit.id, today, !this.isChecked);
    } catch (e) {
    } finally {
      this.isLoading = false;
    }
  }

  build() {
    Column() {
      Row() {
        Text(this.habit.icon)
          .fontSize(28)
          .margin({ right: 12 });
        Text(this.habit.name)
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .fontColor('#4A4A4A');
      }
      .width('100%')
      .alignItems(VerticalAlign.Center);

      Row() {
        if (this.streak > 0) {
          Text('🔥 连续 ' + this.streak + ' 天')
            .fontSize(14)
            .fontColor('#F5A623');
        } else {
          Text('🌱 开始第 1 天')
            .fontSize(14)
            .fontColor('#7ED3B2');
        }
      }
      .width('100%')
      .margin({ top: 10, bottom: 15 });

      Row() {
        if (this.isChecked) {
          Text('已打卡 ✓')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF')
            .backgroundColor('#7ED3B2')
            .borderRadius(12)
            .textAlign(TextAlign.Center)
            .width('100%')
            .height(44)
            .onClick(() => {
              this.handleCheckIn();
            });
        } else {
          Text('打 卡')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF')
            .backgroundColor('#F5A623')
            .borderRadius(12)
            .textAlign(TextAlign.Center)
            .width('100%')
            .height(44)
            .onClick(() => {
              this.handleCheckIn();
            });
        }
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(16)
    .shadow({
      radius: 6,
      color: 'rgba(0, 0, 0, 0.08)',
      offsetX: 0,
      offsetY: 2
    });
  }
}