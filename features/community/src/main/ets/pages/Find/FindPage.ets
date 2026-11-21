import { HMRouter , HMRouterMgr } from '@hadss/hmrouter';
import { TabTitleBar } from '@kit.ArkUI';
import finding from './component/finding';
import PostFloatButton from './component/PostFloatButton';
import text from '@ohos.graphics.text';

@HMRouter({pageUrl:"FindPage"})
// @Entry
@ComponentV2
export struct FindPage {
  @Local currentIndex:number = 0
  tabname:string[] = ['发现','关注','校园墙','找校友']
  @Builder TabItems(title:string,index:number){
    Text(title)
      .fontSize(20)
      .margin({top:30})
      .padding({top:5,bottom:5,left:10,right:5})
      .width('100%')
      .decoration({ type: this.currentIndex === index ? TextDecorationType.Underline : TextDecorationType.None, color: '#0A59F7' })
      .onClick(() => {
        this.currentIndex = index
      })
  }
  build() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      Column(){
        Row(){
          Tabs({index:this.currentIndex}){
            ForEach(this.tabname,(title:string,index:number) => {
              TabContent(){
                if(index === 0){
                  finding()
                }else{
                  Column(){
                    Text(title).fontSize(20)
                  }.width('100%').height('100%')
                }
              }.tabBar(this.TabItems(title,index))
            },(title:string,index:number) => index.toString())
          }.barMode(BarMode.Fixed).width('100%').height('100%').onChange((index:number) => {this.currentIndex = index})
        }
        // Row(){
            // Tabs(){
          //     TabContent(){
          //     finding()
          //   }.tabBar(SubTabBarStyle.of('发现')
          //     .labelStyle({
          //       selectedColor:'#12213A',
          //       unselectedColor:'#9AA6AF',
          //       font:{size:20}
          //     })
          //     .indicator({
          //       color:'#B4472E',
          //       height:2
          //     }))
          //   TabContent(){
          //     Text('2')
          //   }.tabBar(SubTabBarStyle.of('关注')
          //     .labelStyle({
          //       selectedColor:'#12213A',
          //       unselectedColor:'#9AA6AF',
          //       font:{size:20}
          //     })
          //     .indicator({
          //       color:'#B4472E',
          //       height:2
          //     }))
          //   TabContent(){
          //     Text('3')
          //   }.tabBar(SubTabBarStyle.of('校园墙')
          //     .labelStyle({
          //       selectedColor:'#12213A',
          //       unselectedColor:'#9AA6AF',
          //       font:{size:20}
          //     })
          //     .indicator({
          //       color:'#B4472E',
          //       height:2
          //     }))
          //   TabContent(){
          //     Text('4')
          //   }.tabBar(SubTabBarStyle.of('找校友')
          //     .labelStyle({
          //       selectedColor:'#12213A',
          //       unselectedColor:'#9AA6AF',
          //       font:{size:20}
          //     })
          //     .indicator({
          //       color:'#B4472E',
          //       height:2
          //     }))
          // }
          // .barMode(BarMode.Scrollable)
        // }
      }

      // 悬浮发帖按钮（右下角）
      PostFloatButton()
        .margin({ right: 24, bottom: 30 })
    }
    .width('100%')
    .height('100%')
  }
}