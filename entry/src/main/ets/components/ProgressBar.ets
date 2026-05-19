@Component
export struct ProgressBar {
  @Prop completed: number = 0;
  @Prop total: number = 0;

  build() {
    Column() {
      Row() {
        Text(`今日进度：${this.completed}/${this.total}`)
          .fontSize(14)
          .fontColor('#4A4A4A');
      }
      .width('100%')
      .margin({ bottom: 8 });

      Stack() {
        Row() {
          Divider()
            .width('100%')
            .height(8)
            .backgroundColor('#E0E0E0')
            .borderRadius(4);
        };

        Row() {
          Divider()
            .width(`${this.total > 0 ? (this.completed / this.total * 100) : 0}%`)
            .height(8)
            .backgroundColor('#7ED3B2')
            .borderRadius(4);
        }
        .width('100%');
      }
      .width('100%')
      .height(8);
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF');
  }
}
