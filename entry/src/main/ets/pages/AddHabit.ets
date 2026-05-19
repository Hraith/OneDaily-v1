import router from '@ohos.router';
import { Habit, createHabit } from '../models/Habit';
import { StoreService } from '../services/StoreService';
import { NotificationService } from '../services/NotificationService';

@Entry
@Component
struct AddHabit {
  @State name: string = '';
  @State description: string = '';
  @State selectedIcon: string = '🎯';
  @State selectedColor: string = '#F5A623';
  @State reminderTime: string = '21:00';
  @State enableReminder: boolean = false;
  @State isSaving: boolean = false;

  private storeService = StoreService.getInstance();
  private notificationService = NotificationService.getInstance();

  private icons = ['🎯', '📚', '🏃', '💪', '🧘', '💤', '💧', '🥗', '✍️', '🎨', '🎵', '📝'];
  private colors = ['#F5A623', '#7ED3B2', '#FF6B6B', '#4A90D9', '#9B59B6', '#1ABC9C'];

  async handleSave() {
    if (!this.name.trim()) {
      return;
    }

    this.isSaving = true;
    try {
      const habit = createHabit(this.name.trim(), this.selectedIcon, this.selectedColor);
      habit.description = this.description;
      habit.reminderTime = this.reminderTime;
      habit.enableReminder = this.enableReminder;

      await this.storeService.saveHabit(habit);

      if (this.enableReminder) {
        await this.notificationService.scheduleReminder(habit.id, habit.name, habit.reminderTime);
      }

      router.back();
    } finally {
      this.isSaving = false;
    }
  }

  build() {
    Column() {
      Row() {
        Text('←')
          .fontSize(24)
          .fontColor('#4A4A4A')
          .onClick(() => router.back());

        Text('添加习惯')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#4A4A4A')
          .margin({ left: 16 });

        Blank();

        Button('保存')
          .fontSize(16)
          .fontColor('#FFFFFF')
          .backgroundColor('#F5A623')
          .borderRadius(8)
          .padding({ left: 16, right: 16, top: 8, bottom: 8 })
          .enabled(!this.isSaving && !!this.name.trim())
          .onClick(() => this.handleSave());
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#FFF8F0');

      Scroll() {
        Column() {
          Column() {
            Text('习惯名称')
              .fontSize(14)
              .fontColor('#9B9B9B')
              .margin({ bottom: 8 });

            TextInput({ placeholder: '例如：早睡早起' })
              .width('100%')
              .height(48)
              .backgroundColor('#FFFFFF')
              .borderRadius(8)
              .fontSize(16)
              .onChange((value: string) => this.name = value);
          }
          .width('100%')
          .padding(16);

          Column() {
            Text('选择图标')
              .fontSize(14)
              .fontColor('#9B9B9B')
              .margin({ bottom: 8 });

            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(this.icons, (icon: string) => {
                Text(icon)
                  .fontSize(28)
                  .padding(8)
                  .backgroundColor(this.selectedIcon === icon ? '#F5A623' : '#FFFFFF')
                  .borderRadius(8)
                  .onClick(() => this.selectedIcon = icon);
              });
            }
          }
          .width('100%')
          .padding(16);

          Column() {
            Text('选择颜色')
              .fontSize(14)
              .fontColor('#9B9B9B')
              .margin({ bottom: 8 });

            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(this.colors, (color: string) => {
                Circle()
                  .size({ width: 40, height: 40 })
                  .fill(color)
                  .stroke(this.selectedColor === color ? '#4A4A4A' : 'transparent')
                  .strokeWidth(3)
                  .onClick(() => this.selectedColor = color);
              });
            }
          }
          .width('100%')
          .padding(16);

          Column() {
            Row() {
              Text('开启提醒')
                .fontSize(16)
                .fontColor('#4A4A4A');

              Blank();

              Toggle({ type: ToggleType.Switch, isOn: this.enableReminder })
                .selectedColor('#7ED3B2')
                .onChange((isOn: boolean) => this.enableReminder = isOn);
            }
            .width('100%');

            if (this.enableReminder) {
              Row() {
                Text('提醒时间')
                  .fontSize(14)
                  .fontColor('#9B9B9B');

                Blank();

                TextPicker({ range: this.generateTimeRange() })
                  .width(120)
                  .onChange((value: string | string[]) => {
                    const selectedTime = typeof value === 'string' ? value : value[0];
                    this.reminderTime = selectedTime;
                  });
              }
              .width('100%')
              .margin({ top: 12 });
            }
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
          .margin({ left: 16, right: 16 });
        }
      }
      .width('100%')
      .layoutWeight(1)
      .backgroundColor('#FFF8F0');
    }
    .width('100%')
    .height('100%');
  }

  generateTimeRange(): string[] {
    const times: string[] = [];
    for (let h = 0; h < 24; h++) {
      for (let m = 0; m < 60; m += 30) {
        times.push(`${String(h).padStart(2, '0')}:${String(m).padStart(2, '0')}`);
      }
    }
    return times;
  }
}