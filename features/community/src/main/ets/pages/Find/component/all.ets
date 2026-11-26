import { HMRouterMgr } from '@hadss/hmrouter'
import { http } from '@kit.NetworkKit'
import { promptAction } from '@kit.ArkUI'

const BASE_URL: string = 'http://10.0.2.2:8888'

export const CHANNEL_NAME: string[] = ['', '跑步日记', '约跑搭子', '装备', '求助', '其他']

// 频道标签：channel = 0 表示不带筛选，拉全部
interface ChannelTab {
  name: string
  channel: number
}

const CHANNEL_TABS: ChannelTab[] = [
  { name: '全部', channel: 0 },
  { name: '跑步日记', channel: 1 },
  { name: '约跑搭子', channel: 2 },
  { name: '装备', channel: 3 },
  { name: '求助', channel: 4 },
  { name: '其他', channel: 5 }
]

interface DetailParam {
  postId: string
}

// 后端 /post/list 返回结构：{ code, msg, data: PostVO[], total, hasMore }
export interface PostListVO {
  id: number
  studentId: number
  authorName: string
  avatar: string
  channel: number
  content: string
  coverUrl: string
  likeCount: number
  commentCount: number
  viewCount: number
  createTime: string
}

export interface PostListResp {
  code: number
  msg: string
  data: PostListVO[]
  total?: number
  hasMore?: boolean
}

const FALLBACK_NAMES: string[] = [
  'campus_dusk.jpg', 'field_aerial.jpg',
  'library.jpg', 'stand_blue.jpg', 'track_indoor.jpg'
]

// 封面真实宽高比（width / height），供 Image.aspectRatio 使用：
// 列宽固定时高度按比例自动算出，不同图片自然形成瀑布流错落效果
const COVER_ASPECTS: Record<string, number> = {
  'campus_dusk.jpg': 0.941,
  'campus_walk.jpg': 1.501,
  'field_aerial.jpg': 1.333,
  'field_night.jpg': 1.302,
  'gear_sneakers.jpg': 1.606,
  'hero_run_shadow.jpg': 1.501,
  'library.jpg': 1.333,
  'stadium_night.jpg': 1.333,
  'stand_blue.jpg': 0.667,
  'track_indoor.jpg': 1.333,
  'track_outdoor.jpg': 1.333
}

function coverName(coverUrl: string, postId: number): string {
  if (coverUrl.length === 0) {
    return FALLBACK_NAMES[postId % FALLBACK_NAMES.length]
  }
  const parts: string[] = coverUrl.split('/')
  const fileName: string = parts[parts.length - 1]
  return fileName.length > 0 ? fileName : FALLBACK_NAMES[postId % FALLBACK_NAMES.length]
}

// 封面图按文件名映射到本地 rawfile（数据库存的是素材相对路径）
export function coverImage(coverUrl: string, postId: number): Resource {
  return $rawfile(coverName(coverUrl, postId))
}

// 封面宽高比：驱动瀑布流卡片高度自适应
function coverAspect(coverUrl: string, postId: number): number {
  return COVER_ASPECTS[coverName(coverUrl, postId)] ?? 1.333
}

/**
 * 帖子列表（发现页瀑布流 + 首页「更多动态」共用）。
 * channel > 0 时按频道筛选：1跑步日记 2约跑搭子 3装备 4求助 5其他。
 * 失败时统一返回 code=-1，调用方据此展示错误态。
 */
export async function fetchPostList(page: number = 1, pageSize: number = 50,
  channel: number = 0): Promise<PostListResp> {
  const client = http.createHttp()
  try {
    let url: string = BASE_URL + '/post/list?page=' + page + '&pageSize=' + pageSize
    if (channel > 0) {
      url += '&channel=' + channel
    }
    const response = await client.request(url, {
      method: http.RequestMethod.GET,
      expectDataType: http.HttpDataType.STRING,
      connectTimeout: 6000,
      readTimeout: 10000
    })
    const res = JSON.parse(response.result as string) as PostListResp
    return res
  } catch (err) {
    console.error('[post] fetch list failed: ' + JSON.stringify(err))
    return { code: -1, msg: '网络异常，请检查网络或后端服务', data: [], hasMore: false }
  } finally {
    client.destroy()
  }
}

