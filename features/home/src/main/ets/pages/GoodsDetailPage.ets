import { HMRouter, HMRouterMgr } from '@hadss/hmrouter'
import { HomeApi, GoodsVO } from '../api/HomeApi'
import { HomeStyle } from '../views/shouye_xfy_style'

interface GoodsRouteParam {
  goodsId: number
}

// [HMRouter] 首页装备卡片对应的商品详情页
@HMRouter({ pageUrl: 'GoodsDetailPage' })
@ComponentV2
export struct GoodsDetailPage {
  // 沉浸式全屏顶部安全区，统一从 EntryAbility 读取
  @Local topSafeHeight: number = AppStorage.get<number>('topSafeHeight') ?? 0
  @Local goodsId: number = 0
  @Local goods: GoodsVO | null = null
  @Local loading: boolean = true
  @Local errorMsg: string = ''

  aboutToAppear(): void {
    const param = HMRouterMgr.getCurrentParam() as GoodsRouteParam | null
    if (param && param.goodsId > 0) {
      this.goodsId = param.goodsId
    }
    this.loadGoods()
  }

  async loadGoods(): Promise<void> {
    if (this.goodsId <= 0) {
      this.loading = false
      this.errorMsg = '商品参数不正确'
      return
    }
    this.loading = true
    this.errorMsg = ''
    try {
      const res = await HomeApi.findGoodsById(this.goodsId)
      if (res.code === 200 && res.data) {
        this.goods = res.data
      } else {
        this.goods = null
        this.errorMsg = res.msg || '商品信息加载失败'
      }
    } catch (err) {
      this.goods = null
      this.errorMsg = '网络异常，请稍后重试'
      console.error('[GoodsDetailPage] 加载商品失败', JSON.stringify(err))
    }
    this.loading = false
  }

  @Builder
  specRow(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(13)
        .fontColor(HomeStyle.secondary)
      Blank()
      Text(value)
        .fontSize(13)
        .fontColor(HomeStyle.title)
        .maxLines(1)
    }
    .width('100%')
    .padding({ top: 10, bottom: 10 })
    .border({ width: { bottom: 1 }, color: HomeStyle.border })
  }

  build() {
    Column() {
      // 顶部返回 + 标题
      Row({ space: 12 }) {
        Text('<')
          .fontSize(26)
          .fontColor(HomeStyle.primary)
          .width(32)
          .height(32)
          .textAlign(TextAlign.Center)
          .onClick(() => {
            HMRouterMgr.pop()
          })
        Text('商品详情')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor(HomeStyle.title)
      }
      .width('100%')
      .height(48)

      if (this.loading) {
        Column() {
          LoadingProgress()
            .width(32)
            .height(32)
          Text('正在加载商品...')
            .fontSize(13)
            .fontColor(HomeStyle.secondary)
            .margin({ top: 10 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.errorMsg !== '') {
        Column() {
          Text('加载失败')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor(HomeStyle.title)
          Text(this.errorMsg)
            .fontSize(12)
            .fontColor(HomeStyle.secondary)
            .margin({ top: 8 })
          Button('重试')
            .onClick(() => {
              this.loadGoods()
            })
            .width(100)
            .height(36)
            .margin({ top: 16 })
            .fontSize(13)
            .fontColor(HomeStyle.white)
            .backgroundColor(HomeStyle.primary)
            .borderRadius(18)
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.goods !== null) {
        Scroll() {
          Column({ space: 14 }) {
            Stack({ alignContent: Alignment.TopStart }) {
              Image(this.goods.cover_url)
                .width('100%')
                .height(240)
                .objectFit(ImageFit.Cover)
                .borderRadius(HomeStyle.cardRadius)

              if (this.goods.tag.length > 0) {
                Text(this.goods.tag)
                  .fontSize(11)
                  .fontColor(HomeStyle.white)
                  .backgroundColor(HomeStyle.gold)
                  .borderRadius(6)
                  .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                  .margin({ left: 12, top: 12 })
              }
            }
            .width('100%')

            Column({ space: 8 }) {
              Text(this.goods.title)
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor(HomeStyle.title)
                .width('100%')

              Text('¥' + this.goods.price)
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor(HomeStyle.red)
                .width('100%')
            }
            .width('100%')
            .padding(16)
            .backgroundColor(HomeStyle.white)
            .borderRadius(HomeStyle.cardRadius)

            // 规格参数：全部来自后端现有字段，不新增虚构参数
            Column({ space: 2 }) {
              Text('规格参数')
                .fontSize(HomeStyle.sectionTitleSize)
                .fontWeight(FontWeight.Bold)
                .fontColor(HomeStyle.title)
                .width('100%')
                .margin({ bottom: 4 })

              this.specRow('商品编号', 'No.' + this.goods.id)
              this.specRow('商品标签', this.goods.tag.length > 0 ? this.goods.tag : '常规')
              this.specRow('浏览量', this.goods.view_count.toString())
              this.specRow('上架时间', this.goods.create_time.slice(0, 10))
            }
            .width('100%')
            .padding(16)
            .backgroundColor(HomeStyle.white)
            .borderRadius(HomeStyle.cardRadius)

            // 商品描述：基于真实标题/标签生成，避免写死到某一条商品
            Column({ space: 8 }) {
              Text('商品描述')
                .fontSize(HomeStyle.sectionTitleSize)
                .fontWeight(FontWeight.Bold)
                .fontColor(HomeStyle.title)
                .width('100%')

              Text(`${this.goods.title}适合校园跑步、日常训练与运动休闲场景。` +
                (this.goods.tag.length > 0 ? `当前标签：${this.goods.tag}。` : '') +
                '具体尺码与材质以实物为准。')
                .fontSize(13)
                .fontColor(HomeStyle.secondary)
                .lineHeight(22)
                .width('100%')
            }
            .width('100%')
            .padding(16)
            .backgroundColor(HomeStyle.white)
            .borderRadius(HomeStyle.cardRadius)

            Button('返回首页')
              .onClick(() => {
                HMRouterMgr.pop()
              })
              .width('100%')
              .height(44)
              .margin({ top: 6, bottom: 20 })
              .fontSize(15)
              .fontColor(HomeStyle.white)
              .backgroundColor(HomeStyle.primary)
              .borderRadius(22)
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 4 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .height('100%')
    .padding({
      left: 16,
      right: 16,
      bottom: 16,
      top: 16 + this.topSafeHeight
    })
    .backgroundColor(HomeStyle.pageBg)
  }
}
