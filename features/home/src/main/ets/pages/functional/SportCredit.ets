import { HMRouter } from '@hadss/hmrouter'

// [HMRouter] 原由 Home 内部 NavDestination 承载，现改为全局路由注册
@HMRouter({ pageUrl: 'SportCredit' })
@ComponentV2
export struct SportCredit {
  build() {
    Column({ space: 16 }) {
      Text('体育学分')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor('#12213A')

      Text('查看体育运动情况和学分完成进度')
        .fontSize(14)
        .fontColor('#5C6B75')
    }
    .width('100%')
    .height('100%')
    .padding(20)
    .backgroundColor('#F4F7F9')

  }
}
