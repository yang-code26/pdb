import { HMRouterMgr } from '@hadss/hmrouter'
import { http } from '@kit.NetworkKit'

const BASE_URL: string = 'http://10.0.2.2:8888'
export const CHANNEL_NAME: string[] = ['', '跑步日记', '约跑搭子', '装备', '求助', '其他']

interface DetailParam {
  postId: string
}

// 后端 /post/list 返回结构：{ code, msg, data: PostVO[] }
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

// 纯文字帖无封面时的兜底图，按帖子 id 轮换，避免多条帖子撞同一张
const FALLBACK_COVERS: Resource[] = [
  $rawfile('campus_dusk.jpg'), $rawfile('field_aerial.jpg'),
  $rawfile('library.jpg'), $rawfile('stand_blue.jpg'), $rawfile('track_indoor.jpg')
]

// 封面图按文件名映射到本地 rawfile（数据库存的是素材相对路径）
export function coverImage(coverUrl: string, postId: number): Resource {
  if (coverUrl.length === 0) {
    return FALLBACK_COVERS[postId % FALLBACK_COVERS.length]
  }
  const parts: string[] = coverUrl.split('/')
  const fileName: string = parts[parts.length - 1]
  return fileName.length > 0 ? $rawfile(fileName) : FALLBACK_COVERS[postId % FALLBACK_COVERS.length]
}

/** 复用给首页「更多动态」：统一走后端 /post/list，失败返回带 msg 的错误响应 */
export async function fetchPostList(page: number = 1, pageSize: number = 50): Promise<PostListResp> {
  const client = http.createHttp()
  try {
    const url = BASE_URL + '/post/list?page=' + page + '&pageSize=' + pageSize
    const response = await client.request(url, {
      method: http.RequestMethod.GET,
      expectDataType: http.HttpDataType.STRING,
      connectTimeout: 10000,
      readTimeout: 10000
    })
    const res = JSON.parse(response.result as string) as PostListResp
    return res
  } catch (err) {
    console.error('[post] fetch list failed: ' + JSON.stringify(err))
    return { code: -1, msg: '网络异常，请检查网络或后端服务', data: [] }
  } finally {
    client.destroy()
  }
}

@ComponentV2
export default struct all{
  @Local cardList: CardItem[] = []
  @Local page: number = 1
  // 每页 4 条：当前演示数据较少，也能完整验证首屏 + 上拉下一页 + 无更多状态
  @Local pageSize: number = 4
  @Local loading: boolean = false
  @Local hasMore: boolean = true
  @Local loadFailed: boolean = false
  @Local ready: boolean = false

  aboutToAppear(): void {
    this.loadPosts()
  }

  /** 首次加载：清空旧数据并回到第一页；首屏完成前不响应底部事件 */
  async loadPosts(): Promise<void> {
    if (this.loading) {
      return
    }
    this.ready = false
    this.page = 1
    this.cardList = []
    this.hasMore = true
    this.loadFailed = false
    await this.fetchPage()
    this.ready = true
  }

  /** 到达/接近底部加载下一页；未就绪、加载中、无更多时跳过，避免重复触发 */
  async loadMore(): Promise<void> {
    if (!this.ready || this.loading || !this.hasMore) {
      return
    }
    await this.fetchPage()
  }

  /** 拉取当前页并追加；hasMore 优先采用后端返回值，兼容旧接口时按满页判断 */
  private async fetchPage(): Promise<void> {
    this.loading = true
    this.loadFailed = false
    const res: PostListResp = await fetchPostList(this.page, this.pageSize)
    if (res.code === 0) {
      const existingIds: Set<string> = new Set<string>(this.cardList.map((item: CardItem): string => item.id))
      const additions: CardItem[] = []
      res.data.forEach((vo: PostListVO) => {
        const id: string = vo.id.toString()
        if (existingIds.has(id)) {
          return
        }
        existingIds.add(id)
        const channel: string = vo.channel >= 1 && vo.channel <= 5 ? CHANNEL_NAME[vo.channel] : '动态'
        additions.push({
          id: id,
          img: coverImage(vo.coverUrl, vo.id),
          title: vo.content,
          sub: vo.authorName + '·' + channel + '·' + vo.viewCount + '浏览',
          like: vo.likeCount,
          msg: vo.commentCount
        })
      })
      this.cardList = this.cardList.concat(additions)
      const backendHasMore: boolean = typeof res.hasMore === 'boolean'
        ? res.hasMore
        : res.data.length >= this.pageSize
      // 后端说还有更多但本页为空时，也要结束，避免空转
      this.hasMore = backendHasMore && res.data.length > 0
      if (this.hasMore) {
        this.page += 1
      }
    } else {
      this.loadFailed = true
    }
    this.loading = false
  }

  // 点击瀑布流卡片 → 跳转帖子详情页（navigationId 与 MainPage 的 HMNavigation 对应）
  goDetail(item: CardItem): void {
    const param: DetailParam = { postId: item.id }
    HMRouterMgr.push({
      navigationId: 'mainNavId',
      pageUrl: 'DetailsPage',
      param: param
    })
  }

  build() {
    Scroll() {
      Column(){
        WaterFlow() {
          ForEach(this.cardList, (item: CardItem) => {
            FlowItem() {
              Column() {
                Image(item.img)
                  .width('100%')
                  .objectFit(ImageFit.Cover)
                  .borderRadius(12)
                Text(item.title)
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .margin({top:8, bottom:4})
                Text(item.sub)
                  .fontSize(13)
                  .fontColor('#666666')
                Row() {
                  if(item.like) {
                    Row() {
                      Text(item.like.toString()).fontSize(12).margin({left:2})
                    }
                  }
                  if(item.msg) {
                    Row(){
                      Text(item.msg.toString()).fontSize(12).margin({left:2})
                    }.margin({left:12})
                  }
                }
                .margin({top:6})
              }
              .width('100%')
              .padding(10)
              .backgroundColor(Color.White)
              .borderRadius(16)
              .onClick(() => this.goDetail(item))
            }
          }, (item: CardItem): string => item.id)
        }
        .columnsTemplate('1fr 1fr')
        .columnsGap(12)
        .rowsGap(12)
        .padding(12)

        Column() {
          if (this.loading) {
            Text('加载中...')
              .fontSize(12)
              .fontColor('#A6B0B8')
          } else if (this.loadFailed) {
            Text('加载失败，点击重试')
              .fontSize(12)
              .fontColor('#B23A2E')
              .onClick(() => { this.loadMore() })
          } else if (this.hasMore) {
            Text('上拉加载更多')
              .fontSize(12)
              .fontColor('#A6B0B8')
          } else if (this.cardList.length === 0) {
            Text('暂无内容')
              .fontSize(12)
              .fontColor('#B9C2C8')
          } else {
            Text('— 没有更多了 —')
              .fontSize(12)
              .fontColor('#B9C2C8')
          }
        }
        .width('100%')
        .height(44)
        .justifyContent(FlexAlign.Center)
      }
    }
    .backgroundColor('#f4f4f4')
    .width('100%')
    .height('100%')
    .onReachEnd(() => {
      this.loadMore()
    })
  }
}

interface CardItem {
  id: string;
  img: Resource;
  title:string;
  sub:string;
  like?:number;
  msg?:number;
}
