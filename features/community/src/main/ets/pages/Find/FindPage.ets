import { HMRouter , HMRouterMgr } from '@hadss/hmrouter';
import { TabTitleBar } from '@kit.ArkUI';
import finding from './component/finding';
import PostFloatButton from './component/PostFloatButton';

@HMRouter({pageUrl:"FindPage"})
// @Entry
@ComponentV2
export struct FindPage {
  build() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      Column(){
        Row(){
          Tabs(){
          TabContent(){
            finding()
          }.tabBar(SubTabBarStyle.of('发现')
            .labelStyle({
              selectedColor:'#12213A',
              unselectedColor:'#9AA6AF',
              font:{size:20}
            })
            .indicator({
              color:'#B4472E',
              height:2
            }))
          TabContent(){
            Text('2')
          }.tabBar(SubTabBarStyle.of('关注')
            .labelStyle({
              selectedColor:'#12213A',
              unselectedColor:'#9AA6AF',
              font:{size:20}
            })
            .indicator({
              color:'#B4472E',
              height:2
            }))
          TabContent(){
            Text('3')
          }.tabBar(SubTabBarStyle.of('校园墙')
            .labelStyle({
              selectedColor:'#12213A',
              unselectedColor:'#9AA6AF',
              font:{size:20}
            })
            .indicator({
              color:'#B4472E',
              height:2
            }))
          TabContent(){
            Text('4')
          }.tabBar(SubTabBarStyle.of('找校友')
            .labelStyle({
              selectedColor:'#12213A',
              unselectedColor:'#9AA6AF',
              font:{size:20}
            })
            .indicator({
              color:'#B4472E',
              height:2
            }))
        }
        .barMode(BarMode.Scrollable)
      }
      }

      // 悬浮发帖按钮（右下角）
      PostFloatButton()
        .margin({ right: 24, bottom: 30 })
    }
    .width('100%')
    .height('100%')
  }
}