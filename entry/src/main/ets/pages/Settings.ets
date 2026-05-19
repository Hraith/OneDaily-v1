import router from '@ohos.router';
import { NotificationService } from '../services/NotificationService';

@Entry
@Component
struct Settings {
  @State notificationEnabled: boolean = true;

  private notificationService = NotificationService.getInstance();

  async aboutToAppear() {
    this.notificationEnabled = await this.notificationService.requestPermission();
  }

  build() {
    Column() {
      Row() {
        Text('←')
          .fontSize(24)
          .fontColor('#4A4A4A')
          .onClick(() => router.back());

        Text('设置')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#4A4A4A')
          .margin({ left: 16 });
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#FFF8F0');

      Scroll() {
        Column() {
          Column() {
            Row() {
              Text('通知权限')
                .fontSize(16)
                .fontColor('#4A4A4A');

              Blank();

              Toggle({ type: ToggleType.Switch, isOn: this.notificationEnabled })
                .selectedColor('#7ED3B2')
                .onChange((isOn: boolean) => {
                  this.notificationEnabled = isOn;
                });
            }
            .width('100%');

            Text('开启后，习惯提醒将准时通知您')
              .fontSize(12)
              .fontColor('#9B9B9B')
              .alignSelf(ItemAlign.Start)
              .margin({ top: 4 });
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .margin({ left: 16, right: 16, top: 16 });

          Column() {
            Text('关于')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#4A4A4A')
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 12 });

            Row() {
              Text('应用名称')
                .fontSize(14)
                .fontColor('#9B9B9B');
              Blank();
              Text('每日一事')
                .fontSize(14)
                .fontColor('#4A4A4A');
            }
            .width('100%')
            .padding({ top: 8, bottom: 8 });

            Row() {
              Text('版本')
                .fontSize(14)
                .fontColor('#9B9B9B');
              Blank();
              Text('1.0.0')
                .fontSize(14)
                .fontColor('#4A4A4A');
            }
            .width('100%')
            .padding({ top: 8, bottom: 8 });

            Text('一款帮助您养成好习惯的温暖应用')
              .fontSize(12)
              .fontColor('#9B9B9B')
              .alignSelf(ItemAlign.Start)
              .margin({ top: 8 });
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .margin({ left: 16, right: 16, top: 16 });
        }
      }
      .width('100%')
      .layoutWeight(1)
      .backgroundColor('#FFF8F0');
    }
    .width('100%')
    .height('100%');
  }
}