export interface TipPreset {
  keywords: string[];
  tip: string;
}

export const DEFAULT_TIP = '完成比完美更重要，继续加油';

export function getPresetTip(habitName: string): string {
  const name: string = habitName.toLowerCase();
  const presets: TipPreset[] = [
    { keywords: ['运动', '跑步', '健身', '锻炼', '瑜伽', '拉伸'], tip: '坚持运动，身体已经在悄悄改变' } as TipPreset,
    { keywords: ['读书', '阅读', '看书'], tip: '阅读是精神的粮食，日积月累终成大海' } as TipPreset,
    { keywords: ['早起', '早睡', '睡眠'], tip: '清晨的第一缕阳光，属于早起的你' } as TipPreset,
    { keywords: ['喝水', '健康'], tip: '身体70%是水，养成喝水好习惯' } as TipPreset,
    { keywords: ['冥想', '正念', '放松'], tip: '此刻的宁静，是最好的礼物' } as TipPreset,
    { keywords: ['背单词', '英语', '学习'], tip: '每天积累一点，进步超乎想象' } as TipPreset,
  ];
  for (let i = 0; i < presets.length; i++) {
    const preset: TipPreset = presets[i];
    const keywords: string[] = preset.keywords;
    for (let j = 0; j < keywords.length; j++) {
      if (name.includes(keywords[j].toLowerCase())) {
        return preset.tip;
      }
    }
  }
  return DEFAULT_TIP;
}