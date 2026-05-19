@Component
export struct DrawerPanel {
  @Prop isOpen: boolean = false;
  onClose: () => void = () => {};
  onNavigateToStatistics: () => void = () => {};
  onNavigateToSettings: () => void = () => {};

  build() {
    Stack() {
      // 遮罩层
      if (this.isOpen) {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('rgba(0, 0, 0, 0.3)')
          .onClick(() => {
            this.onClose();
          });
      }

      // 抽屉面板
      Column() {
        Text('习惯管理')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#4A4A4A')
          .margin({ top: 50, bottom: 30 })
          .width('100%');

        Column() {
          Row() {
            Text('📊')
              .fontSize(22)
              .margin({ right: 15 });
            Text('统计数据')
              .fontSize(18)
              .fontColor('#4A4A4A');
            Blank();
            Text('>')
              .fontSize(18)
              .fontColor('#9B9B9B');
          }
          .width('100%')
          .padding({ top: 15, bottom: 15 })
          .onClick(() => {
            this.onNavigateToStatistics();
          });

          Divider();

          Row() {
            Text('⚙️')
              .fontSize(22)
              .margin({ right: 15 });
            Text('设置')
              .fontSize(18)
              .fontColor('#4A4A4A');
            Blank();
            Text('>')
              .fontSize(18)
              .fontColor('#9B9B9B');
          }
          .width('100%')
          .padding({ top: 15, bottom: 15 })
          .onClick(() => {
            this.onNavigateToSettings();
          });

          Divider();

          Row() {
            Text('ℹ️')
              .fontSize(22)
              .margin({ right: 15 });
            Text('关于')
              .fontSize(18)
              .fontColor('#4A4A4A');
            Blank();
            Text('>')
              .fontSize(18)
              .fontColor('#9B9B9B');
          }
          .width('100%')
          .padding({ top: 15, bottom: 15 });
        }
        .width('100%')
        .layoutWeight(1);

        Text('v1.0.0')
          .fontSize(12)
          .fontColor('#9B9B9B')
          .margin({ bottom: 20 });
      }
      .width('70%')
      .height('100%')
      .backgroundColor('#FFFFFF')
      .padding({ left: 25, right: 25 })
      .alignItems(HorizontalAlign.Start)
      .translate({ x: this.isOpen ? '0%' : '-100%' });
    }
    .width('100%')
    .height('100%');
  }
}