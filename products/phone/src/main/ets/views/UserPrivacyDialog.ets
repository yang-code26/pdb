import { HMRouter, HMRouterMgr } from '@hadss/hmrouter'
import { PreferencesUtil } from '@pura/harmony-utils'
import { common } from '@kit.AbilityKit'

// @Entry
@HMRouter({ pageUrl: 'UserPrivacyDialog', dialog: true })
@ComponentV2
export struct UserPrivacyDialog{
  build() {
    Stack(){
      Column(){
        Text('温馨提示')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .margin({bottom:10})
        Column(){
          Scroll(){
            Column(){
              Text(){
                Span('欢迎来到跑道白！为了更好地保障您的权益，同时遵守相关监管要求，我们制定了')
                Span('《跑道白用户服务协议》')
                  .fontColor(Color.Red)
                  .onClick(() => {
                    HMRouterMgr.push({
                      navigationId:'mainNavigation',
                      pageUrl:'UserAgreementPage'
                    })
                  })
                Span('《跑道白隐私政策》')
                  .fontColor(Color.Red)
                  .onClick(() => {
                    HMRouterMgr.push({
                      navigationId:'mainNavigation',
                      pageUrl:'PrivacyPolicyPage'
                    })
                  })
                Span('《跑道白校园运动安全告知》')
                  .fontColor(Color.Red)
                  .onClick(() => {
                    HMRouterMgr.push({
                      navigationId:'mainNavigation',
                      pageUrl:'SportSafetyNoticePage'
                    })
                  })
                Span('，特向您说明如下：')
              }
              Text('1.为了记录您的跑步轨迹并在校园排行榜中展示，我们可能申请您的位置权限（含后台定位），您有权拒绝或取消授权，不影响其他功能的正常使用；')
              Text('2.为了生成个性化的运动报告与头像资料，我们可能申请相机及照片权限；')
              Text('3.为了生成个性化的运动报告与头像资料，我们可能申请相机及照片权限；')
              Text('4.为了生成个性化的运动报告与头像资料，我们可能申请相机及照片权限；')
              Text('跑道白将一如既往地坚守初心，陪你把每一步，跑成看得见的成绩！')
            }
          }.scrollBar(BarState.Off)
        }.layoutWeight(1)
        .margin({bottom:5})
        Column({space:5}){
          Button('同意')
            .onClick(async () => {
              await PreferencesUtil.put('privacy', true)
              HMRouterMgr.pop()
              HMRouterMgr.push({
                navigationId:"mainNavigation",
                pageUrl:"LoginPage"
              })
            })
            .width('100%')
            .height(35)
            .backgroundColor(Color.Red)
          Button('不同意')
            .onClick(async () => {
              await PreferencesUtil.putSync('privacy', false)
              let context = getContext(this) as common.UIAbilityContext
              context.terminateSelf()
            })
            .width('100%')
            .height(35)
            .backgroundColor(Color.Gray)
        }
      }
      .height('60%')
      .width('90%')
      .backgroundColor(Color.White)
      .borderRadius(20)
      .padding(20)
    }
    .height('100%')
    .width('100%')
    .backgroundColor("rgba(0,0,0,0.5)")
    // 沉浸式配置
    .expandSafeArea([SafeAreaType.SYSTEM],[SafeAreaEdge.BOTTOM])
  }
}