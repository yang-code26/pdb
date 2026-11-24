import { HMRouter, HMRouterMgr } from '@hadss/hmrouter'
import { PreferencesUtil } from '@pura/harmony-utils'
import { preferences } from '@kit.ArkData'
import { promptAction, router } from '@kit.ArkUI'

// @Entry
@HMRouter({ pageUrl: 'PrivacyPage' })
@ComponentV2
export struct PrivacyPage {
  @Local count: number = 3
  private jumpTimer: number = 0
  private runCountDown():void{
    this.jumpTimer = setTimeout(() => {
      this.count--
      if (this.count<=0) {
        clearTimeout(this.jumpTimer)
        const token = PreferencesUtil.getSync('token', '') as string
        if (token.length > 0) {
          // 登录过 → 回首页
          router.replaceUrl({ url: 'pages/MainPage' })
        } else {
          // 没登录 → 去登录页
          HMRouterMgr.replace({
            navigationId: 'mainNavigation',
            pageUrl: 'LoginPage'
          })
        }
      }else {
        this.runCountDown()
      }
    },1000)
  }
  aboutToAppear(): void {
    PreferencesUtil.get('privacy', false).then((value:preferences.ValueType) => {
      if (!value) {
        HMRouterMgr.push({
          navigationId: 'mainNavigation',
          pageUrl: 'UserPrivacyDialog'
        })
      }else {
        this.runCountDown()

      }
    })
  }
  aboutToDisappear(): void {
    clearTimeout(this.jumpTimer)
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
      Button(){
        Row({space:5}){
          Text('跳过')
            .fontSize(14)
            .fontColor(Color.White)
          Text(`${this.count}s`)
            .fontSize(14)
            .fontColor(Color.White)
        }
      }
      .width(80)
      .height(40)
      .alignSelf(ItemAlign.Center)
      .type(ButtonType.Capsule)
      .onClick(() => {
        clearTimeout(this.jumpTimer)
        HMRouterMgr.push({
          navigationId: 'mainNavigation',
          pageUrl: 'LoginPage'
        })
      })
        .position({right:20, bottom: 15 })
      .backgroundColor('#54000000')
    }
    .width('100%')
    .height('100%')
  }
}
