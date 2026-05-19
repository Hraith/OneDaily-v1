export class DateUtils {
  static getToday(): string {
    const now = new Date();
    return DateUtils.formatDate(now);
  }

  static formatDate(date: Date): string {
    const year = date.getFullYear();
    const month = String(date.getMonth() + 1).padStart(2, '0');
    const day = String(date.getDate()).padStart(2, '0');
    return `${year}-${month}-${day}`;
  }

  static parseDate(dateStr: string): Date {
    const parts = dateStr.split('-').map(Number);
    return new Date(parts[0], parts[1] - 1, parts[2]);
  }

  static getDaysBetween(startDate: string, endDate: string): number {
    const start = DateUtils.parseDate(startDate);
    const end = DateUtils.parseDate(endDate);
    const diffTime = Math.abs(end.getTime() - start.getTime());
    return Math.ceil(diffTime / (1000 * 60 * 60 * 24));
  }

  static addDays(dateStr: string, days: number): string {
    const date = DateUtils.parseDate(dateStr);
    date.setDate(date.getDate() + days);
    return DateUtils.formatDate(date);
  }

  static getWeekDates(): string[] {
    const today = new Date();
    const dates: string[] = [];
    for (let i = 6; i >= 0; i--) {
      const date = new Date(today);
      date.setDate(today.getDate() - i);
      dates.push(DateUtils.formatDate(date));
    }
    return dates;
  }
}