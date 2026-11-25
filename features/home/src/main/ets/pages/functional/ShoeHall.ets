import { HMRouter } from '@hadss/hmrouter'

// [HMRouter] 原由 Home 内部 NavDestination 承载，现改为全局路由注册
@HMRouter({ pageUrl: 'ShoeHall' })
@ComponentV2
export struct ShoeHall {
  build() {
    Column({ space: 16 }) {
      Text('跑鞋堂')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor('#12213A')

      Text('了解跑鞋装备、测评和运动推荐')
        .fontSize(14)
        .fontColor('#5C6B75')
    }
    .width('100%')
    .height('100%')
    .padding(20)
    .backgroundColor('#F4F7F9')

  }
}
