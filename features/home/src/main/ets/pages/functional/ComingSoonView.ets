import { HMRouterMgr } from '@hadss/hmrouter'
import { HomeStyle } from '../../views/shouye_xfy_style'

/**
 * 暂未开发提示页的统一视图。
 * 沉浸式全屏下顶部安全区由 EntryAbility 写入 AppStorage，这里统一叠加，避免被状态栏/挖孔遮挡。
 */
@ComponentV2
export struct ComingSoonView {
  @Param title: string = ''
  @Param description: string = ''
  @Param icon: Resource = $r('app.media.ic_route_24')

  @Local topSafeHeight: number = AppStorage.get<number>('topSafeHeight') ?? 0

  build() {
    Column() {
      // 顶部返回 + 标题
      Row({ space: 12 }) {
        Text('<')
          .fontSize(26)
          .fontColor(HomeStyle.primary)
          .width(32)
          .height(32)
          .textAlign(TextAlign.Center)
          .onClick(() => {
            HMRouterMgr.pop()
          })

        Text(this.title)
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor(HomeStyle.title)
      }
      .width('100%')
      .height(48)

      // 主体卡片
      Column() {
        Column() {
          Image(this.icon)
            .width(44)
            .height(44)
            .objectFit(ImageFit.Contain)
        }
        .width(88)
        .height(88)
        .borderRadius(44)
        .backgroundColor(HomeStyle.lightGold)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)

        Text('暂未开发')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor(HomeStyle.primary)
          .margin({ top: 22 })

        Text(this.description)
          .fontSize(14)
          .fontColor(HomeStyle.secondary)
          .textAlign(TextAlign.Center)
          .lineHeight(22)
          .margin({ top: 10 })

        Text('功能正在建设中，敬请期待')
          .fontSize(12)
          .fontColor(HomeStyle.gold)
          .margin({ top: 18 })

        Button('返回首页')
          .onClick(() => {
            HMRouterMgr.pop()
          })
          .width(140)
          .height(40)
          .margin({ top: 28 })
          .fontSize(14)
          .fontColor(HomeStyle.white)
          .backgroundColor(HomeStyle.primary)
          .borderRadius(20)
      }
      .width('100%')
      .padding({ left: 24, right: 24, top: 36, bottom: 40 })
      .margin({ top: 20 })
      .backgroundColor(HomeStyle.white)
      .borderRadius(HomeStyle.cardRadius)
      .border({ width: 1, color: HomeStyle.border })
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .height('100%')
    .padding({
      left: 16,
      right: 16,
      bottom: 16,
      top: 16 + this.topSafeHeight
    })
    .backgroundColor(HomeStyle.pageBg)
  }
}
