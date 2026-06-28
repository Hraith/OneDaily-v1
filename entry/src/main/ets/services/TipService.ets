import http from '@ohos.net.http';
import { Habit } from '../models/Habit';
import { AiConfig, DEFAULT_AI_CONFIG } from '../config/AiConfig';
import { getPresetTip } from '../config/TipPresets';

const TIMEOUT_MS = 5000;

interface HttpHeader {
  key: string;
  value: string;
}

interface ChatMessage {
  role: string;
  content: string;
}

interface ChatRequestBody {
  model: string;
  messages: ChatMessage[];
}

interface AiHttpResponse {
  responseCode: number;
  result: string;
}

class TipService {
  private static instance: TipService;
  private config: AiConfig = DEFAULT_AI_CONFIG;

  static getInstance(): TipService {
    if (!TipService.instance) {
      TipService.instance = new TipService();
    }
    return TipService.instance;
  }

  updateConfig(config: AiConfig) {
    this.config = config;
  }

  async getTip(habit: Habit): Promise<string> {
    if (this.config.provider === 'mock') {
      return this.getMockTip(habit);
    }

    try {
      const tip = await this.requestAiTip(habit);
      if (tip && tip.length > 0) {
        return tip.length > 20 ? tip.substring(0, 20) + '…' : tip;
      }
    } catch (e) {
      console.error('AI tip request failed:', e);
    }

    return getPresetTip(habit.name);
  }

  private async requestAiTip(habit: Habit): Promise<string> {
    const headers: HttpHeader[] = [];
    let body: string = '';
    const url: string = this.buildUrl(habit);

    console.info('TipService request:', url, 'model:', this.config.model, 'provider:', this.config.provider);

    if (this.config.provider === 'minimax') {
      const authHeader: HttpHeader = { key: 'Authorization', value: 'Bearer ' + this.config.apiKey };
      const contentHeader: HttpHeader = { key: 'Content-Type', value: 'application/json' };
      headers.push(authHeader);
      headers.push(contentHeader);
      body = this.buildChatBody(habit);
    } else if (this.config.provider === 'wenxin') {
      const contentHeader: HttpHeader = { key: 'Content-Type', value: 'application/json' };
      headers.push(contentHeader);
      body = this.buildChatBody(habit);
    } else if (this.config.provider === 'openai' || this.config.provider === 'volcengine' || this.config.provider === 'deepseek') {
      const authHeader: HttpHeader = { key: 'Authorization', value: 'Bearer ' + this.config.apiKey };
      const contentHeader: HttpHeader = { key: 'Content-Type', value: 'application/json' };
      headers.push(authHeader);
      headers.push(contentHeader);
      body = this.buildChatBody(habit);
    }

    console.info('TipService body:', body);

    const httpRequest = http.createHttp();
    try {
      const result: AiHttpResponse = await httpRequest.request(url, {
        method: http.RequestMethod.POST,
        header: headers,
        extraData: body,
        connectTimeout: TIMEOUT_MS,
        readTimeout: TIMEOUT_MS,
        usingCache: false,
      }) as AiHttpResponse;
      console.info('TipService response code:', result.responseCode, 'result:', result.result);
      return this.parseAiResponse(result.result);
    } finally {
      httpRequest.destroy();
    }
  }

  private buildUrl(habit: Habit): string {
    if (this.config.provider === 'minimax') {
      return this.config.baseUrl + '/v1/text/chatcompletion_v2';
    } else if (this.config.provider === 'wenxin') {
      return this.config.baseUrl + '/rpc/2.0/ai_custom/v1/wenxinworkshop/chat/completions';
    } else if (this.config.provider === 'openai') {
      return this.config.baseUrl + '/v1/chat/completions';
    } else if (this.config.provider === 'volcengine') {
      return this.config.baseUrl + '/chat/completions';
    } else if (this.config.provider === 'deepseek') {
      return this.config.baseUrl + '/chat/completions';
    }
    return '';
  }

  private buildChatBody(habit: Habit): string {
    const userMsg: ChatMessage = { role: 'user', content: '请为习惯"' + habit.name + '"生成一条20字以内的鼓励打卡提示语，只需要返回提示语，不需要其他内容。' };
    const reqBody: ChatRequestBody = { model: this.config.model, messages: [userMsg] };
    return JSON.stringify(reqBody);
  }

  private parseAiResponse(response: string): string {
    try {
      const parsed: Object = JSON.parse(response);

      if (this.config.provider === 'minimax') {
        const respObj = parsed as Record<string, Object>;
        const choices = respObj['choices'] as Array<Object>;
        if (choices && choices.length > 0) {
          const firstChoice = choices[0] as Record<string, Object>;
          const messages = firstChoice['messages'] as Array<Object>;
          if (messages && messages.length > 0) {
            const msg = messages[0] as Record<string, string>;
            const content = msg['content'];
            return typeof content === 'string' ? content.trim() : '';
          }
        }
      } else if (this.config.provider === 'wenxin') {
        const respObj = parsed as Record<string, Object>;
        const choices = respObj['choices'] as Array<Object>;
        if (choices && choices.length > 0) {
          const firstChoice = choices[0] as Record<string, Object>;
          const messages = firstChoice['messages'] as Array<Object>;
          if (messages && messages.length > 0) {
            const msg = messages[0] as Record<string, string>;
            const content = msg['content'];
            return typeof content === 'string' ? content.trim() : '';
          }
        }
      } else if (this.config.provider === 'openai' || this.config.provider === 'volcengine' || this.config.provider === 'deepseek') {
        const respObj = parsed as Record<string, Object>;
        const choices = respObj['choices'] as Array<Object>;
        if (choices && choices.length > 0) {
          const firstChoice = choices[0] as Record<string, Object>;
          const message = firstChoice['message'] as Record<string, string>;
          const content = message['content'];
          return typeof content === 'string' ? content.trim() : '';
        }
      }
    } catch (e) {
      console.error('parseAiResponse failed:', e);
    }
    return '';
  }

  private getMockTip(habit: Habit): string {
    return getPresetTip(habit.name);
  }
}

export default TipService;