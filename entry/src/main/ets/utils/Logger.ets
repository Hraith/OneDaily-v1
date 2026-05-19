import { hiLog } from '@ohos.hilog';

const DOMAIN = 0xFF00;
const TAG = 'OneDaily';

export class Logger {
  static debug(msg: string, ...args: Object[]): void {
    hiLog.debug(DOMAIN, TAG, msg, args);
  }

  static info(msg: string, ...args: Object[]): void {
    hiLog.info(DOMAIN, TAG, msg, args);
  }

  static warn(msg: string, ...args: Object[]): void {
    hiLog.warn(DOMAIN, TAG, msg, args);
  }

  static error(msg: string, ...args: Object[]): void {
    hiLog.error(DOMAIN, TAG, msg, args);
  }
}