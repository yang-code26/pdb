import { HMRouter, HMRouterMgr } from '@hadss/hmrouter'
import { font, promptAction} from '@kit.ArkUI'
import { PreferencesUtil } from '@pura/harmony-utils'
import { GlassInput } from '../components/GlassInput'
import { login, LoginParam } from '../model/UserData'
import { LoginBus } from '../utils/LoginBus'

@HMRouter({pageUrl:'LoginPage'})
// @Entry
@ComponentV2
export struct LoginPage {
  @Local phone :string = ''
  @Local passWord : string = ''
  @Local agreed : boolean = false
  aboutToAppear(): void {
    font.registerFont({
      familyName:'HeiTi',
      familySrc:$rawfile('fonts/HeiTi.ttf')
    })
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
        Text('跑道白')
          .fontColor(Color.White)
          .fontFamily('HeiTi')
          .fontSize(50)
          .fontStyle(FontStyle.Normal)
          .margin({top:30,bottom:10})
        Text('把每一步，跑成看得见的成绩')
          .fontColor('#ffeef2f5')
          .fontSize(14)
          .margin({bottom:35})
        Text('全校12,406人在跑，本周里程3,218km')
          .fontColor('#ffd8dee3')
          .fontSize(12)
          .margin({bottom:40})
        Column({space:15}){
            Text('手机号登录')
              .fontColor(Color.White)
              .fontWeight(FontWeight.Bold)
            GlassInput({
              placeholder:'手机号',
              value:this.phone,
              onValueChange:(value:string) => {this.phone = value}
            })
            GlassInput({
              placeholder:'密码',
              isPassWord : true,
              value:this.passWord,
              onValueChange:(value:string) => {this.passWord = value}
            })
            Row(){
              Text('记住我')
                .fontSize(12)
                .fontColor('#f3909b94')
              Text('找回密码')
                .fontSize(12)
                .fontColor('#FF8A5C')
                .onClick(() => {})
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
          Row({space: 6}) {
            Checkbox()
              .shape(CheckBoxShape.ROUNDED_SQUARE)
              .selectedColor('#FF5A36')
              .size({ width: 16, height: 16 })
              .onChange((val:boolean)=>{this.agreed=val})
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
          Button('登  录', { type: ButtonType.Capsule })
            .width('100%')
            .height(50)
            .backgroundColor(Color.White)
            .fontColor('#ff14241c')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .onClick(async () => {
              if(!this.phone || !this.passWord){
                promptAction.showToast({message:'请输入手机号和密码'})
                return
              }
              if(this.passWord.length<8 || this.passWord.length>16){
                promptAction.showToast({message:'密码为8-16位'})
                return
              }
              if(!this.agreed){
                promptAction.showToast({message:'请先阅读并同意协议'})
                return
              }
              const u : LoginParam = {phoneNumber : this.phone , passWord : this.passWord}
              try{
                // console.info('发送的数据: ' + JSON.stringify(u))
                const res = await login(u)
                if(res.code==200){
                  promptAction.showToast({message:'登录成功'})
                  LoginBus.notifyLoginSuccess()
                }else {
                  promptAction.showToast({message:res.msg})
                }
              }catch (e){
                promptAction.showToast({message:'连不上服务器'})
              }
              // promptAction.showToast({ message: this.phone + ' / ' + this.passWord })
              // await PreferencesUtil.put('isLogin',true)
              // HMRouterMgr.replace({
              //   navigationId: 'mainNavigation',
              //   pageUrl: 'LoginPage'
              // })
            })
          Text() {
            Span('没有账号？ ').fontColor('#B9CDBE')
            Span('用手机号注册').fontColor('#FF8A5C')
              .onClick(() =>{
                HMRouterMgr.push({
                  navigationId: 'mainNavigation',
                  pageUrl: 'RegisterPage'
                })
              })
          }
          .width('100%')
          .textAlign(TextAlign.Center)
          .fontSize(12)
        }
        .height('53%')
        .width('100%')
        .padding(24)
        .alignItems(HorizontalAlign.Start)
        .borderRadius(24)
        .backgroundColor('rgba(22, 42, 30, 0.45)')
        .border({ width: 1, color: 'rgba(255,255,255,0.18)' })
        Text('登录即同意《校园跑运动安全告知》')
          .fontColor('#ffd8dee3')
          .fontSize(10)
          .position({bottom:10,right:0,left:0})
          .width('100%')
          .textAlign(TextAlign.Center)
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
