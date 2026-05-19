import notificationManager from '@ohos.notificationManager';
import { Logger } from '../utils/Logger';

export class NotificationService {
  private static instance: NotificationService;

  static getInstance(): NotificationService {
    if (!NotificationService.instance) {
      NotificationService.instance = new NotificationService();
    }
    return NotificationService.instance;
  }

  async requestPermission(): Promise<boolean> {
    try {
      const result = await notificationManager.requestEnableNotification();
      Logger.info('Notification permission: %{public}s', result);
      return result;
    } catch (e) {
      Logger.error('requestEnableNotification failed: %{public}s', JSON.stringify(e));
      return false;
    }
  }

  async scheduleReminder(habitId: string, habitName: string, time: string): Promise<void> {
    try {
      Logger.info('Schedule reminder for %{public}s at %{public}s', habitName, time);

      const notificationContent: notificationManager.NotificationContent = {
        contentType: notificationManager.ContentType.NOTIFICATION_CONTENT_BASIC_TEXT,
        normal: {
          title: '习惯提醒',
          text: `该打卡「${habitName}」了，别忘了今天的坚持！`
        }
      };

      const request: notificationManager.NotificationRequest = {
        id: hashCode(habitId),
        content: notificationContent,
        slotType: notificationManager.SlotType.CONTENT_INFORMATION
      };

      await notificationManager.publish(request);
      Logger.info('Notification published for %{public}s', habitName);
    } catch (e) {
      Logger.error('scheduleReminder failed: %{public}s', JSON.stringify(e));
    }
  }

  async cancelReminder(habitId: string): Promise<void> {
    try {
      await notificationManager.cancel(hashCode(habitId));
      Logger.info('Reminder canceled for habit %{public}s', habitId);
    } catch (e) {
      Logger.error('cancelReminder failed: %{public}s', JSON.stringify(e));
    }
  }
}

function hashCode(str: string): number {
  let hash = 0;
  for (let i = 0; i < str.length; i++) {
    const char = str.charCodeAt(i);
    hash = ((hash << 5) - hash) + char;
    hash = hash & hash;
  }
  return Math.abs(hash);
}