@ComponentV2
export default struct all {
  @Local cards: CardItem[] = []
  @Local activeIndex: number = 0
  @Local firstLoading: boolean = true     // 首屏 / 切频道加载（只在无数据时显示骨架）
  @Local refreshing: boolean = false      // 下拉刷新中
  @Local loadingMore: boolean = false     // 上拉加载中
  @Local hasMore: boolean = true          // 后端是否还有下一页
  @Local errorMsg: string = ''            // 首屏错误：整页错误态
  @Local moreError: boolean = false       // 翻页错误：底部重试条
  @Local pressedId: string = ''           // 卡片按压反馈

  private page: number = 1
  private readonly pageSize: number = 8
  private requestToken: number = 0        // 请求代次：切频道/刷新时作废旧回包
  private currentChannel: number = 0
  private silentRefreshing: boolean = false
  private visibleOnce: boolean = false
  private lastVisibleAt: number = 0

  aboutToAppear(): void {
    this.loadFirstPage()
  }

  private toast(msg: string): void {
    try {
      promptAction.showToast({ message: msg })
    } catch (err) {
      console.error('[post] toast failed: ' + JSON.stringify(err))
    }
  }

  /** 首屏 / 切频道：清空列表并拉第一页 */
  private async loadFirstPage(): Promise<void> {
    const token: number = ++this.requestToken
    this.firstLoading = true
    this.errorMsg = ''
    this.moreError = false
    this.loadingMore = false
    this.hasMore = true
    this.page = 1
    this.cards = []

    const res: PostListResp = await fetchPostList(1, this.pageSize, this.currentChannel)
    if (token !== this.requestToken) {
      return
    }
    this.firstLoading = false
    if (res.code !== 0) {
      this.errorMsg = res.msg.length > 0 ? res.msg : '加载失败，请稍后重试'
      return
    }
    this.cards = res.data.map((vo: PostListVO): CardItem => this.toCardItem(vo))
    // 后端没给 hasMore 时（老接口）按"本页是否装满"兜底
    this.hasMore = res.hasMore === undefined ? res.data.length >= this.pageSize : res.hasMore
    this.page = 2
  }

  /** 下拉刷新：保留旧数据，成功后整体替换；失败只提示，不清空 */
  private async refreshList(): Promise<void> {
    const token: number = ++this.requestToken
    this.errorMsg = ''
    this.moreError = false

    const res: PostListResp = await fetchPostList(1, this.pageSize, this.currentChannel)
    if (token !== this.requestToken) {
      this.refreshing = false
      return
    }
    this.refreshing = false
    if (res.code !== 0) {
      if (this.cards.length === 0) {
        this.errorMsg = res.msg.length > 0 ? res.msg : '加载失败，请稍后重试'
      } else {
        this.toast('刷新失败，请检查后端服务')
      }
      return
    }
    this.cards = res.data.map((vo: PostListVO): CardItem => this.toCardItem(vo))
    this.hasMore = res.hasMore === undefined ? res.data.length >= this.pageSize : res.hasMore
    this.page = 2
    this.firstLoading = false
  }

  /** 上拉加载下一页：真实分页，不再循环复用旧数据 */
  private async loadMore(): Promise<void> {
    if (this.loadingMore || this.firstLoading || this.refreshing || !this.hasMore) {
      return
    }
    this.loadingMore = true
    this.moreError = false
    const token: number = this.requestToken
    const nextPage: number = this.page

    const res: PostListResp = await fetchPostList(nextPage, this.pageSize, this.currentChannel)
    if (token !== this.requestToken) {
      this.loadingMore = false
      return
    }
    this.loadingMore = false
    if (res.code !== 0) {
      this.moreError = true
      return
    }
    const more: CardItem[] = res.data.map((vo: PostListVO): CardItem => this.toCardItem(vo))
    this.cards = this.cards.concat(more)
    this.hasMore = res.hasMore === undefined ? res.data.length >= this.pageSize : res.hasMore
    this.page = nextPage + 1
  }

  /** 从发帖页返回 / 切回该 Tab 时静默刷新，保证新帖可见 */
  private async refreshSilently(): Promise<void> {
    if (this.refreshing || this.loadingMore || this.silentRefreshing) {
      return
    }
    this.silentRefreshing = true
    const token: number = this.requestToken
    const res: PostListResp = await fetchPostList(1, this.pageSize, this.currentChannel)
    this.silentRefreshing = false
    if (token !== this.requestToken || res.code !== 0) {
      return
    }
    this.cards = res.data.map((vo: PostListVO): CardItem => this.toCardItem(vo))
    this.hasMore = res.hasMore === undefined ? res.data.length >= this.pageSize : res.hasMore
    this.page = 2
  }

