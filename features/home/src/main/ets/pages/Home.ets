import { HomeStyle } from '../views/shouye_xfy_style'
import { HomeApi, GoodsVO } from '../api/HomeApi'
import { MoreDynamic } from './MoreDynamic'
import { MoreEquipment } from './MoreEquipment'
import { SunshineRun } from './functional/SunshineRun'
import { CampusRun } from './functional/CampusRun'
import { CheckIn } from './functional/CheckIn'
import { Ranking } from './functional/Ranking'
import { ShoeHall } from './functional/ShoeHall'
import { SportCredit } from './functional/SportCredit'
import { HMRouterMgr } from '@hadss/hmrouter'

@ComponentV2
export struct Home {
  @Local goodsList: GoodsVO[] = []
  pageStack: NavPathStack = new NavPathStack()
  // @Local newsList: NewsVO[] = []

  async loadGoodsList() {
    try {
      const result = await HomeApi.findGoodsList()

      if (result.code === 200) {
        this.goodsList = result.data

        console.info(
          '商品图片地址：' +
            JSON.stringify(this.goodsList.map(item => item.cover_url))
        )
        console.info('首页商品加载成功：' + JSON.stringify(result.data))
      }
    } catch (error) {
      console.error('首页商品加载失败：' + JSON.stringify(error))
    }
  }

  aboutToAppear() {
    this.loadGoodsList()
  }

  getGoodsImage(imageUrl: string): Resource {
    const imageName = imageUrl.split('/').pop() ?? ''

    const imageMap: Record<string, Resource> = {
      // 'field_night.jpg': $r('app.media.field_night'),
      'track_indoor.jpg': $r('app.media.track_indoor'),
      'clock_wall.jpg': $r('app.media.clock_wall'),
      'library.jpg': $r('app.media.library'),
      // 'track_outdoor.jpg': $r('app.media.track_outdoor'),
      'gear_sneakers.jpg': $r('app.media.gear_sneakers')
    }
    return imageMap[imageName] ?? $r('app.media.library')
  }

  getNewsImage(imageUrl: string): Resource {
    const imageName = imageUrl.split('/').pop() ?? ''

    const imageMap: Record<string, Resource> = {
      'track_outdoor.jpg': $r('app.media.stand_blue'),
      'gear_sneakers.jpg': $r('app.media.gear_sneakers'),
      'library.jpg': $r('app.media.library')
    }

    return imageMap[imageName] ?? $r('app.media.gear_sneakers')
  }

  @Builder
  pageMap(name: string) {
    if (name === 'MoreEquipment') {
      NavDestination() {
        MoreEquipment()
      }
      .title('更多装备')
    } else if (name === 'MoreDynamic') {
      NavDestination() {
        MoreDynamic()
      }
      .title('更多动态')
    }
    else if (name === 'SunshineRun') {
      NavDestination() {
        SunshineRun()
      }
      .title('阳光跑')
    } else if (name === 'CampusRun') {
      NavDestination() {
        CampusRun()
      }
      .title('校园跑')
    } else if (name === 'CheckIn') {
      NavDestination() {
        CheckIn()
      }
      .title('连续打卡')
    } else if (name === 'Ranking') {
      NavDestination() {
        Ranking()
      }
      .title('排行榜')
    } else if (name === 'ShoeHall') {
      NavDestination() {
        ShoeHall()
      }
      .title('跑鞋堂')
    } else if (name === 'SportCredit') {
      NavDestination() {
        SportCredit()
      }
      .title('体育学分')
    }
  }

