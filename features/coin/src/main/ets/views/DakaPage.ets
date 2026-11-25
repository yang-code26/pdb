import { HMRouter, HMRouterMgr } from '@hadss/hmrouter'
import { IBestButton,IBestIcon, IBestStep, IBestSteps } from '@ibestservices/ibest-ui'
import { CoinStore } from '../common/CoinStore'

// @Entry
@HMRouter({
  pageUrl:'DakaPage'
})
@ComponentV2
export struct DakaPage {

  // aboutToAppear(): void {
  //   this.dakaParams = HMRouterMgr.getCurrentParam() as dakaObj
  // }
  // @Local dataParam:number = 0
  @Local dataArr:number[] = [1,2,3,4,5,6,7]
  // @Local dakaParams:dakaObj = {dataParam:0,coinCount:0}
  @Local store: CoinStore = CoinStore.connect()
  // 沉浸式全屏顶部安全区，统一从 EntryAbility 读取
  @Local topSafeHeight: number = AppStorage.get<number>('topSafeHeight') ?? 0

  aboutToAppear(): void {
    // 进入页面先同步服务端最新天数/余额/今日状态
    this.store.loadFromServer()
  }




 build() {

   Column(){
     //顶部返回按键
     Row(){
       IBestButton({
         round:true,
         text:'<',
         color:'#ffded3f5',
         fontColor:'#ff0e0d0d',
         // fontWeight:FontWeight.Bold,
         btnFontSize:20,
         onBtnClick:()=>{
           HMRouterMgr.pop()
       }
       })

       Text('打卡进度')
         .margin({left:20})
     }
     .width('100%')
     .margin({
       top:40
     })
     //圆形进度条
     Column(){
       DataPanel({ values: [this.store.dataParam], max: 7, type: DataPanelType.Circle })
         .width(180)
         .height(180)
         .strokeWidth(15)
         .margin({bottom:5})
       Column() {
         Text('已连续打卡')
           .fontSize(16)
           .fontColor('#ffaeabab')
         Row(){
           Text(`${this.store.dataParam}`)
             .fontSize(40)
             .fontWeight(FontWeight.Bold)
             .fontColor('#8B5CF6')
           Text('/ 7 天')
             .fontSize(22)
         }
         .alignItems(VerticalAlign.Bottom)
         if (7-this.store.dataParam ==0){
           Text('恭喜您连续跑步7天')
             .fontColor('#A575EB')
             .fontSize(22)
         }else {
           Text(`再跑${7-this.store.dataParam}天，勋章到手`)
             .fontColor('#A575EB')
             .fontSize(22)
         }

       }
     }
     .margin({
       bottom:15
     })
     //横向进度条
     Column({space:10}){
       Row(){
         Text('这7天')
           .fontSize(20)
         Text('走好每一步')
           .fontSize(15)
           .fontColor('#ff1f1f1f')
       }
       .margin({bottom:15})
       .width('100%')
       .justifyContent(FlexAlign.SpaceBetween)
       //进度条书写界面
       IBestSteps({
         groupId:'dakaCoinSteps',
         active:this.store.dataParam-1,
         type:'icon',
         activeIcon:'passed',
         inactiveIcon:'circle',
         inactiveColor: '#fff64c4c',
         activeColor:'#A575EB',
         bgColor:Color.Transparent,
         iconSize:'20'
       }){
         ForEach(this.dataArr,(data: number,index: number)=>{
           IBestStep({
             groupId:'dakaCoinSteps',
             title:`第${index+1}天`,
             description:index+1 ==7?'限定勋章':'+10金币',
           })
         })
       }
       // IBestButton({
       //   text:'打卡 +10金币',
       //   type:'success',
       //   color: '#ffbd9bf8',
       //   onBtnClick:()=>{
       //     // const newCoin = this.store.coinCount + 10
       //     // const newData = this.store.dataParam + 1>=7?7:this.store.dataParam + 1
       //     this.store.checkIn()
       //     HMRouterMgr.pop(
       //     //   {
       //     //   navigationId:'mainNavId',
       //     //   param:{
       //     //     dataParam:newData,
       //     //     coinCount:newCoin
       //     //   }
       //     // }
       //     )
       //   }
       // })
       IBestButton({
         text: this.store.checkedToday ? '今日已打卡' : '打卡 +10金币', // ★★改：顶部返回栏看天数，这里按钮文案按状态变
         type:'success',
         color: this.store.checkedToday ? '#C9C1D6' : '#7C3AED', // ★★新增：已打卡置灰
         onBtnClick: async (): Promise<void> => {
          if (this.store.checkedToday) return;
          // 打卡改由后端事务记账，成功后回填余额与连续天数
          const ok: boolean = await this.store.checkInRemote();
          if (!ok) {
            // 失败时刷新一次，避免本地按钮态与服务端不一致
            this.store.loadFromServer();
          }
        }
       })
     }
     .borderRadius(20)
     .width('100%')
     // .height(150)
     .padding(15)
     .linearGradient({
       direction: GradientDirection.Bottom,
       colors: [
         ['#ffc1f68b',0], ['#ffc7ef8d',1]
       ]
     })
     .backgroundBlurStyle(BlurStyle.Thin)
   }
  .padding({
    left:15,
    right:15,
    top: this.topSafeHeight
  })

 }
}


// interface dakaObj{
//   dataParam:number,
//   coinCount:number
// }