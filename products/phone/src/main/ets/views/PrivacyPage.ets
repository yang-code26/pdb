import { HMRouter, HMRouterMgr } from '@hadss/hmrouter'
import { PreferencesUtil } from '@pura/harmony-utils'
import { preferences } from '@kit.ArkData'


@HMRouter({ pageUrl: 'PrivacyPage' })
@ComponentV2
export struct PrivacyPage {
  aboutToAppear(): void {
    // 未同意过隐私协议时，自动弹出隐私提示弹窗
    PreferencesUtil.get('privacy', false).then((value:preferences.ValueType) => {
      if (!value) {
        HMRouterMgr.push({
          navigationId: 'mainNavigation',
          pageUrl: 'UserPrivacyDialog'
        })
      }
    })
  }

  build() {
    Stack() {
      Column() {
        Blank().layoutWeight(1)
        Image($r('app.media.logo1'))
          .width(200)
          .height(88)
          .borderRadius(20)
          .alignSelf(ItemAlign.Center)
        Text('跑道白')
          .fontSize(24)
          .fontWeight(FontWeight.Medium)
          .fontColor(Color.White)
          .margin({ top: 12 })
        Blank().layoutWeight(1)

        Text('济ICP备123456号-7B')
          .fontSize(12)
          .fontColor('#B3FFFFFF')
          .margin({ bottom: 24 })
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }
}
