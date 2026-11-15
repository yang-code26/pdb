import { HMRouter, HMRouterMgr } from '@hadss/hmrouter'
import { font} from '@kit.ArkUI'
import { GlassInput } from '../components/GlassInput'
@HMRouter({pageUrl:'RegisterPage'})
@Entry
@ComponentV2
struct RegisterPage {
  aboutToAppear(): void {
    font.registerFont({
      familyName:'HeiTi',
      familySrc:$rawfile('fonts/HeiTi.ttf')
    })
  }
  @Builder
  InputCard(text:string,placeholder:string,isPassWord: boolean){
    Column({space:5}){
      Text(text)
        .fontSize(14)
        .fontColor('#f3909b94')
      GlassInput({placeholder,isPassWord})
    }.width('100%')
    .alignItems(HorizontalAlign.Start)
  }
  build() {
    Stack() {
      Image($r('app.media.denglu_1'))
        .objectFit(ImageFit.Cover)
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0, 10, 25, 0.45)')
      Column() {
        Text('注册')
          .fontColor(Color.White)
          .fontFamily('HeiTi')
          .fontSize(50)
          .fontStyle(FontStyle.Normal)
          .margin({top:30,bottom:10})
        Text('填完这几项，就能开始记录你的第一公里')
          .fontSize(13)
          .fontColor('rgba(255,255,255,0.62)')
          .margin({ bottom: 22 })
        Column({space:15}){
          this.InputCard('手机号','用于接收验证码',false)
          Column({ space: 5 }) {
            Text('验证码')
              .fontSize(14)
              .fontColor('#f3909b94')
            Row({ space: 10 }) {
              GlassInput({ placeholder: '6位数字' })
                .layoutWeight(1)
              Button('获取验证码')
                .borderRadius(12)
                .padding({ left: 12, right: 12 })
                .fontSize(13)
                .fontColor('#FF8A5C')
                .backgroundColor('rgba(255,138,92,0.12)')
                .border({ width: 1, color: '#FF8A5C' })
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
          this.InputCard('设置密码','设置密码',true )
          this.InputCard('确认密码','确认密码',true )
          Row({space: 6}) {
            Checkbox()
              .shape(CheckBoxShape.ROUNDED_SQUARE)
              .selectedColor('#FF5A36')
              .size({ width: 16, height: 16 })
            Text() {
              Span('我已阅读并同意 ')
              Span('《跑道白用户服务协议》').fontColor('#FF8A5C')
                .onClick(() => {
                  HMRouterMgr.push({
                    navigationId:'mainNavigation',
                    pageUrl: 'UserAgreementPage'
                  })
                })
              Span('《跑道白校园运动安全告知》').fontColor('#FF8A5C')
                .onClick(() => {
                  HMRouterMgr.push({
                    navigationId:'mainNavigation',
                    pageUrl: 'SportSafetyNoticePage'
                  })
                })
              Span(' 与 ')
              Span('《跑道白隐私政策》').fontColor('#FF8A5C')
                .onClick(() => {
                  HMRouterMgr.push({
                    navigationId:'mainNavigation',
                    pageUrl: 'PrivacyPolicyPage'
                  })
                })
            }
            .layoutWeight(1)
            .fontSize(12)
            .fontColor('#B9CDBE')
          }
          .width('100%')
          Button('注  册', { type: ButtonType.Capsule })
            .onClick(() => {
              HMRouterMgr.push({
                navigationId:'mainNavigation',
                pageUrl: 'LocalPage'
              })
            })
            .width('100%')
            .height(50)
            .backgroundColor(Color.White)
            .fontColor('#ff14241c')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
          Text() {
            Span('已有账号？ ').fontColor('#B9CDBE')
            Span('去登录').fontColor('#FF8A5C')
          }
          .width('100%')
          .textAlign(TextAlign.Center)
          .fontSize(12)
        }
        .height('70%')
        .width('100%')
        .padding(24)
        .alignItems(HorizontalAlign.Start)
        .borderRadius(24)
        .backgroundColor('rgba(22, 42, 30, 0.45)')
        .border({ width: 1, color: 'rgba(255,255,255,0.18)' })

      }
      .width('100%')
      .height('100%')
      .padding(20)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}
