import { HMRouter } from '@hadss/hmrouter'
import { ComingSoonView } from './ComingSoonView'

// [HMRouter] 排行榜暂未开发：统一提示页，顶部安全区由 ComingSoonView 处理
@HMRouter({ pageUrl: 'Ranking' })
@ComponentV2
export struct Ranking {
  build() {
    ComingSoonView({
      title: '排行榜',
      description: '校园运动排名与好友成绩功能正在建设中，敬请期待。',
      icon: $r('app.media.ic_rank_24')
    })
  }
}
