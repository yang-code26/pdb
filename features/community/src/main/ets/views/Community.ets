import { HMRouterMgr } from '@hadss/hmrouter'
import { FindPage } from '../pages/Find/FindPage'

@ComponentV2
export struct Community {
  build() {
    Column({ space: 16 }) {
      // Text('我是Community')
      // Button('打开发现页 FindPage')
      //   .onClick(() => {
      //     HMRouterMgr.push({
      //       navigationId: 'mainNavId',
      //       pageUrl: 'FindPage'
      //     })
      //   })
      //
      // Button('打开发布页 PostPage')
      //   .onClick(() => {
      //     HMRouterMgr.push({
      //       navigationId: 'mainNavId',
      //       pageUrl: 'PostPage'
      //     })
      //   })
      FindPage()
    }
    .width('100%')
    .justifyContent(FlexAlign.Center)
  }
}
