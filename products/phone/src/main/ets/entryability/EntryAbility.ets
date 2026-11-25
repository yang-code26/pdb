import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { HMRouterMgr } from '@hadss/hmrouter';
import { IBestInit } from "@ibestservices/ibest-ui"
import { MapsInitializer } from '@amap/amap_lbs_map3d'
import { AMapPrivacyShowStatus, AMapPrivacyInfoStatus, AMapPrivacyAgreeStatus } from '@amap/amap_lbs_common'


const DOMAIN = 0x0000;

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {

    // 高德 SDK 隐私合规：必须在任何高德接口之前调用，三个状态都要是 Did(=true)
    MapsInitializer.updatePrivacyShow(
      AMapPrivacyShowStatus.DidShow,      // 已向用户展示隐私说明
      AMapPrivacyInfoStatus.DidContain,   // 隐私说明里已包含高德 SDK 条款
      this.context
    )
    MapsInitializer.updatePrivacyAgree(
      AMapPrivacyAgreeStatus.DidAgree,    // 用户已同意
      this.context
    )



    HMRouterMgr.init({
      context: this.context
    })
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', 'Failed to set colorMode. Cause: %{public}s', JSON.stringify(err));
    }
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onCreate');
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    // Main window is created, set main page for this ability
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageCreate');

    // 沉浸式：窗口级设置，一次生效，所有页面通用
    try {
      let mainWindow: window.Window = windowStage.getMainWindowSync()
      mainWindow.setWindowLayoutFullScreen(true)
      // 把系统栏安全区高度存起来，页面里用 AppStorage 取值做 padding。
      // 沉浸式全屏后页面不会自动避让状态栏/挖孔，统一从这里读取，所有详情页共用。
      try {
        const avoidArea = mainWindow.getWindowAvoidArea(window.AvoidAreaType.TYPE_SYSTEM)
        const raw: number = px2vp(avoidArea.topRect.height)
        // 真机上偶尔会返回异常大值，限制在合理区间，避免误把整屏顶下去
        const topSafe: number = raw > 0 && raw < 80 ? raw : 0
        AppStorage.setOrCreate<number>('topSafeHeight', topSafe)
      } catch (err2) {
        AppStorage.setOrCreate<number>('topSafeHeight', 0)
      }
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', 'Failed to set fullscreen. Cause: %{public}s', JSON.stringify(err));
    }

    // 入口固定加载 Index，路由由 Index 里的 HMNavigation 负责
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, 'testTag', 'Succeeded in loading the content.');

      // 在此处初始化组件库!!!
      // 在此处初始化组件库!!!
      // 在此处初始化组件库!!!
      IBestInit(windowStage, this.context)
    });
  }

  onWindowStageDestroy(): void {
    // Main window is destroyed, release UI related resources
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    // Ability has brought to foreground, request UI resources
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    // Ability has back to background
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onBackground');
  }
}
