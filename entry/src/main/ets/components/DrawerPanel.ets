@Component
export struct DrawerPanel {
  @Prop isOpen: boolean = false;
  onClose: () => void = () => {};
  onNavigateToStatistics: () => void = () => {};
  onNavigateToSettings: () => void = () => {};

  build() {
    Stack() {
      if (this.isOpen) {
        Column() {
          Divider()
            .width('100%')
            .height('100%')
            .backgroundColor('rgba(0, 0, 0, 0.3)')
            .onClick(() => this.onClose());
        };
      }

      Row() {
        Column() {
          Text('习惯管理')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#4A4A4A')
            .margin({ top: 60, bottom: 24 });

          List() {
            ListItem() {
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
            };

            ListItem() {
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
            };

            ListItem() {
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
            };
          }
        }
        .width('70%')
        .height('100%')
        .backgroundColor('#FFFFFF')
        .padding({ left: 24, right: 24 })
        .translate({ x: this.isOpen ? '0%' : '-100%' });
      }
      .width('100%')
      .height('100%');
    }
    .width('100%')
    .height('100%');
  }
}
