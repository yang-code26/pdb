import { HMRouter, HMRouterMgr } from '@hadss/hmrouter';
import { IBestButton, IBestCountTo, IBestDivider, IBestRollingText } from "@ibestservices/ibest-ui"
import { Font } from '@kit.ArkUI'
import lottie, { AnimationItem } from '@ohos/lottie';
import { CoinStore } from '../common/CoinStore';
import { CoinTask } from '../model/CoinModel';


@HMRouter({pageUrl:'coinMainPage'})
@ComponentV2
export struct Coin {
  aboutToAppear(): void {
    //注册字体
    let font: Font = this.getUIContext().getFont()
    font.registerFont({
      familyName: 'WenKai',
      familySrc: $rawfile('font/LXGWWenKaiLite-Regular.ttf')
    })
    // 从后端拉取余额/连续天数/寻宝态/任务列表，覆盖本地缓存
    this.store.loadFromServer()
  }

  // 构建渲染上下文
  private renderingSettings: RenderingContextSettings = new RenderingContextSettings(true);
  private canvasRenderingContext: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.renderingSettings);
  private animateItem: AnimationItem | null = null;
  private animateName: string = 'dingwei_animation';

  // 页面销毁时释放动画资源
  aboutToDisappear(): void {
    console.info('aboutToDisappear');
    lottie.destroy(this.animateName);
  }
  loadAnimation() {
    this.animateItem = lottie.loadAnimation({
      container: this.canvasRenderingContext,
      renderer: 'canvas', // canvas 渲染模式
      loop: true,
      autoplay: true,
      name: this.animateName,
      contentMode: 'Contain',
      path: 'common/Location.json',
    })
    // 因为动画是异步加载，所以对 animateItem 的操作需要放在动画加载完成回调里操作
    this.animateItem.addEventListener('DOMLoaded', (args: Object): void => {
      this.animateItem?.changeColor([225, 25, 100, 1]);
      this.animateItem?.play();
    });
  }
  destroy() {
    this.animateItem?.removeEventListener('DOMLoaded');
    lottie.destroy(this.animateName);
    this.animateItem = null;
  }



  @Local store: CoinStore = CoinStore.connect()
  // @Local dataParam:number = 2
  // @Local coinCount:number = 111
  // @Local coinCount_point:number= Number((this.coinCount/100).toFixed(2))

  clickevent(pageurl: string) {
    // PostPage 属主导航栈内页面，须带 navigationId，与工程内既有写法一致
    if (pageurl === 'PostPage' || pageurl === 'Home') {
      HMRouterMgr.push({ navigationId: 'mainNavId', pageUrl: pageurl })
      return
    }
    HMRouterMgr.push({
      pageUrl: pageurl,
    })
  }

  @Builder
  note(img: Resource, text1: string, text2: string, buttom1: string, pageurl: string) {
    Row() {
      Row() {
        Image(img)
          .width(30)
          .margin({right:15})
        Column() {
          Text(text1)
            .fontSize(18)
          Text(text2)
            .fontSize(15)
            .fontColor('#aaa')
        }
        .alignItems(HorizontalAlign.Start)
      }
      .justifyContent(FlexAlign.SpaceBetween)
      IBestButton({
        text:buttom1,
        color: '#fff6896d',
        fontColor: '#fff8f6f6',
        type:'success',
        btnBorderRadius:20,
        onBtnClick:()=>{
          this.clickevent(pageurl)
        }
      })
      // Button(buttom1)
      //   .onClick(() => {
      //     this.clickevent(pageurl)
      //   })
    }
    .width('100%')
    .justifyContent(FlexAlign.SpaceBetween)

  }

  build() {
   Scroll(){
     Column({space:15}) {
       // 闪金币余额页面
       Column() {
         Text('闪金币余额')
           .width('100%')
           .fontColor('#fff6f1f1')
           .fontFamily('WenKai')
           .fontSize(15)
           .padding({top:30})
         Row() {
           IBestRollingText({
             targetNum:this.store.coinCount,
             fontColor: '#ffffe51f',
             fontSize:50,
             delay:0,
             duration:700,
             numWidth:40,
             numHeight:64,
             gap:2
           })
           Text(' ≈ ')
             .fontSize(15)
             .fontColor('#fff6f1f1')
           // Text(`≈${(this.coinCount/100).toFixed(2)}`)
           IBestCountTo({
             end:(this.store.coinCount/100),
             decimals: 2,
             duration:1700,
             fontSize:15,
             color:'#fff6f1f1'
           })
           Text('元（校园消费抵扣）')
             .fontSize(15)
             .fontColor('#fff6f1f1')
         }
         .width('100%')
         .alignItems(VerticalAlign.Bottom)
       }
       .width('100%')
       .height(150)
       .padding(15)
       .linearGradient({
         direction: GradientDirection.Bottom,
         colors: [
           ['#8B5CF6',0], ['#A575EB',0.5], ['#D6BDF7',1]
         ]
       })
       .backgroundBlurStyle(BlurStyle.Thin)

       // 打卡界面
       Row() {
         // Image($r('app.media.badge_streak7'))
         //   .width(60)
         // 关联画布
         Canvas(this.canvasRenderingContext)
           .width(50)
           .height(50)
           .backgroundColor(Color.Transparent)
           .onReady(() => {
             // 加载动画
             if (this.animateItem != null) {
               // 可在此生命回调周期中加载动画，可以保证动画尺寸正确
               this.animateItem?.resize();
             } else {
               // 抗锯齿的设置
               this.canvasRenderingContext.imageSmoothingEnabled = true;
               this.canvasRenderingContext.imageSmoothingQuality = 'medium';
               this.loadAnimation();
             }
           })
         Column() {
           Text('7日打卡活动')
             .fontSize(18)
             .margin({bottom:5})
           // Text('已经连续打卡3天，再跑4天得限定徽章')
             Text(`已经连续打卡${this.store.dataParam}天,再跑${7-this.store.dataParam}天得限定徽章`)
             .fontSize(13)
             .fontColor('#ff565555')
         }
         .alignItems(HorizontalAlign.Start)
         .layoutWeight(1)
         IBestButton({
           text:'看进度',
           plain:true,
           type:'success',
           color:"#7C3AED",
           btnBorderRadius:20,
           onBtnClick:()=>{
             HMRouterMgr.push({
               navigationId:'mainNavId',
               pageUrl:'DakaPage',
               // param: {
               //   dataParam:this.store.dataParam,
               //   coinCount:this.store.coinCount
               // }
             }
             // ,
             //   {
             //     onResult:((info)=>{
             //       const result:dakaResult = info.result as dakaResult|undefined
             //       if (result) {
             //         this.store.dataParam = result.dataParam
             //         this.store.coinCount = result.coinCount
             //       }
             //     })
             //
             //   }

             )
           }
         })

       }
       // .width('100%')
       .width('calc(100% - 30vp)')
       .padding(10)
       .height(90)
       // .backgroundColor(Color.Gray)
       .margin({left:15,right:15})
       .linearGradient({
         direction: GradientDirection.Bottom,
         colors: [
           ['#ffbfff98',0],
           ['#ffeaeceb',1]
         ]
       })
       .backgroundBlurStyle(BlurStyle.Thin)
       .border({width:1,color:'#ffd0fab6'})
       .borderRadius(26)


       // 每日寻宝
       Row() {
         Column({space:5}) {
           Text('每日寻宝 50金币一次')
             .fontSize(22)
             .fontWeight(FontWeight.Bold)
             .fontColor(Color.White)
           Text('奖池：跑鞋券/校园周边/金币翻倍')
         }
         // .width('100%')
         .alignItems(HorizontalAlign.Start)

         IBestButton({
           text:'去寻宝',
           color: '#fffaf5f5',
           fontColor: '#fff3a24f',
           type:'success',
           btnBorderRadius:20,
           onBtnClick:()=>{
             HMRouterMgr.push({pageUrl:'XunbaoPage'})
           }
         })
       }
       .justifyContent(FlexAlign.SpaceBetween)
       .borderRadius(26)
       .margin({
         right:15,
         left:15
       })
       .padding(10)
       .height(80)
       // .width('100%')
       .width('calc(100% - 30vp)')
       .linearGradient({
         direction: GradientDirection.Right,
         colors: [
           ['#fff65509',0], ['#fff87c42',0.5], ['#ffefb348',1]
         ]
       })
       .backgroundBlurStyle(BlurStyle.Thin)

       // 活动页面（任务文案与金币数来自后端 agl_task，页面不写死）
       Column() {
         // 任务入口按任务码分流：浏览商品→首页、发日记→发帖页、跑步→跑步页
         ForEach(this.store.tasks, (task: CoinTask) => {
           this.note(
             task.code === 'daily_run' ? $r('app.media.ic_stopwatch_24') :
             (task.code === 'publish_post' ? $r('app.media.ic_comment_24') : $r('app.media.ic_photo_24')),
             task.title,
             task.done ? '今日已完成' : `+${task.reward}金币/每日1次`,
             task.actionText,
             task.code === 'browse_goods' ? 'Home' :
             (task.code === 'publish_post' ? 'PostPage' : 'runPage')
           )
           if (task.id !== this.store.tasks[this.store.tasks.length - 1].id) {
             IBestDivider({ hairline:false, lineWidth:2 })
           }
         }, (task: CoinTask) => task.id.toString())
       }

       .width('calc(100% - 30vp)')
       .height(210)
       .backgroundColor(Color.White)
       .padding(10)
       .justifyContent(FlexAlign.SpaceEvenly)
       .borderRadius(26)
     }
     .width('100%')
     .height('100%')
   }
   .backgroundColor('#fff8f1f1')
    .width('100%')
    .height('100%')
  }
}

//
//
// interface dakaResult{
//   dataParam:number,
//   coinCount:number
// }