  private handleVisible(isVisible: boolean, ratio: number): void {
    if (!isVisible || ratio < 1.0) {
      return
    }
    if (!this.visibleOnce) {
      this.visibleOnce = true
      return
    }
    const now: number = Date.now()
    if (now - this.lastVisibleAt < 2000) {
      return   // 防止可见性抖动触发连续请求
    }
    this.lastVisibleAt = now
    this.refreshSilently()
  }

  private switchChannel(index: number): void {
    if (index === this.activeIndex) {
      return
    }
    this.activeIndex = index
    this.currentChannel = CHANNEL_TABS[index].channel
    this.loadFirstPage()
  }

  private toCardItem(vo: PostListVO): CardItem {
    const channel: string = vo.channel >= 1 && vo.channel <= 5 ? CHANNEL_NAME[vo.channel] : '动态'
    return {
      id: vo.id.toString(),
      postId: vo.id.toString(),
      img: coverImage(vo.coverUrl, vo.id),
      aspect: coverAspect(vo.coverUrl, vo.id),
      title: vo.content,
      channelName: channel,
      author: vo.authorName,
      avatarText: vo.authorName.length > 0 ? vo.authorName.substring(0, 1) : '跑',
      views: vo.viewCount,
      like: vo.likeCount,
      msg: vo.commentCount
    }
  }

  private goDetail(item: CardItem): void {
    const param: DetailParam = { postId: item.postId }
    HMRouterMgr.push({
      navigationId: 'mainNavId',
      pageUrl: 'DetailsPage',
      param: param
    })
  }

  @Builder
  ChannelBar(): void {
    Scroll() {
      Row({ space: 7 }) {
        ForEach(CHANNEL_TABS, (tab: ChannelTab, index: number) => {
          Text(tab.name)
            .fontSize(13)
            .fontWeight(this.activeIndex === index ? FontWeight.Medium : FontWeight.Normal)
            .fontColor(this.activeIndex === index ? Color.White : '#4A5565')
            .backgroundColor(this.activeIndex === index ? '#12213A' : '#F1F3F6')
            .borderRadius(16)
            .padding({ left: 13, right: 13, top: 7, bottom: 7 })
            .onClick(() => this.switchChannel(index))
        }, (tab: ChannelTab) => tab.channel.toString())
      }
      .padding({ left: 12, right: 12, top: 8, bottom: 8 })
    }
    .width('100%')
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
  }

