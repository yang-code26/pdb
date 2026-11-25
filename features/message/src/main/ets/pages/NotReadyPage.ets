/**
 * 闪信分类占位页：功能暂未开发时使用（榜单动态、成绩通知）。
 * 只属于消息模块，不改动任何其他模块的页面与路由。
 */
@ComponentV2
export struct NotReadyPage {
  @Param title: string = ''
  @Param desc: string = ''
  @Event onBack: () => void = () => {}

  build() {
    Column() {
      Stack({ alignContent: Alignment.Start }) {
        Text(this.title)
          .fontSize(14.5)
          .fontWeight(FontWeight.Medium)
          .fontColor('#12213A')
          .width('100%')
          .textAlign(TextAlign.Center)

        Text('‹')
          .fontSize(24)
          .fontColor('#12213A')
          .width(44)
          .height(44)
          .textAlign(TextAlign.Center)
          .onClick(() => {
            this.onBack();
          })
      }
      .width('100%')
      .height(44)

      Column() {
        Text('暂未开发')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#12213A')

        Text(this.desc)
          .fontSize(12)
          .fontColor('#9AA6AF')
          .textAlign(TextAlign.Center)
          .lineHeight(18)
          .margin({ top: 8 })
          .padding({ left: 20, right: 20 })

        Text('返回闪信')
          .fontSize(13)
          .fontColor('#FFFFFF')
          .width(140)
          .height(36)
          .borderRadius(18)
          .backgroundColor('#5B6672')
          .textAlign(TextAlign.Center)
          .margin({ top: 20 })
          .onClick(() => {
            this.onBack();
          })
      }
      .width('94%')
      .height(200)
      .justifyContent(FlexAlign.Center)
      .borderRadius(16)
      .backgroundColor('#FFFFFF')
      .shadow({ radius: 14, color: 'rgba(22,50,79,0.05)', offsetX: 0, offsetY: 4 })
      .margin({ top: 40 })

      Blank()
    }
    .width('100%')
    .height('100%')
    .padding({ left: 16, right: 16 })
  }
}
