import { HMRouter } from '@hadss/hmrouter'
import { ComingSoonView } from './ComingSoonView'

// [HMRouter] 校园跑暂未开发：统一提示页，顶部安全区由 ComingSoonView 处理
@HMRouter({ pageUrl: 'CampusRun' })
@ComponentV2
export struct CampusRun {
  build() {
    ComingSoonView({
      title: '校园跑',
      description: '校园跑步路线与运动记录功能正在建设中，敬请期待。',
      icon: $r('app.media.ic_route_24')
    })
  }
}
