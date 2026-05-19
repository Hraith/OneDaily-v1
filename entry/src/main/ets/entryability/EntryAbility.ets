import UIAbility from '@ohos.app.ability.UIAbility';
import window from '@ohos.window';
import { StoreService } from '../services/StoreService';
import { Want, AbilityConstant } from '@kit.AbilityKit';

export default class EntryAbility extends UIAbility {
  async onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): Promise<void> {
    await StoreService.getInstance().init(this.context);
  }

  onDestroy(): void {
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (err: Error) => {
      if (err.code) {
        return;
      }
    });
  }
}