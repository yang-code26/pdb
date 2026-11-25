import { HMRouter, HMRouterMgr } from '@hadss/hmrouter'
import { fetchPostList, coverImage, CHANNEL_NAME, PostListVO } from '@pdb/community'
import { HomeStyle } from '../views/shouye_xfy_style'

// 本校页 /post/list 数据映射后的首页动态卡片模型
interface DynamicItem {
  id: string
  image: Resource
  title: string
  desc: string
  author: string
}

interface DetailParam {
  postId: string
}

// [HMRouter] 首页「更多动态」：复用本校页的帖子列表接口与数据结构
@HMRouter({ pageUrl: 'MoreDynamic' })
@ComponentV2
export struct MoreDynamic {
  // 沉浸式全屏顶部安全区，统一从 EntryAbility 读取
  @Local topSafeHeight: number = AppStorage.get<number>('topSafeHeight') ?? 0
  @Local list: DynamicItem[] = []
  @Local loading: boolean = true
  @Local errorMsg: string = ''

  aboutToAppear(): void {
    this.loadPosts()
  }

  /** 复用社区模块导出的 fetchPostList，保持与本校页同一条数据链路 */
  async loadPosts(): Promise<void> {
    this.loading = true
    this.errorMsg = ''
    const res = await fetchPostList()
    if (res.code === 0) {
      this.list = res.data.map((vo: PostListVO): DynamicItem => {
        const channel: string = vo.channel >= 1 && vo.channel <= 5 ? CHANNEL_NAME[vo.channel] : '动态'
        return {
          id: vo.id.toString(),
          image: coverImage(vo.coverUrl, vo.id),
          title: vo.content.length > 36 ? vo.content.slice(0, 36) + '…' : vo.content,
          desc: `${channel} · ${vo.viewCount}浏览 · ${vo.likeCount}赞`,
          author: vo.authorName
        }
      })
    } else {
      this.list = []
      this.errorMsg = res.msg || '动态加载失败'
    }
    this.loading = false
  }

  goDetail(item: DynamicItem): void {
    const param: DetailParam = { postId: item.id }
    HMRouterMgr.push({
      navigationId: 'mainNavId',
      pageUrl: 'DetailsPage',
      param: param
    })
  }

  @Builder
  DynamicCard(item: DynamicItem) {
    Column({ space: 7 }) {
      Image(item.image)
        .width('100%')
        .height(90)
        .objectFit(ImageFit.Cover)
        .borderRadius(HomeStyle.smallRadius)

      Text(item.title)
        .fontSize(12)
        .fontWeight(FontWeight.Medium)
        .fontColor(HomeStyle.title)
        .maxLines(1)

      Text(item.desc)
        .fontSize(10)
        .fontColor(HomeStyle.secondary)
        .maxLines(1)

      Text(item.author)
        .fontSize(9)
        .fontColor(HomeStyle.muted)
        .maxLines(1)
    }
    .width('100%')
    .padding(8)
    .backgroundColor(HomeStyle.white)
    .borderRadius(HomeStyle.cardRadius)
    .border({ width: 1, color: HomeStyle.border })
    .onClick(() => {
      this.goDetail(item)
    })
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

        Text('更多动态')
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
          Text('正在加载动态...')
            .fontSize(13)
            .fontColor(HomeStyle.secondary)
            .margin({ top: 10 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.errorMsg !== '') {
        Column() {
          Text('动态加载失败')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor(HomeStyle.title)
          Text(this.errorMsg)
            .fontSize(12)
            .fontColor(HomeStyle.secondary)
            .margin({ top: 8 })
            .textAlign(TextAlign.Center)
          Button('重试')
            .onClick(() => {
              this.loadPosts()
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
      } else if (this.list.length === 0) {
        Column() {
          Text('暂无动态')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor(HomeStyle.title)
          Text('还没有人发布动态，快来发第一条吧')
            .fontSize(12)
            .fontColor(HomeStyle.secondary)
            .margin({ top: 8 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column() {
            WaterFlow() {
              ForEach(this.list, (item: DynamicItem) => {
                FlowItem() {
                  this.DynamicCard(item)
                }
                .width('100%')
              }, (item: DynamicItem) => item.id)
            }
            .columnsTemplate('1fr 1fr')
            .columnsGap(12)
            .rowsGap(12)
            .width('100%')
            .padding({ bottom: 16 })
          }
          .width('100%')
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
