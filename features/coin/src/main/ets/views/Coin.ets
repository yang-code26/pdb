import { HMRouterMgr } from '@hadss/hmrouter';
import { AppColor, AppSpace, AppRadius, AppFont, AppSize } from '../common/CoinStyle';

@Preview                // 预览器入口：缺了它预览器不生成 preview.ets，页面一片空白
@ComponentV2            // V2 状态管理，与全工程保持一致
export struct Coin {

  clickevent(pageurl: string) {
    HMRouterMgr.push({ pageUrl: pageurl })
  }

  @Builder
  note(img: Resource, text1: string, text2: string, buttom1: string, pageurl: string) {
    Row() {
      Row() {
        Image(img)
          .width(AppSize.icon)
          .height(AppSize.icon)
          .borderRadius(AppRadius.block)
          .backgroundColor(AppColor.pageBg)
        Column() {
          Text(text1)
            .fontSize(AppFont.title)
            .fontColor(AppColor.textPri)
            .fontWeight(FontWeight.Medium)
          Text(text2)
            .fontSize(AppFont.desc)
            .fontColor(AppColor.textSec)
            .margin({ top: AppSpace.xs })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        .margin({ left: AppSpace.md })
      }
      .layoutWeight(1)

      Button(buttom1)
        .fontSize(AppFont.label)
        .fontColor(Color.White)
        .backgroundColor(AppColor.textPri)
        .borderRadius(AppRadius.chip)
        .height(AppSize.buttonH)
        .onClick(() => {
          this.clickevent(pageurl)
        })
    }
    .width('100%')
    .padding(AppSpace.lg)
    .backgroundColor(AppColor.cardBg)
    .borderRadius(AppRadius.card)
    .margin({ bottom: AppSpace.sm })
  }

  build() {
    Column() {
      // 闪金币余额页面
      Column() {
        Text('闪金币余额')
          .fontSize(AppFont.title)
          .fontColor(AppColor.textSec)
        Row() {
          Text('200')
            .fontSize(AppSize.balanceFont)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColor.textPri)
          Text(' = 2.00元（校园消费抵扣）')
            .fontSize(AppFont.desc)
            .fontColor(AppColor.textMut)
            .margin({ left: AppSpace.sm })
        }
        .margin({ top: AppSpace.sm })
      }
      .width('100%')
      .padding(AppSpace.lg)
      .alignItems(HorizontalAlign.Start)
      .backgroundColor(AppColor.cardBg)
      .borderRadius(AppRadius.card)
      .margin({ bottom: AppSpace.md })

      // 打卡界面
      Row() {
        Image($r('app.media.badge_streak7'))
          .width(AppSize.badge)
          .height(AppSize.badge)
        Column() {
          Text('连续打卡7天')
            .fontSize(AppFont.title)
            .fontColor(AppColor.textPri)
            .fontWeight(FontWeight.Medium)
          Text('已经连续打卡3天，再跑4天得限定徽章')
            .fontSize(AppFont.desc)
            .fontColor(AppColor.textSec)
            .margin({ top: AppSpace.xs })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        .margin({ left: AppSpace.md })
        Button('看进度')
          .fontSize(AppFont.label)
          .fontColor(Color.White)
          .backgroundColor(AppColor.textPri)
          .borderRadius(AppRadius.chip)
          .height(AppSize.buttonH)
          .onClick(() => {

          })
      }
      .width('100%')
      .padding(AppSpace.lg)
      .backgroundColor(AppColor.cardBg)
      .borderRadius(AppRadius.card)
      .margin({ bottom: AppSpace.md })

      // 每日寻宝
      Row() {
        Column() {
          Text('每日寻宝 50金币一次')
            .fontSize(AppFont.title)
            .fontColor(AppColor.textPri)
            .fontWeight(FontWeight.Medium)
          Text('奖池：跑鞋券/校园周边/金币翻倍')
            .fontSize(AppFont.desc)
            .fontColor(AppColor.textSec)
            .margin({ top: AppSpace.xs })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        Button('去寻宝')
          .fontSize(AppFont.label)
          .fontColor(Color.White)
          .backgroundColor(AppColor.textPri)
          .borderRadius(AppRadius.chip)
          .height(AppSize.buttonH)
          .onClick(() => {

          })
      }
      .width('100%')
      .padding(AppSpace.lg)
      .backgroundColor(AppColor.cardBg)
      .borderRadius(AppRadius.card)
      .margin({ bottom: AppSpace.md })

      // 活动页面
      Column() {
        this.note($r('app.media.ic_photo_24'), '深度浏览3个商品', '+10金币/上限1次', '去完成', 'runPage')
        this.note($r('app.media.ic_stopwatch_24'), '完成1次有效阳光跑', '+20金币/每日', '去跑步', 'runPage')
        this.note($r('app.media.ic_comment_24'), '发一天跑步日记', '+8金币/每日', '去发帖', 'runPage')
      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .padding(AppSpace.lg)
    .backgroundColor(AppColor.pageBg)
  }
}
