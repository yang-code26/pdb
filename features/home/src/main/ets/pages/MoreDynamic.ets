import { HMRouter } from '@hadss/hmrouter'

// [HMRouter] 原由 Home 内部 NavDestination 承载，现改为全局路由注册
@HMRouter({ pageUrl: 'MoreDynamic' })
@ComponentV2
export struct  MoreDynamic {
  // 沉浸式全屏顶部安全区，统一从 EntryAbility 读取
  @Local topSafeHeight: number = AppStorage.get<number>('topSafeHeight') ?? 0

  build() {
    Column(){
      Text("更多动态")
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