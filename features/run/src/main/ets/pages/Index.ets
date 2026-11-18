import { HMRouter } from '@hadss/hmrouter';
@Entry
@HMRouter({pageUrl:'runPage'})
@ComponentV2
export struct Index {
  build() {
    Text('这是基础页面')
  }
}