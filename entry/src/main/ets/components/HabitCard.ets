import { Habit } from '../models/Habit';

@Component
export struct HabitCard {
  @Prop habit: Habit;
  @Prop streak: number = 0;
  @Prop isChecked: boolean = false;
  @Prop tip: string = '';
  onCheckIn: () => void = () => {};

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
              this.onCheckIn();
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
              this.onCheckIn();
            });
        }
      }
      .width('100%')

      Row() {
        Text('💡 ' + this.tip)
          .fontSize(12)
          .fontColor('#9B9B9B')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
          .margin({ top: 8 });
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