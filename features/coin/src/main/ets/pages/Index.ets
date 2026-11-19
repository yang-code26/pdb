import { HMRouter } from '@hadss/hmrouter';
import { Coin } from '../views/Coin';

@Entry
@HMRouter({ pageUrl: 'coinPage' })
@ComponentV2
export struct Index {
  build() {
    // @Entry 的根节点必须是容器组件，Coin 作为子组件放在 Column 里
    Column() {
      Coin()
    }
    .width('100%')
    .height('100%')
  }
}
