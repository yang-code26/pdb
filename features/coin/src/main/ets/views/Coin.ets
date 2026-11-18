
import { HMRouterMgr } from '@hadss/hmrouter';
@ComponentV2
export struct Coin {

  clickevent(pageurl:string){
    HMRouterMgr.push({pageUrl:pageurl})
  }
  @Builder
  note(img:Resource,text1:string,text2:string,buttom1:string,pageurl:string){
    Row(){
      Row(){
        Image(img)
        Column(){
          Text(text1)
          Text(text2)
        }
      }
      Button(buttom1)
        .onClick(()=>{
          this.clickevent(pageurl)
        })
    }
  }



  build() {
    Column(){
      //闪金币余额页面
      Column(){
        Text('闪金币余额')
        Row(){
          Text('200 = 2.00元（校园消费抵扣）')
        }
      }
      //打卡界面
      Row(){
        Image($r('app.media.badge_streak7'))
        Column(){
          Text('连续打卡7天')
          Text('已经连续打卡3天，再跑4天得限定徽章')
        }
        Button('看进度')
          .onClick(()=>{

          })
      }
      //每日寻宝
      Row(){
        Column(){
          Text('每日寻宝 50金币一次')
          Text('奖池：跑鞋券/校园周边/金币翻倍')
        }
        Button('去寻宝')
          .onClick(()=>{

          })
      }
      //活动页面
      Column(){
        this.note($r('app.media.ic_photo_24'),'深度浏览3个商品','+10金币/上限1次','去完成','runPage')
        this.note($r('app.media.ic_stopwatch_24'),'完成1次有效阳光跑','+20金币/每日','去跑步','runPage')
        this.note($r('app.media.ic_comment_24'),'发一天跑步日记','+8金币/每日','去发帖','runPage')
      }
    }
  }
}