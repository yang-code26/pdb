import { HMRouter } from '@hadss/hmrouter'

// [HMRouter] 原由 Home 内部 NavDestination 承载，现改为全局路由注册
@HMRouter({ pageUrl: 'MoreDynamic' })
@ComponentV2
export struct  MoreDynamic {
  build() {
    Column(){
      Text("更多动态")
    }
  }
}