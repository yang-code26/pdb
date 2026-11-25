import { HMRouter } from '@hadss/hmrouter'
import { ComingSoonView } from './ComingSoonView'

// [HMRouter] 体育学分暂未开发：统一提示页，顶部安全区由 ComingSoonView 处理
@HMRouter({ pageUrl: 'SportCredit' })
@ComponentV2
export struct SportCredit {
  build() {
    ComingSoonView({
      title: '体育学分',
      description: '体育运动情况与学分完成进度功能正在建设中，敬请期待。',
      icon: $r('app.media.ic_cert_24')
    })
  }
}
