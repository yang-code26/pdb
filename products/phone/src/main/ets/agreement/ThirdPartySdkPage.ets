import { HMRouter, HMRouterMgr } from '@hadss/hmrouter'

interface SdkItem {
  name: string
  provider: string
  purpose: string
  info: string
  scene: string
}

const SDKS: SdkItem[] = [
  {
    name: '华为位置服务',
    provider: '华为技术有限公司',
    purpose: '记录跑步轨迹、计算距离与配速',
    info: '精确位置信息（含后台）',
    scene: '您主动开始跑步记录时'
  },
  {
    name: '华为地图服务',
    provider: '华为技术有限公司',
    purpose: '展示运动轨迹与运动详情地图',
    info: '位置信息、设备型号、网络类型',
    scene: '查看运动记录详情时'
  },
  {
    name: '崩溃统计服务',
    provider: '华为技术有限公司',
    purpose: '收集崩溃日志、排查故障、保障稳定运行',
    info: '设备型号、系统版本、应用版本、崩溃日志',
    scene: '应用运行期间'
  }
]

@HMRouter({ pageUrl: 'ThirdPartySdkPage' })
// @Entry
@ComponentV2
export struct ThirdPartySdkPage {
  build() {
    Column() {
      Scroll() {
        Column() {
          SymbolGlyph($r('sys.symbol.chevron_left'))
            .position({ top: 22, left: 5 })
            .fontSize(30)
            .fontWeight(FontWeight.Bold)
            .fontColor(['#333333'])
            .onClick(() => {
              HMRouterMgr.pop()
            })

          Text('第三方SDK收集个人信息清单')
            .fontWeight(FontWeight.Bold)
            .fontSize(20)
            .margin({ top: 25, bottom: 15 })
            .alignSelf(ItemAlign.Center)

          Text('20261123版本')
            .width('100%')
            .textAlign(TextAlign.End)
            .fontSize(13)
            .fontColor('#666666')
            .margin({ bottom: 10 })

          Text('为保障账号与运动功能正常运行，本应用接入了下列第三方SDK。下表说明各SDK收集的个人信息类型、使用目的与使用场景，供您查阅。')
            .fontSize(14)
            .lineHeight(22)
            .width('100%')
            .fontColor('#333333')
            .margin({ bottom: 10 })

          ForEach(SDKS, (sdk: SdkItem) => {
            Column({ space: 6 }) {
              Text(sdk.name)
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .width('100%')
                .fontColor('#333333')

              Row() {
                Text('第三方主体')
                  .fontSize(13)
                  .fontColor('#888888')
                  .width(80)
                Text(sdk.provider)
                  .fontSize(13)
                  .fontColor('#333333')
                  .layoutWeight(1)
              }
              .width('100%')

              Row() {
                Text('收集信息')
                  .fontSize(13)
                  .fontColor('#888888')
                  .width(80)
                Text(sdk.info)
                  .fontSize(13)
                  .fontColor('#333333')
                  .layoutWeight(1)
              }
              .width('100%')

              Row() {
                Text('使用目的')
                  .fontSize(13)
                  .fontColor('#888888')
                  .width(80)
                Text(sdk.purpose)
                  .fontSize(13)
                  .fontColor('#333333')
                  .layoutWeight(1)
              }
              .width('100%')

              Row() {
                Text('使用场景')
                  .fontSize(13)
                  .fontColor('#888888')
                  .width(80)
                Text(sdk.scene)
                  .fontSize(13)
                  .fontColor('#333333')
                  .layoutWeight(1)
              }
              .width('100%')
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
            .padding(14)
            .backgroundColor('#F7F7F9')
            .borderRadius(10)
            .margin({ bottom: 12 })
          })

          Text('我们仅在上述场景接入第三方SDK，不会超范围收集您的个人信息。您可在系统设置中关闭对应权限，关闭后相关功能将不可用，但不影响本应用其他功能的使用。')
            .fontSize(13)
            .lineHeight(21)
            .width('100%')
            .fontColor('#666666')
            .margin({ top: 6, bottom: 20 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding(20)
      }
      .width('100%')
      .scrollable(ScrollDirection.Vertical)
      .scrollBarColor(Color.Gray)
      .scrollBarWidth(5)
    }
    .width('100%')
    .height('100%')
  }
}
