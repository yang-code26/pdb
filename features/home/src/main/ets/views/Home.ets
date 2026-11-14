import { HomeStyle } from './shouye_xfy_style'

@ComponentV2
export struct Home {
  build() {
    Scroll() {
      Column({ space: 16 }) {

        // 1.搜索框
        Row() {
          Search({
            placeholder: "搜课程、搜帖子、搜活动"
          })
            .width('100%')
            .height(44)
            // 白玻璃 72%：ARGB，B8 ≈ 72% 不透明度
            .backgroundColor('#B8FFFFFF')
            // 背景模糊 24
            .backdropBlur(24)
            .borderRadius(22)
            // 占位字 13px #8A97A2
            .placeholderColor('#8A97A2')
            .placeholderFont({ size: 13 })
            // 左侧搜索图标 20×20
            .searchIcon({
              size: 20,
              color: '#8A97A2'
            })
        }

        // 2. 主视觉卡片
        Column({ space: 10 }) {
          Text('跑者')
            .fontSize(14)
            .fontColor('#FFFFFF')

          Text('今天也要动起来')
            .fontSize(25)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .lineHeight(34)

          Text('今日已完成 0.0 / 2.0 km')
            .fontSize(14)
            .fontColor(HomeStyle.lightGold)

        }
        .width('100%')
        .height(150)
        .padding(18)
        .margin({ bottom: 10 })
        .alignItems(HorizontalAlign.Start)
        .justifyContent(FlexAlign.Center)
        .backgroundColor(HomeStyle.primary)
        .borderRadius(HomeStyle.cardRadius)

        //       // 3. 六个快捷入口
        //       Column({ space: 12 }) {
        //         Row() {
        //           Text('快捷入口')
        //             .fontSize(HomeStyle.sectionTitleSize)
        //             .fontWeight(FontWeight.Bold)
        //             .fontColor(HomeStyle.title)
        //
        //           Blank()
        //
        //           Text('全部功能')
        //             .fontSize(11)
        //             .fontColor(HomeStyle.secondary)
        //         }
        //         .width('100%')
        //
        //         Row() {
        //           this.Shortcut('🏃', '阳光跑')
        //           this.Shortcut('📍', '校园跑')
        //           this.Shortcut('✓', '完成打卡')
        //         }
        //         .width('100%')
        //         .justifyContent(FlexAlign.SpaceBetween)
        //
        //         Row() {
        //           this.Shortcut('🏆', '排行榜')
        //           this.Shortcut('👟', '跑鞋装')
        //           this.Shortcut('🎓', '体育学分')
        //         }
        //         .width('100%')
        //         .justifyContent(FlexAlign.SpaceBetween)
        //       }
        //       .width('100%')
        //       .padding(14)
        //       .backgroundColor(HomeStyle.white)
        //       .borderRadius(HomeStyle.cardRadius)
        //
        //       // 4. 闪金币和今日任务
        //       Row({ space: 10 }) {
        //
        //         Column({ space: 8 }) {
        //           Text('我的闪金币')
        //             .fontSize(11)
        //             .fontColor(HomeStyle.secondary)
        //
        //           Text('128')
        //             .fontSize(30)
        //             .fontWeight(FontWeight.Bold)
        //             .fontColor(HomeStyle.gold)
        //
        //           Text('点击查看金币明细  ›')
        //             .fontSize(10)
        //             .fontColor(HomeStyle.secondary)
        //         }
        //         .layoutWeight(3)
        //         .height(100)
        //         .padding(14)
        //         .alignItems(HorizontalAlign.Start)
        //         .justifyContent(FlexAlign.Center)
        //         .backgroundColor(HomeStyle.white)
        //         .borderRadius(HomeStyle.cardRadius)
        //
        //         Column({ space: 8 }) {
        //           Text('今日任务')
        //             .fontSize(13)
        //             .fontWeight(FontWeight.Bold)
        //             .fontColor(HomeStyle.title)
        //
        //           Text('完成一次校园跑')
        //             .fontSize(10)
        //             .fontColor(HomeStyle.secondary)
        //
        //           Button('去完成')
        //             .fontSize(10)
        //             .fontColor(HomeStyle.white)
        //             .backgroundColor(HomeStyle.red)
        //             .borderRadius(16)
        //             .height(28)
        //         }
        //         .layoutWeight(2)
        //         .height(100)
        //         .padding(12)
        //         .alignItems(HorizontalAlign.Start)
        //         .justifyContent(FlexAlign.Center)
        //         .backgroundColor(HomeStyle.white)
        //         .borderRadius(HomeStyle.cardRadius)
        //       }
        //       .width('100%')
        //
        //       // 5. 今日装备
        //       Column({ space: 12 }) {
        //         Row() {
        //           Text('今日装备')
        //             .fontSize(HomeStyle.sectionTitleSize)
        //             .fontWeight(FontWeight.Bold)
        //             .fontColor(HomeStyle.title)
        //
        //           Blank()
        //
        //           Text('更多装备  ›')
        //             .fontSize(11)
        //             .fontColor(HomeStyle.secondary)
        //         }
        //         .width('100%')
        //
        //         Row({ space: 10 }) {
        //           this.GoodsCard('轻便跑步鞋', '¥129', '新品')
        //           this.GoodsCard('运动速干衣', '¥89', '推荐')
        //         }
        //         .width('100%')
        //       }
        //       .width('100%')
        //
        //       // 6. 操场新鲜事
        //       Column({ space: 12 }) {
        //         Row() {
        //           Text('操场新鲜事')
        //             .fontSize(HomeStyle.sectionTitleSize)
        //             .fontWeight(FontWeight.Bold)
        //             .fontColor(HomeStyle.title)
        //
        //           Blank()
        //
        //           Text('更多动态  ›')
        //             .fontSize(11)
        //             .fontColor(HomeStyle.secondary)
        //         }
        //         .width('100%')
        //
        //         Row({ space: 10 }) {
        //           this.NewsCard('清晨六点的操场', '今天也要坚持跑步', '小跑者 · 128浏览')
        //           this.NewsCard('和朋友一起打卡', '校园跑的快乐时光', '运动少年 · 86浏览')
        //         }
        //         .width('100%')
        //       }
        //       .width('100%')
        //
        //     }
        //     .width('100%')
        //     .padding({
        //       left: HomeStyle.pagePadding,
        //       right: HomeStyle.pagePadding,
        //       top: 18,
        //       bottom: 24
        //     })
        //   }
        //   .width('100%')
        //   .height('100%')
        //   .backgroundColor(HomeStyle.pageBg)
        // }
        //
        // // 快捷入口
        // @Builder
        // Shortcut(icon: string, name: string) {
        //   Column({ space: 6 }) {
        //     Text(icon)
        //       .fontSize(23)
        //       .fontColor(HomeStyle.primary)
        //
        //     Text(name)
        //       .fontSize(10)
        //       .fontColor(HomeStyle.secondary)
        //   }
        //   .width('30%')
        //   .height(66)
        //   .justifyContent(FlexAlign.Center)
        //   .backgroundColor(HomeStyle.pageBg)
        //   .borderRadius(HomeStyle.smallRadius)
        // }
        //
        // // 商品卡片
        // @Builder
        // GoodsCard(name: string, price: string, tag: string) {
        //   Column({ space: 8 }) {
        //     Stack({ alignContent: Alignment.TopStart }) {
        //       Column() {
        //         Text('装备图片')
        //           .fontSize(11)
        //           .fontColor(HomeStyle.muted)
        //       }
        //       .width('100%')
        //       .height(78)
        //       .justifyContent(FlexAlign.Center)
        //       .alignItems(HorizontalAlign.Center)
        //       .backgroundColor('#E9EEF2')
        //       .borderRadius(HomeStyle.smallRadius)
        //
        //       Text(tag)
        //         .fontSize(9)
        //         .fontColor(HomeStyle.white)
        //         .backgroundColor(HomeStyle.gold)
        //         .padding({ left: 6, right: 6, top: 3, bottom: 3 })
        //         .borderRadius(5)
        //     }
        //
        //     Text(name)
        //       .fontSize(12)
        //       .fontColor(HomeStyle.title)
        //       .maxLines(1)
        //
        //     Text(price)
        //       .fontSize(14)
        //       .fontWeight(FontWeight.Bold)
        //       .fontColor(HomeStyle.red)
        //   }
        //   .layoutWeight(1)
        //   .padding(8)
        //   .backgroundColor(HomeStyle.white)
        //   .borderRadius(HomeStyle.cardRadius)
        // }
        //
        // // 校园动态卡片
        // @Builder
        // NewsCard(title: string, description: string, author: string) {
        //   Column({ space: 7 }) {
        //     Column() {
        //       Text('动态图片')
        //         .fontSize(11)
        //         .fontColor(HomeStyle.muted)
        //     }
        //     .width('100%')
        //     .height(90)
        //     .justifyContent(FlexAlign.Center)
        //     .alignItems(HorizontalAlign.Center)
        //     .backgroundColor('#E9EEF2')
        //     .borderRadius(HomeStyle.smallRadius)
        //
        //     Text(title)
        //       .fontSize(12)
        //       .fontWeight(FontWeight.Medium)
        //       .fontColor(HomeStyle.title)
        //       .maxLines(1)
        //
        //     Text(description)
        //       .fontSize(10)
        //       .fontColor(HomeStyle.secondary)
        //       .maxLines(1)
        //
        //     Text(author)
        //       .fontSize(9)
        //       .fontColor(HomeStyle.muted)
      }
      .layoutWeight(1)
      .padding(8)
      .backgroundColor(HomeStyle.white)
      .borderRadius(HomeStyle.cardRadius)
    }
  }
}