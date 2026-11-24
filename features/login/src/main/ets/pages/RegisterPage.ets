import { HMRouter, HMRouterMgr } from '@hadss/hmrouter'
import { font, promptAction } from '@kit.ArkUI'
import { GlassInput } from '../components/GlassInput'
import { LoginParam, regUser } from '../model/UserData'

@HMRouter({pageUrl:'RegisterPage'})
// @Entry
@ComponentV2
export struct RegisterPage {
  aboutToAppear(): void {
    font.registerFont({
      familyName:'HeiTi',
      familySrc:$rawfile('fonts/HeiTi.ttf')
    })
  }
  @Local phone: string = ''
  @Local code: string = ''
  @Local password: string = ''
  @Local password2: string = ''
  @Local agreed: boolean = false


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
          InputCard({ text: '手机号', placeholder: '用于接收验证码', isPassWord: false, value: this.phone, onInput: (v: string) => { this.phone = v } })
          Column({ space: 5 }) {
            Text('验证码')
              .fontSize(14)
              .fontColor('#f3909b94')
            Row({ space: 10 }) {
              GlassInput({ placeholder: '请输入验证码' ,onValueChange:(v:string) => {this.code=v},value:this.code})
                .layoutWeight(1)
              Button('获取验证码')
                .borderRadius(12)
                .padding({ left: 12, right: 12 })
                .fontSize(13)
                .fontColor('#FF8A5C')
                .backgroundColor('rgba(255,138,92,0.12)')
                .border({ width: 1, color: '#FF8A5C' })
                .onClick(() => {
                  this.code='123456'
                  promptAction.showToast({message:'验证码已发送'})
                })
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
          InputCard({ text: '设置密码', placeholder: '密码8-16位', isPassWord: true, value: this.password, onInput: (v: string) => { this.password = v } })
          InputCard({ text: '确认密码', placeholder: '请再次输入密码', isPassWord: true, value: this.password2, onInput: (v: string) => { this.password2 = v } })
          Row({space: 6}) {
            Checkbox()
              .shape(CheckBoxShape.ROUNDED_SQUARE)
              .selectedColor('#FF5A36')
              .size({ width: 16, height: 16 })
              .onChange((v: boolean) => { this.agreed = v })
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
            .onClick(async () => {
              if (!this.phone || !this.code || !this.password) {
                promptAction.showToast({ message: '请填完手机号、验证码和密码' })
                return
              }
              if (this.password.length < 8 || this.password.length > 16) {
                promptAction.showToast({ message: '密码为8-16位' })
                return
              }
              if (this.password !== this.password2) {
                promptAction.showToast({ message: '两次密码不一致' })
                return
              }
              if (!this.agreed) {
                promptAction.showToast({ message: '请先阅读并同意协议' })
                return
              }
              const u: LoginParam = { phoneNumber: this.phone, code: this.code, passWord: this.password }
              try {
                const res = await regUser(u)
                if (res.code === 200) {
                  promptAction.showToast({ message: '注册成功' })
                  HMRouterMgr.pop()
                } else {
                  promptAction.showToast({ message: res.msg })
                }
              } catch (e) {
                promptAction.showToast({ message: '连不上服务器' })
              }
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
              .onClick(() => {
                HMRouterMgr.push({
                  navigationId:'mainNavigation',
                  pageUrl: 'LoginPage'
                })
              })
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



@ComponentV2
struct InputCard {
  @Param text: string = ''
  @Param placeholder: string = ''
  @Param isPassWord: boolean = false
  @Param value: string = ''
  @Event onInput: (v: string) => void = () => {}
  build() {
    Column({ space: 5 }) {
      Text(this.text)
        .fontSize(14)
        .fontColor('#f3909b94')
      GlassInput({ placeholder: this.placeholder, isPassWord: this.isPassWord, onValueChange: (v: string) => { this.onInput(v) }, value: this.value })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }
}