  build() {
    Navigation(this.pageStack){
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

          // 3. 闪金币和今日任务
          Row({ space: 10 }) {
            // 我的闪金币卡
            Column() {
              Row() {

                // 左侧：金币信息
                Column({ space: 6 }) {

                  // 标题
                  Text('我的闪金币')
                    .fontSize(13)
                    .fontColor('#5C6B75')
                    .width('100%')

                  // 金币余额
                  Text('200')
                    .fontSize(30)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(HomeStyle.gold)
                    .width('100%')

                  // 金币进度条
                  Stack({ alignContent: Alignment.Start }) {
                    Row()
                      .width('100%')
                      .height(6)
                      .backgroundColor(HomeStyle.border)
                      .borderRadius(3)

                    Row()
                      .width('52%')
                      .height(6)
                      .backgroundColor(HomeStyle.gold)
                      .borderRadius(3)
                  }
                  .width('100%')
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)

                // 右侧：去任务按钮
                Button() {
                  Text('去任务')
                    .fontSize(15)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(HomeStyle.white)
                    .textAlign(TextAlign.Center)
                }
                .onClick(()=>{
                  HMRouterMgr.push({pageUrl:"coinMainPage"})
                })
                .width(80)
                .height(60)
                .backgroundColor(HomeStyle.gold)
                .borderRadius(18)
              }
              .width('100%')
              .height('100%')
              .alignItems(VerticalAlign.Center)
              .justifyContent(FlexAlign.SpaceBetween)
            }
            .layoutWeight(1.3)
            .height('100%')
            .padding(14)
            .justifyContent(FlexAlign.SpaceBetween)
            .backgroundColor(HomeStyle.white)
            .backgroundBlurStyle(BlurStyle.Thin)
            .borderRadius(16)

            // // 今日任务卡
            // Column({ space: 5 }) {
            //
            //   // 标题
            //   Text('今日任务 1/3')
            //     .fontSize(14)
            //     .fontWeight(FontWeight.Bold)
            //     .fontColor('#12213A')
            //     .width('100%')
            //
            //   // 任务说明
            //   Text('浏览 6 个商品 · 深度测试')
            //     .fontSize(13)
            //     .fontColor('#5C6B75')
            //     .lineHeight(16.5)
            //     .width('100%')
            //
            //   // 去完成按钮
            //   Row() {
            //     Button('去完成')
            //       .fontSize(15)
            //       .fontWeight(FontWeight.Medium)
            //       .fontColor(HomeStyle.white)
            //       .backgroundColor(HomeStyle.red)
            //       .borderRadius(20)
            //       .height(30)
            //   }
            //   .alignSelf(ItemAlign.Start)
            // }
            // .layoutWeight(1)
            // .height('100%')
            // .padding(14)
            // .justifyContent(FlexAlign.SpaceBetween)
            // .backgroundColor(HomeStyle.white)
            // .backgroundBlurStyle(BlurStyle.Thin)
            // .borderRadius(16)
          }
          .width('100%')
          .height(124)
          .justifyContent(FlexAlign.SpaceBetween)

          // 金刚区：六个功能入口
          Row({ space: 8 }) {

            // 1. 阳光跑
            Column({ space: 8 }) {
              Image($r('app.media.ic_stopwatch_24'))
                .width(24)
                .height(24)
                .objectFit(ImageFit.Contain)

              Text('阳光跑')
                .fontSize(10)
                .fontColor('#5C6B75')
                .maxLines(1)
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Center)
            .onClick(() => {
              this.pageStack.pushPath({ name: 'SunshineRun' })
            })

            // 2. 校园跑
            Column({ space: 8 }) {
              Image($r('app.media.ic_route_24'))
                .width(24)
                .height(24)
                .objectFit(ImageFit.Contain)

              Text('校园跑')
                .fontSize(10)
                .fontColor('#5C6B75')
                .maxLines(1)
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Center)
            .onClick(() => {
              this.pageStack.pushPath({ name: 'CampusRun' })
            })

            // 3. 连续打卡
            Column({ space: 8 }) {
              Image($r('app.media.ic_flame_24'))
                .width(24)
                .height(24)
                .objectFit(ImageFit.Contain)

              Text('连续打卡')
                .fontSize(10)
                .fontColor('#5C6B75')
                .maxLines(1)
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Center)
            .onClick(() => {
              this.pageStack.pushPath({ name: 'CheckIn' })
            })

            // 4. 排行榜
            Column({ space: 8 }) {
              Image($r('app.media.ic_rank_24'))
                .width(24)
                .height(24)
                .objectFit(ImageFit.Contain)

              Text('排行榜')
                .fontSize(10)
                .fontColor('#5C6B75')
                .maxLines(1)
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Center)
            .onClick(() => {
              this.pageStack.pushPath({ name: 'Ranking' })
            })

            // 5. 跑鞋堂
            Column({ space: 8 }) {
              Image($r('app.media.ic_shoe_24'))
                .width(24)
                .height(24)
                .objectFit(ImageFit.Contain)

              Text('跑鞋堂')
                .fontSize(10)
                .fontColor('#5C6B75')
                .maxLines(1)
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Center)
            .onClick(() => {
              this.pageStack.pushPath({ name: 'ShoeHall' })
            })

            // 6. 体育学分
            Column({ space: 8 }) {
              Image($r('app.media.ic_cert_24'))
                .width(24)
                .height(24)
                .objectFit(ImageFit.Contain)

              Text('体育学分')
                .fontSize(10)
                .fontColor('#5C6B75')
                .maxLines(1)
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Center)
            .onClick(() => {
              this.pageStack.pushPath({ name: 'SportCredit' })
            })

          }
          .width('100%')
          .padding({
            left: 14,
            right: 14,
            top: 10,
            bottom: 10
          })
          .alignItems(VerticalAlign.Top)
          .backgroundColor('#FFFFFF')
          .border({
            width: 1,
            color: '#E4E9ED'
          })
          .borderRadius(16)


          // 5. 今日装备
          Column({ space: 12 }) {
            Row() {
              Text('今日装备')
                .fontSize(HomeStyle.sectionTitleSize)
                .fontWeight(FontWeight.Bold)
                .fontColor(HomeStyle.title)

              Blank()

              Text('更多装备  ›')
                .fontSize(11)
                .fontColor(HomeStyle.secondary)
                .onClick(() => {
                  console.info('点击了更多装备')
                  this.pageStack.pushPath({ name: 'MoreEquipment' })
                })
            }

            .width('100%')

            Row({ space: 10 }) {
              ForEach(this.goodsList.slice(0, 2), (item: GoodsVO) => {
                this.GoodsV0(
                  item.title,
                  '¥' + item.price,
                  item.tag,
                  item.cover_url
                )
              }, (item: GoodsVO) => item.id.toString())
            }
            .width('100%')

          }
          .width('100%')

          // 6. 操场新鲜事
          Column({ space: 12 }) {
            Row() {
              Text('操场新鲜事')
                .fontSize(HomeStyle.sectionTitleSize)
                .fontWeight(FontWeight.Bold)
                .fontColor(HomeStyle.title)

              Blank()

              Text('更多动态  ›')
                .fontSize(11)
                .fontColor(HomeStyle.secondary)
                .onClick(() => {
                  this.pageStack.pushPath({ name: 'MoreDynamic' })
                })
            }
            .width('100%')

            Row({ space: 10 }) {
              this.NewsCard(
                '清晨六点的操场',
                '今天也要坚持跑步',
                '小跑者 · 128浏览',
                'assets/features/home/track_outdoor.jpg'
              )

              this.NewsCard(
                '和朋友一起打卡',
                '校园跑的快乐时光',
                '运动少年 · 86浏览',
                'assets/features/home/gear_sneakers.jpg'
              )
            }
            .width('100%')
            // Row({ space: 10 }) {
            //   ForEach(this.newsList.slice(0, 2), (item: NewsVO) => {
            //     this.NewsCard(
            //       item.title,
            //       item.description,
            //       item.author,
            //       item.cover_url
            //     )
            //   }, (item: NewsVO) => item.id.toString())
            // }
            // .width('100%')
          }
          .width('100%')

        }
        .width('100%')
        .padding({
          left: HomeStyle.pagePadding,
          right: HomeStyle.pagePadding,
          top: 18,
          bottom: 24
        })
      }
      .width('100%')
      .height('100%')
      .backgroundColor(HomeStyle.pageBg)
    }
    .navDestination(this.pageMap)
    .mode(NavigationMode.Stack)
  }

  // 今日装备
  @Builder
  GoodsV0(
    name: string,
    price: string,
    tag: string,
    cover_url: string
  ) {
    Column({ space: 8 }) {
      // 商品图片和标签
      Stack({ alignContent: Alignment.TopStart }) {
        Image(this.getGoodsImage(cover_url))
          .width('100%')
          .height(78)
          .objectFit(ImageFit.Cover)
          .width('100%')
          .height(78)
          .objectFit(ImageFit.Cover)
          .backgroundColor('#E9EEF2')
          .borderRadius(HomeStyle.smallRadius)

        // 商品标签
        Text(tag)
          .fontSize(9)
          .fontColor(HomeStyle.white)
          .backgroundColor(HomeStyle.gold)
          .padding({
            left: 6,
            right: 6,
            top: 3,
            bottom: 3
          })
          .borderRadius(5)
      }
      .width('100%')
      .height(78)

      // 商品名称
      Text(name)
        .fontSize(12)
        .fontColor(HomeStyle.title)
        .maxLines(1)

      // 商品价格
      Text(price)
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor(HomeStyle.red)
    }
    .layoutWeight(1)
    .padding(8)
    .backgroundColor(HomeStyle.white)
    .borderRadius(HomeStyle.cardRadius)
  }

  // 校园动态卡片
  @Builder
  NewsCard(
    title: string,
    description: string,
    author: string,
    imageUrl: string
  ) {
    Column({ space: 7 }) {
      Image(this.getNewsImage(imageUrl))
        .width('100%')
        .height(90)
        .objectFit(ImageFit.Cover)
        .borderRadius(HomeStyle.smallRadius)

      Text(title)
        .fontSize(12)
        .fontWeight(FontWeight.Medium)
        .fontColor(HomeStyle.title)
        .maxLines(1)

      Text(description)
        .fontSize(10)
        .fontColor(HomeStyle.secondary)
        .maxLines(1)

      Text(author)
        .fontSize(9)
        .fontColor(HomeStyle.muted)
    }
    .layoutWeight(1)
    .padding(8)
    .backgroundColor(HomeStyle.pageBg)
    .borderRadius(HomeStyle.cardRadius)
  }
}