export type AiProvider = 'mock' | 'minimax' | 'wenxin' | 'openai' | 'volcengine' | 'deepseek';

export interface AiConfig {
  provider: AiProvider;
  apiKey: string;
  baseUrl: string;
  model: string;
}

export const DEFAULT_AI_CONFIG: AiConfig = {
  provider: 'deepseek',
  apiKey: 'sk-c5f4d33260024d67a0fdc0476e7f7a09',
  baseUrl: 'https://api.deepseek.com',
  model: 'deepseek-v4-flash',
} as AiConfig;