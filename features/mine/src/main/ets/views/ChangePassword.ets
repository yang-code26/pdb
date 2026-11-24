import { HMRouter, HMRouterMgr } from '@hadss/hmrouter'
import { promptAction } from '@kit.ArkUI'
import { PreferencesUtil } from '@pura/harmony-utils'
import { TopBar } from './TopBar'
import { MineApi } from '../api/MineApi'
// @Entry
@HMRouter({ pageUrl: 'ChangePasswordPage' })
@ComponentV2
export struct ChangePassword {
  @Param phoneNumber: string = ''
  @Local phone: string = ''
  @Local code: string = ''
  @Local password: string = ''
  @Local password2: string = ''

  aboutToAppear(): void {
    this.loadPhone()
  }

  async loadPhone(): Promise<void> {
    // 跳转没带参数时，从 user-info 接口取当前登录用户的手机号
    if (this.phoneNumber.length > 0) {
      this.phone = this.phoneNumber
      return
    }
    try {
      const result = await MineApi.getProfile()
      if (result.code === 200 && result.data && result.data.phoneNumber.length > 0) {
        this.phone = result.data.phoneNumber
      }
    } catch (e) {
      console.error('[ChangePassword] 获取手机号失败：' + JSON.stringify(e))
    }
  }

  maskPhone(p: string): string {
    if (p.length === 11) {
      return p.substring(0, 3) + '****' + p.substring(7)
    }
    return p
  }

  async getCode(): Promise<void> {
    if (this.phone.length === 0) {
      promptAction.showToast({ message: '获取手机号失败，请重新进入' })
      return
    }
    try {
      const result = await MineApi.sendCode(this.phone)
      if (result.code === 200) {
        // 演示项目后端固定返回 123456，直接带出来省得用户去查短信
        if (result.data && result.data.length > 0) {
          this.code = result.data
        }
        promptAction.showToast({ message: '验证码已发送' })
      } else {
        promptAction.showToast({ message: result.msg })
      }
    } catch (e) {
      promptAction.showToast({ message: '发送失败，请检查网络' })
    }
  }

  async submit(): Promise<void> {
    if (this.code.length === 0) {
      promptAction.showToast({ message: '请输入验证码' })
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
    try {
      const result = await MineApi.changePassword(this.code, this.password)
      if (result.code === 200) {
        promptAction.showToast({ message: '修改成功，请重新登录' })
        // 后端已作废旧 token，本地也清掉，直接替换成登录页重新登录
        PreferencesUtil.delete('token')
        PreferencesUtil.delete('userInfo')
        HMRouterMgr.replace({ navigationId: 'mainNavId', pageUrl: 'LoginPage' })
      } else {
        promptAction.showToast({ message: result.msg })
      }
    } catch (e) {
      promptAction.showToast({ message: '修改失败，请检查网络' })
    }
  }

  build() {
    Column() {
      TopBar({title:'修改密码'})
      Divider()
        .strokeWidth(1)
        .color('#EEEEEE')
      Text(this.maskPhone(this.phone))
        .fontSize(17)
        .fontColor('#333333')
        .width('100%')
        .padding({ left: 24, top: 28, bottom: 24 })

      Row() {
        TextInput({ placeholder: '请输入验证码', text: this.code })
          .placeholderColor('#B0B0B0')
          .placeholderFont({ size: 14 })
          .fontSize(14)
          .fontColor('#333333')
          .backgroundColor('#F7F7F9')
          .borderRadius(10)
          .height(48)
          .layoutWeight(1)
          .onChange((v: string) => {
            this.code = v
          })
        Text('获取验证码')
          .fontSize(14)
          .fontColor('#6A0ADB')
          .margin({ left: 12 })
          .onClick(() => {
            this.getCode()
          })
      }
      .width('100%')
      .padding({ left: 24, right: 24, top: 10, bottom: 10 })

      Row() {
        TextInput({ placeholder: '输入8-16位密码', text: this.password })
          .placeholderColor('#B0B0B0')
          .placeholderFont({ size: 14 })
          .fontSize(14)
          .fontColor('#333333')
          .backgroundColor('#F7F7F9')
          .borderRadius(10)
          .height(48)
          .type(InputType.Password)
          .showPasswordIcon(true)
          .layoutWeight(1)
          .onChange((v: string) => {
            this.password = v
          })
      }
      .width('100%')
      .padding({ left: 24, right: 24, top: 10, bottom: 10 })
      Row() {
        TextInput({ placeholder: '再次输入密码', text: this.password2 })
          .placeholderColor('#B0B0B0')
          .placeholderFont({ size: 14 })
          .fontSize(14)
          .fontColor('#333333')
          .backgroundColor('#F7F7F9')
          .borderRadius(10)
          .height(48)
          .type(InputType.Password)
          .showPasswordIcon(true)
          .layoutWeight(1)
          .onChange((v: string) => {
            this.password2 = v
          })
      }
      .width('100%')
      .padding({ left: 24, right: 24, top: 10, bottom: 10 })
      Blank()
      Button('确认')
        .width('calc(100% - 40px)')
        .height(48)
        .backgroundColor('#6A0ADB')
        .fontColor(Color.White)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .borderRadius(24)
        .margin({ bottom: 30 })
        .onClick(() => {
          this.submit()
        })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.White)
  }
}