  @Builder
  CardView(item: CardItem): void {
    Column() {
      Stack({ alignContent: Alignment.TopStart }) {
        Image(item.img)
          .width('100%')
          .aspectRatio(item.aspect)
          .objectFit(ImageFit.Cover)
          .backgroundColor('#EDEFF2')
          .borderRadius({ topLeft: 14, topRight: 14 })

        Text(item.channelName)
          .fontSize(10)
          .fontColor(Color.White)
          .backgroundColor('#9912213A')
          .borderRadius(8)
          .padding({ left: 7, right: 7, top: 3, bottom: 3 })
          .margin({ left: 8, top: 8 })
      }
      .width('100%')

      Column({ space: 7 }) {
        Text(item.title)
          .width('100%')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#1B2430')
          .lineHeight(20)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Row({ space: 6 }) {
          Text(item.avatarText)
            .width(18)
            .height(18)
            .borderRadius(9)
            .backgroundColor('#E7ECF3')
            .fontColor('#5A76A3')
            .fontSize(10)
            .textAlign(TextAlign.Center)

          Text(item.author)
            .fontSize(11)
            .fontColor('#8A94A0')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)
        }
        .width('100%')

        Row({ space: 12 }) {
          Row({ space: 3 }) {
            Image($r('app.media.ic_heart')).width(13).height(13)
            Text(item.like.toString()).fontSize(11).fontColor('#8A94A0')
          }

          Row({ space: 3 }) {
            Image($r('app.media.ic_comment')).width(13).height(13)
            Text(item.msg.toString()).fontSize(11).fontColor('#8A94A0')
          }

          Blank()

          Row({ space: 3 }) {
            Image($r('app.media.ic_eye')).width(13).height(13)
            Text(item.views.toString()).fontSize(11).fontColor('#A6AEB8')
          }
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 10, right: 10, top: 9, bottom: 10 })
    }
    .width('100%')
    .backgroundColor(Color.White)
    .borderRadius(14)
    .shadow({ radius: 10, color: '#0F1B2A14', offsetX: 0, offsetY: 3 })
    .scale({
      x: this.pressedId === item.id ? 0.97 : 1,
      y: this.pressedId === item.id ? 0.97 : 1
    })
    .animation({ duration: 120, curve: Curve.EaseOut })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.pressedId = item.id
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.pressedId = ''
      }
    })
    .onClick(() => this.goDetail(item))
  }

  @Builder
  LoadingView(): void {
    Column({ space: 10 }) {
      LoadingProgress().width(32).height(32).color('#12213A')
      Text('正在加载…').fontSize(13).fontColor('#8A94A0')
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  EmptyView(): void {
    Column({ space: 8 }) {
      Image($r('app.media.ic_empty')).width(64).height(64).opacity(0.8)
      Text('这个频道还没有帖子').fontSize(15).fontColor('#4A5565')
      Text('点右下角「发帖」，来发第一条').fontSize(12).fontColor('#9AA6AF')
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  ErrorView(): void {
    Column({ space: 8 }) {
      Image($r('app.media.ic_empty')).width(64).height(64).opacity(0.8)
      Text('内容加载不出来').fontSize(15).fontColor('#B23A2E')
      Text(this.errorMsg).fontSize(12).fontColor('#9AA6AF').textAlign(TextAlign.Center).padding({ left: 32, right: 32 })
      Button('重新加载')
        .height(34)
        .fontSize(13)
        .fontColor(Color.White)
        .backgroundColor('#12213A')
        .borderRadius(17)
        .padding({ left: 20, right: 20 })
        .margin({ top: 6 })
        .onClick(() => this.loadFirstPage())
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  Footer(): void {
    Row({ space: 6 }) {
      if (this.loadingMore) {
        LoadingProgress().width(15).height(15).color('#9AA6AF')
        Text('加载中…').fontSize(12).fontColor('#9AA6AF')
      } else if (this.moreError) {
        Text('加载失败，点击重试').fontSize(12).fontColor('#B4472E')
          .onClick(() => this.loadMore())
      } else if (!this.hasMore) {
        Text('已经到底啦').fontSize(12).fontColor('#B0B8C1')
      } else {
        Text('上拉加载更多').fontSize(12).fontColor('#B0B8C1')
      }
    }
    .width('100%')
    .height(34)
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Column() {
      this.ChannelBar()

      if (this.firstLoading && this.cards.length === 0) {
        this.LoadingView()
      } else if (this.errorMsg.length > 0 && this.cards.length === 0) {
        this.ErrorView()
      } else if (this.cards.length === 0) {
        this.EmptyView()
      } else {
        Refresh({ refreshing: this.refreshing }) {
          WaterFlow({ footer: this.Footer }) {
            ForEach(this.cards, (item: CardItem) => {
              FlowItem() {
                this.CardView(item)
              }
            }, (item: CardItem) => item.id)
          }
          .columnsTemplate('1fr 1fr')
          .columnsGap(10)
          .rowsGap(10)
          // 底部只留一点呼吸位：之前留 78vp 是给悬浮发帖按钮让位，
          // 结果列表滑到底会多出一大块空白，这里收掉，发帖按钮仍浮在页面右下
          .padding({ left: 12, right: 12, top: 2, bottom: 8 })
          .scrollBar(BarState.Off)
          .edgeEffect(EdgeEffect.Spring)
          .onReachEnd(() => {
            if (this.cards.length > 0) {
              this.loadMore()
            }
          })
        }
        .onRefreshing(() => {
          this.refreshing = true
          this.refreshList()
        })
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F4F5F7')
    .onVisibleAreaChange([0.0, 1.0], (isVisible: boolean, currentRatio: number) => {
      this.handleVisible(isVisible, currentRatio)
    })
  }
}

interface CardItem {
  id: string
  postId: string
  img: Resource
  aspect: number
  title: string
  channelName: string
  author: string
  avatarText: string
  views: number
  like: number
  msg: number
}
