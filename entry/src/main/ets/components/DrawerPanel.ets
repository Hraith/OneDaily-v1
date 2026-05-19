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
          .onClick(() => this.onClose());
      }

      // 抽屉内容 - 从左侧滑入
      Column() {
        Text('习惯管理')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#4A4A4A')
          .margin({ top: 60, bottom: 24 })
          .width('100%');

        Row() {
          Text('📊')
            .fontSize(20)
            .margin({ right: 12 });
          Text('统计数据')
            .fontSize(16)
            .fontColor('#4A4A4A');
        }
        .width('100%')
        .padding({ top: 12, bottom: 12 })
        .onClick(() => this.onNavigateToStatistics());

        Divider();

        Row() {
          Text('⚙️')
            .fontSize(20)
            .margin({ right: 12 });
          Text('设置')
            .fontSize(16)
            .fontColor('#4A4A4A');
        }
        .width('100%')
        .padding({ top: 12, bottom: 12 })
        .onClick(() => this.onNavigateToSettings());

        Divider();

        Row() {
          Text('ℹ️')
            .fontSize(20)
            .margin({ right: 12 });
          Text('关于')
            .fontSize(16)
            .fontColor('#4A4A4A');
        }
        .width('100%')
        .padding({ top: 12, bottom: 12 });

        Blank();

        Row() {
          Text('v1.0.0')
            .fontSize(12)
            .fontColor('#9B9B9B');
        }
        .margin({ bottom: 20 });
      }
      .width('75%')
      .height('100%')
      .backgroundColor('#FFFFFF')
      .padding({ left: 20, right: 20 })
      .alignItems(HorizontalAlign.Start)
      .translate({ x: this.isOpen ? 0 : '-75%' });
    }
    .width('100%')
    .height('100%');
  }
}