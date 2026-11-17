import { HMRouter, HMRouterMgr } from '@hadss/hmrouter'
import { PreferencesUtil } from '@pura/harmony-utils'
import { preferences } from '@kit.ArkData'
import { router } from '@kit.ArkUI'

// @Entry
@HMRouter({ pageUrl: 'PrivacyPage' })
@ComponentV2
export struct PrivacyPage {
  aboutToAppear(): void {
    PreferencesUtil.get('privacy', false).then((value:preferences.ValueType) => {
      if (!value) {
        HMRouterMgr.push({
          navigationId: 'mainNavigation',
          pageUrl: 'UserPrivacyDialog'
        })
      }else {
        PreferencesUtil.getBooleanSync('isLogin', false) ? router.replaceUrl({ url: 'pages/MainPage' }) : HMRouterMgr.replace({
          navigationId: 'mainNavigation',
          pageUrl: 'LoginPage'
        })
      }
    })
  }
  build() {
    Stack() {
      Column() {
        Blank().layoutWeight(1)
        Image($r('app.media.logo2'))
          .width(210)
          .height(200)
          .borderRadius(20)
          .offset({top:-100})
        // Text('跑道白')
        //   .fontSize(26)
        //   .fontWeight(FontWeight.Medium)
        //   .fontColor(Color.Black)
        //   .margin({ top: 8 })
        Blank().layoutWeight(1)
        Text('济ICP备123456号-7B')
          .fontSize(12)
          .fontColor(Color.Black)
          .margin({ bottom: 24 })
      }
      .width('100%')
      .height('100%')
      Button('跳过')
        .onClick(() => {
          HMRouterMgr.push({
            navigationId: 'mainNavigation',
            pageUrl: 'LoginPage'
          })
        })
        .width(80)
        .height(40)
        .type(ButtonType.Capsule)
        .alignSelf(ItemAlign.Center)
        .fontColor(Color.White)
        .backgroundColor('#ff4e4747')
        .position({right:20, bottom: 15 })
    }
    .width('100%')
    .height('100%')
  }
}
