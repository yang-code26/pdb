import { HMRouter, HMRouterMgr } from '@hadss/hmrouter';
import { TopBar } from './TopBar'
interface UsData{
  title:string
  title2?:string
  icon?:string
  url?:string
}
const USDATA:UsData[] = [
  {title:'版本号',title2:'26.11.23'},
  {title:'用户协议',icon:'>',url:'UserAgreementPage'},
  {title:'隐私政策',icon:'>',url:'PrivacyPolicyPage'},
  {title:'第三方SDK收集个人信息清单',icon:'>',url:'ThirdPartySdkPage'},
  {title:'ICP备案/许可证号：鲁ICP备20261123号',icon:'>'}
]
// @Entry
@HMRouter({pageUrl:'AboutUsPage'})
@ComponentV2
export struct AboutUs {
  build() {
    Column(){
      TopBar({title:'关于我们'})
      Column(){
        Image($r('app.media.logo2'))
          .width('80%')
      }.width('100%')
      .height(250)
      .alignItems(HorizontalAlign.Center)
      .justifyContent(FlexAlign.Center)
        Column({space:10}) {
          ForEach(USDATA, (item: UsData) => {
            Row() {
              Text(item.title)
                .fontSize(12)
                .fontColor('#333333')
              if (item.title2) {
                Text(item.title2)
                  .fontSize(12)
                  .fontColor('#999999')
                  .margin({ right: 8 })
              }
              if (item.icon) {
                Text(item.icon)
                  .fontSize(20)
                  .fontColor('#BBBBBB')
              }
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
            .backgroundColor('#1eccd6d4')
            .padding({ left: 24, right: 24, top: 16, bottom: 16 })
            .onClick(() => {
              if (item.url) {
                HMRouterMgr.push({
                  navigationId: 'mainNavId',
                  pageUrl: item.url
                })
              }
            })
          })
        }.width('100%')
      Blank()
      Text('山东交通学院')
        .fontColor('#BBBBBB')
        .fontSize(12)
        .margin({bottom:5})
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.White)
  }
}
