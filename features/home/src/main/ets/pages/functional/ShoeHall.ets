import { HMRouter } from '@hadss/hmrouter'
import { ComingSoonView } from './ComingSoonView'

// [HMRouter] 跑鞋堂暂未开发：统一提示页，顶部安全区由 ComingSoonView 处理
@HMRouter({ pageUrl: 'ShoeHall' })
@ComponentV2
export struct ShoeHall {
  build() {
    ComingSoonView({
      title: '跑鞋堂',
      description: '跑鞋装备、测评与运动推荐功能正在建设中，敬请期待。',
      icon: $r('app.media.ic_shoe_24')
    })
  }
}
