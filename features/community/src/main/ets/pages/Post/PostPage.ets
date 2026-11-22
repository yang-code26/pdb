import { HMRouter, HMRouterMgr } from '@hadss/hmrouter';
import finding from '../Find/component/finding';

@HMRouter({pageUrl:"PostPage"})
// @Entry
@ComponentV2
export struct PostPage{
  @Param onBack: () => void = () => {
    HMRouterMgr.pop({ navigationId: 'mainNavId' })
  };
  @Local currentTabIndex: number = 0;
  tabs: string[] = ['跑步日记', '校园日常', '约跑搭子', '装备', '求助'];
  types: string[] = ['记录打卡', '装备晒单', '约跑召集', '跑姿交流'];
  tabsController: TabsController = new TabsController();

  @Builder
  NavBar(){
    Row(){
      Text('‹').fontSize(28).fontColor('#2E3136').width(32).height(32).margin({left:20}).margin({top:25,left:30})
        .onClick(() => {HMRouterMgr.replace({navigationId:'mainNavId',pageUrl:'FindPage'})})
      Text('发布').fontSize(17).fontColor('#1F2329').margin({left:110,top:2}).margin({top:30}).textAlign(TextAlign.Center).margin({top:25,left:60})
    }.width('100%').height(44).backgroundColor('#F4F6F8')
  }

  @Builder
  TabBarItem(label: string, index: number){
    Column(){
      Text(label).fontSize(14).fontColor(this.currentTabIndex === index ? '#1C2A3A' : '#A6AAB1').fontWeight(this.currentTabIndex === index ? FontWeight.Medium : FontWeight.Normal).textAlign(TextAlign.Center)
      if(this.currentTabIndex === index){
        Row().width(26).height(2).margin({top: 4}).backgroundColor('#B23A2E').borderRadius(1)
      }else{
        Row().width(26).height(6)
      }
    }.width('100%').height(38).justifyContent(FlexAlign.Center)
  }

  @Builder
  TypeChips(){
    Scroll(){
      Row({space: 10}){
        ForEach(this.types,(type: string, index: number) => {
          Row(){
            Text(type).fontSize(12).fontColor(index === 0 ? '#FFFFFF' : '#666B73').fontWeight(index === 0 ? FontWeight.Medium : FontWeight.Normal).margin({top:10,left:10,right:10})
          }.height(32).padding({left: 15,right: 15}).borderRadius(16).backgroundColor(index === 0 ? '#183A5C' : '#FFFFFF').border({width: 1,color: index === 0 ? '#183A5C' : '#E4E6E9'})
        }, (type: string) => type)
      }
    }.scrollable(ScrollDirection.Horizontal).scrollBar(BarState.Off).width('100%').padding({ left: 18, right: 18 })
  }

  @Builder
  TitleInput(){
    TextInput({placeholder: '输入标题'}).width('100%').height(50).padding({left: 16, right: 16}).fontSize(13).placeholderColor('#A8ACB2').backgroundColor(Color.White)
      .border({width: 1, color: '#E4E6E9',radius: 12})
  }

  @Builder
  ContentInput(){
    Stack({alignContent: Alignment.BottomEnd}){
      TextArea({placeholder: '输入你的想法...'}).width('100%').height(168).padding({left: 16, right: 16, top: 14, bottom: 24}).fontSize(13).placeholderColor('#A8ACB2').backgroundColor(Color.White)
        .border({width: 1, color: '#E4E6E9',radius: 12})
      Text('0 / 500').fontSize(11).fontColor('#B5B8BD').margin({ right: 14, bottom: 10 })
    }.width('100%').height(168)
  }

  @Builder
  ImagePicker(){
    Column(){
      Text('+').fontSize(24).fontColor('#8B9098').fontWeight(FontWeight.Lighter)
      Text('图片').fontSize(11).fontColor('#8B9098').margin({top: 5})
    }.width(104).height(104).justifyContent(FlexAlign.Center).backgroundColor('#F8F9FA').border({width: 1,style:BorderStyle.Dashed,color: '#C8CDD3', radius: 12})
  }

  @Builder
  ChannelSelector(){
    Column(){
      Row(){
        Text('选择频道').fontSize(13).fontColor('#33383F').fontWeight(FontWeight.Medium).margin({left:10,right:120})
        Text('选择合适话题获得更多推荐 >').fontSize(11).fontColor('#A6AAB1')
      }.width('100%').height(34)

      Row().width('100%').height(1).backgroundColor('#E9EBED').margin({top:3,bottom: 16})
    }
    .width('100%')
  }

  @Builder
  BottomActions(){
    Row({ space: 16 }){
      Row(){
        Text('存草稿').fontSize(14).fontColor('#4D535B').fontWeight(FontWeight.Medium)
      }.width('38%').height(46).justifyContent(FlexAlign.Center).backgroundColor(Color.White).border({width:1,color:'#E4E6E9',radius: 23 })

      Row(){
        Text('➤').fontSize(14).fontColor(Color.White).margin({right: 7})
        Text('发布创作').fontSize(14).fontColor(Color.White).fontWeight(FontWeight.Medium)
      }.width('60%').height(46).justifyContent(FlexAlign.Center).backgroundColor('#C34E2C').borderRadius(23).shadow({ radius: 12, color: '#3AC34E2C', offsetX: 0, offsetY: 5 })
    }.width('100%').padding({left: 18,right: 18})
  }

  @Builder
  PublishForm(){
    Scroll(){
      Column(){
        Text('请选择日记类型').fontSize(13).fontColor('#6B7078').width('100%').margin({bottom: 16}).padding({left: 18}).margin({bottom:-40})
        this.TypeChips()
        Column(){
          this.TitleInput()
          this.ContentInput()
          this.ImagePicker()
        }.width('100%').padding({left: 18,right: 18})
        Column(){
          this.ChannelSelector()
        }.width('100%').padding({left: 18,right: 18}).margin({top:18})
        this.BottomActions()
        Row().width('100%').height(28)
      }.width('100%')
    }.scrollBar(BarState.Off).width('100%').height('100%').backgroundColor('#F4F6F8')
  }
  build(){
    Column(){
      this.NavBar()
      Tabs({barPosition:BarPosition.Start,controller: this.tabsController }) {
        ForEach(this.tabs, (tab: string, index: number) => {
          TabContent(){
            this.PublishForm()
          }.tabBar(this.TabBarItem(tab, index)).backgroundColor('#F4F6F8')
        }, (tab: string) => tab)
      }.barMode(BarMode.Fixed).barWidth('100%').barHeight(38).layoutWeight(1).margin({top:30})
      .onChange((index: number) => {
        this.currentTabIndex = index;
      }).backgroundColor('#F4F6F8')
    }.width('100%').height('100%').backgroundColor('#F4F6F8')
  }
}