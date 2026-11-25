import { HomeApi, GoodsVO } from '../api/HomeApi'
import { HMRouter, HMRouterMgr } from '@hadss/hmrouter'

// [HMRouter] 原由 Home 内部 NavDestination 承载，现改为全局路由注册
@HMRouter({ pageUrl: 'MoreEquipment' })
@ComponentV2
export struct MoreEquipment {
  // 商品列表
  @Local goodsList: GoodsVO[] = []
  // 加载状态
  @Local isLoading: boolean = false
  // 错误提示
  @Local errorMessage: string = ''
  // 沉浸式全屏顶部安全区，统一从 EntryAbility 读取
  @Local topSafeHeight: number = AppStorage.get<number>('topSafeHeight') ?? 0
  // 获取数据库商品
  async loadGoodsList() {
    this.isLoading = true
    this.errorMessage = ''

    try {
      const result = await HomeApi.findGoodsList()

      if (result.code === 200) {
        this.goodsList = result.data ?? []

        console.info(
          '装备列表加载成功：' + JSON.stringify(this.goodsList)
        )
      } else {
        this.errorMessage = '装备数据加载失败'
      }

    } catch (error) {
      console.error(
        '装备列表加载失败：' + JSON.stringify(error)
      )
      this.errorMessage = '网络异常，请检查网络后重试'
    } finally {
      this.isLoading = false
    }
  }

  // 页面出现时加载数据
  aboutToAppear() {
    this.loadGoodsList()
  }

  build() {
    Column({ space: 14 }) {

      // 页面标题
      Row() {
        Text('全部装备')
          .fontSize(21)
          .fontWeight(FontWeight.Bold)
          .fontColor('#172B46')

        Blank()

        Text('共 ' + this.goodsList.length + ' 件')
          .fontSize(12)
          .fontColor('#8A97A2')
      }
      .width('100%')

      // 加载状态
      if (this.isLoading && this.goodsList.length === 0) {

        Column() {
          LoadingProgress()
            .width(32)
            .height(32)

          Text('正在加载装备...')
            .fontSize(13)
            .fontColor('#8A97A2')
            .margin({ top: 10 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)

      } else if (this.errorMessage !== '' &&
        this.goodsList.length === 0) {

        // 加载失败
        Column({ space: 12 }) {
          Text(this.errorMessage)
            .fontSize(14)
            .fontColor('#8A97A2')

          Button('重新加载')
            .onClick(() => {
              this.loadGoodsList()
            })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)

      } else if (this.goodsList.length === 0) {

        // 暂无商品
        Column() {
          Text('暂时没有装备')
            .fontSize(14)
            .fontColor('#8A97A2')
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)

      } else {

        // 双列瀑布流

        WaterFlow() {
          ForEach(
            this.goodsList,
            (item: GoodsVO) => {
              FlowItem() {
                this.GoodsCard(item)
              }
              .width('100%')
            },
            (item: GoodsVO) => item.id.toString()
          )
        }
        .columnsTemplate('1fr 1fr')
        .columnsGap(16)
        .rowsGap(16)
        .layoutDirection(FlexDirection.Column)
        .layoutWeight(1)
        .width('100%')

      }

    }
    .width('100%')
    .height('100%')
    .padding({
      left: 16,
      right: 16,
      top: 16 + this.topSafeHeight,
      bottom: 12
    })
    .backgroundColor('#F3F5F7')
  }

  // 商品卡片
  @Builder
  GoodsCard(item: GoodsVO) {
    Column({ space: 9 }) {

      // 商品图片：直接读取数据库网络地址
      Image(item.cover_url)
        .width('100%')
        .aspectRatio(16 / 9)
        .objectFit(ImageFit.Contain)
        .backgroundColor('#FFFFFF')
        .borderRadius(10)

      // 商品名称
      Text(item.title)
        .fontSize(13)
        .fontWeight(FontWeight.Medium)
        .fontColor('#26384B')
        .maxLines(2)
        .width('100%')

      // 商品标签和浏览量
      Row() {
        if (item.tag !== '') {
          Text(item.tag)
            .fontSize(10)
            .fontColor('#D18B35')
            .backgroundColor('#FFF3DF')
            .padding({
              left: 7,
              right: 7,
              top: 3,
              bottom: 3
            })
            .borderRadius(5)
        }

        Blank()

        Text(item.view_count + '浏览')
          .fontSize(10)
          .fontColor('#9AA5AF')
      }
      .width('100%')

      // 商品价格
      Text('¥' + item.price)
        .fontSize(17)
        .fontWeight(FontWeight.Bold)
        .fontColor('#C94C35')
        .width('100%')

    }
    .width('100%')
    .padding(10)
    .backgroundColor('#FFFFFF')
    .borderRadius(14)
    .onClick(() => {
      HMRouterMgr.push({
        navigationId: 'mainNavId',
        pageUrl: 'GoodsDetailPage',
        param: { goodsId: item.id }
      })
    })
  }
}
