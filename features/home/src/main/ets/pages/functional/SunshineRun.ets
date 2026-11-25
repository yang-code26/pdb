import { HMRouter } from '@hadss/hmrouter'

// [HMRouter] 原由 Home 内部 NavDestination 承载，现改为全局路由注册
@HMRouter({ pageUrl: 'SunshineRun' })
@ComponentV2
export struct SunshineRun {
  // 沉浸式全屏下统一从 EntryAbility 读取顶部安全区，避免标题被状态栏/挖孔遮挡
  @Local topSafeHeight: number = AppStorage.get<number>('topSafeHeight') ?? 0

  build() {
    Column({ space: 16 }) {
      Text('阳光跑')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor('#12213A')

      Text('记录每日跑步，完成校园运动目标')
        .fontSize(14)
        .fontColor('#5C6B75')
    }
    .width('100%')
    .height('100%')
    .padding({
      left: 20,
      right: 20,
      bottom: 20,
      top: 20 + this.topSafeHeight
    })
    .backgroundColor('#F4F7F9')

  }
}
