import { Badge } from '../models/Habit';

@Component
export struct BadgeItem {
  @Prop badge: Badge;
  @Prop currentValue: number = 0;

  build() {
    Column() {
      Text(this.badge.unlockedAt !== 0 ? this.getUnlockedIcon() : this.badge.icon)
        .fontSize(24)
        .fontColor(this.badge.unlockedAt !== 0 ? '#F5A623' : '#CCCCCC');

      Text(this.badge.name)
        .fontSize(12)
        .fontColor(this.badge.unlockedAt !== 0 ? '#4A4A4A' : '#CCCCCC')
        .margin({ top: 4 });

      if (this.badge.unlockedAt !== 0) {
        Text('已解锁')
          .fontSize(10)
          .fontColor('#7ED3B2')
          .margin({ top: 2 });
      } else {
        Text('进行中')
          .fontSize(10)
          .fontColor('#E0E0E0')
          .margin({ top: 2 });
      }
    }
    .width(80)
    .alignItems(HorizontalAlign.Center);
  }

  private getUnlockedIcon(): string {
    const iconMap: Record<string, string> = {
      'streak_7': '🏃',
      'streak_30': '🔥',
      'streak_100': '🌟',
      'count_30': '📝',
      'count_100': '📝',
      'count_365': '📝',
    };
    return iconMap[this.badge.id] ?? '✓';
  }
}