import { HMRouter } from '@hadss/hmrouter'

// [HMRouter] 原由 Home 内部 NavDestination 承载，现改为全局路由注册
@HMRouter({ pageUrl: 'Ranking' })
@ComponentV2
export struct Ranking {
  build() {
    Column({ space: 16 }) {
      Text('排行榜')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor('#12213A')

      Text('查看校园运动排名和好友成绩')
        .fontSize(14)
        .fontColor('#5C6B75')
    }
    .width('100%')
    .height('100%')
    .padding(20)
    .backgroundColor('#F4F7F9')

  }
}
