import { HMRouter, HMRouterMgr } from '@hadss/hmrouter';
import { promptAction } from '@kit.ArkUI'
import { TopBar } from './TopBar'
// @Entry
@HMRouter({pageUrl:'AdResponsePage'})
@ComponentV2
export struct AdResponse {
  @Local content: string = ''
  build() {
    Column(){
      TopBar({title: '广告反馈'})
      Divider()
        .strokeWidth(1)
        .color('#3ce3dddd')
      Stack({ alignContent: Alignment.BottomEnd }) {
        TextArea({ placeholder: '请输入广告反馈的问题描述，帮助我们快速定位您的问题' })
          .placeholderColor('#B0B0B0')
          .placeholderFont({ size: 14 })
          .fontSize(14)
          .fontColor('#333333')
          .backgroundColor('#F7F7F9')
          .borderRadius(10)
          .border({ width: 1, color: '#E0E0E0' })
          .width('100%')
          .height(240)
          .padding(14)
          .maxLength(200)
          .onChange((value: string) => {
            this.content = value
          })
        Text(`${this.content.length}/200`)
          .fontSize(11)
          .fontColor('#AAAAAA')
          .padding({ right: 14, bottom: 12 })
          .hitTestBehavior(HitTestMode.None)
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 20 })
      Blank()
      Button('提交')
        .width('calc(100% - 40px)')
        .height(48)
        .backgroundColor('#6A0ADB')
        .fontColor(Color.White)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .borderRadius(24)
        .margin({ bottom: 30 })
        .onClick(() => {
          if (this.content.trim() === '') {
            promptAction.showToast({ message: '请输入反馈内容' })
            return
          }
          promptAction.showToast({ message: '提交成功' })
          HMRouterMgr.pop()
        })
    }
    .width('100%').height('100%')
    .backgroundColor(Color.White)
  }
}
