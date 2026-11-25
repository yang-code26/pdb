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
export async function fetchPostList(): Promise<PostListResp> {
  const client = http.createHttp()
  try {
    const response = await client.request(BASE_URL + '/post/list', {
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

  aboutToAppear(): void {
    this.loadPosts()
  }

  // 从后端 MySQL 查询帖子列表，失败时保留空列表（可按需加兜底数据）
  async loadPosts(): Promise<void> {
    const res: PostListResp = await fetchPostList()
    if (res.code === 0) {
      const list: CardItem[] = res.data.map((vo: PostListVO): CardItem => {
        const channel: string = vo.channel >= 1 && vo.channel <= 5 ? CHANNEL_NAME[vo.channel] : '动态'
        const item: CardItem = {
          id: vo.id.toString(),
          img: coverImage(vo.coverUrl, vo.id),
          title: vo.content,
          sub: vo.authorName + '·' + channel + '·' + vo.viewCount + '浏览',
          like: vo.likeCount,
          msg: vo.commentCount
        }
        return item
      })
      this.cardList = list
    }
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
          })
        }
        .columnsTemplate('1fr 1fr')
        .columnsGap(12)
        .rowsGap(12)
        .padding(12)
      }
    }
    .backgroundColor('#f4f4f4')
    .width('100%')
    .height('100%')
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
