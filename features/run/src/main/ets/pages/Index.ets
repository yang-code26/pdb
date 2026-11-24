import { HMRouter } from '@hadss/hmrouter';
@Entry
// @HMRouter({pageUrl:'runPage'})
@ComponentV2
export struct Index {
  build() {
    // @Entry 的根节点必须是容器组件，Text 包进 Column
    Column() {
      Text('这是基础页面')
    }
    .width('100%')
    .height('100%')
  }
}