import { HMRouter, HMRouterMgr } from '@hadss/hmrouter';
import { PreferencesUtil } from '@pura/harmony-utils';

interface SetData{
  title1:string
  state?:boolean
  title2?:string
  icon?:string
  url?: string
}

// @Entry
@HMRouter({pageUrl:'SetPage'})
@ComponentV2
export struct SetPage {
  @Local agreed:boolean = false
  @Local SET: SetData[]= [
  {title1:'个人资料',icon:'>',url:'MineEditPage'},
  {title1:'账号管理',icon:'>'},
  {title1:'修改密码',icon:'>',url:'ChangePasswordPage'},
  {title1:'APP推送通知',state:true},
  {title1:'获取我的位置',state:true},
  {title1:'开启相机权限',title2:'用于扫码签到，个人头像上传',state:false},
  {title1:'开启设备信息',title2:'使用设备标识保障账号安全',state:false},
  {title1:'开启个性化推荐',title2:'关闭后您看到的个性化内容相关度会降低',state:true},
  {title1:'福利推荐开关',state:true},
  {title1:'清理缓存',icon:'>'},
  {title1:'广告反馈',icon:'>',url:'AdResponsePage'},
  {title1:'关于我们',icon:'>',url:'AboutUsPage'}
]
  build() {
    Column(){
      Row(){
        SymbolGlyph($r('sys.symbol.chevron_left'))
          // .position({top:22,left:8})
          .fontSize(30)
          .fontWeight(FontWeight.Bold)
          .fontColor(['#333333'])
          .onClick(() => {
            HMRouterMgr.pop()
          })
        Text('个人设置')
          .fontWeight(FontWeight.Bold)
          .fontSize(20)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
      }.padding({left:20,right:40,top:20,bottom:10})
      .backgroundColor(Color.White)
      .margin({top:15})
        Scroll(){
          Column({space:20}){
            Column({space:10}){
              ForEach(this.SET,(item:SetData) => {
                Row(){
                  Column() {
                    Text(item.title1).fontSize(16).fontColor('#333333')
                    if (item.title2) {
                      Text(item.title2).fontSize(12).fontColor('#999999').margin({ top: 4 })
                    }
                  }
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1)
                  if (item.state !== undefined) {
                    Toggle({ type: ToggleType.Switch, isOn: item.state })
                      .selectedColor('#00B4D8')
                      .onChange((isOn: boolean) => {
                        item.state = isOn
                      })
                  } else {
                    Text(item.icon).fontSize(18).fontColor('#BBBBBB')
                    
                  }
                }
                .width('100%')
                .justifyContent(FlexAlign.SpaceBetween)
                .padding({ left: 20, right: 20, top: 16, bottom: 16 })
                .onClick(() => {
                  if (item.url) {
                    HMRouterMgr.push({
                      navigationId: 'mainNavId',
                      pageUrl: item.url
                    })
                  }
                })
              })
            }
            .borderRadius(20)
            .backgroundColor(Color.White)
            Button('退出登录')
              .fontColor(Color.Black)
              .height(45)
              .width('100%')
              .backgroundColor(Color.White)
              .onClick(() => {
                PreferencesUtil.delete("token")
                PreferencesUtil.delete("userInfo")
                HMRouterMgr.replace({
                  navigationId: 'mainNavId',
                  pageUrl: 'LoginPage'
                })
              })
          }
          .padding(20)
        }.layoutWeight(1)
        .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#9ee7e5e5')
  }
}