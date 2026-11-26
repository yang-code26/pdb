import { promptAction, KeyboardAvoidMode, window } from '@kit.ArkUI'
import { common } from '@kit.AbilityKit'
import { http } from '@kit.NetworkKit'
import { HMRouter, HMRouterMgr } from '@hadss/hmrouter'
import { PreferencesUtil } from '@pura/harmony-utils'

const BASE_URL: string = 'http://10.0.2.2:8888'
const CHANNEL_NAME: string[] = ['', '跑步日记', '约跑搭子', '装备', '求助', '其他']

interface DetailRouteParam {
  postId: string
}

interface ApiResponse<T> {
  code: number
  msg: string
  data: T
}

interface PostVO {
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

interface CommentVO {
  id: number
  postId: number
  studentId: number
  authorName: string
  avatar: string
  content: string
  parentId: number
  createTime: string
}

interface InteractionVO {
  liked: boolean
  favorited: boolean
  likeCount: number
  favoriteCount: number
}

interface InteractionResult {
  active: boolean
  count: number
}

interface LikeBody {
  postId: string
  liked: boolean
}

interface FavoriteBody {
  postId: string
  favorited: boolean
}

interface CommentBody {
  postId: string
  content: string
}

interface PostDTO {
  id: string
  authorId: string
  authorName: string
  avatarText: string
  channelName: string
  content: string
  cover: ResourceStr | null
  time: string
  viewCount: number
  likeCount: number
  commentCount: number
  favoriteCount: number
  isLiked: boolean
  isFavorited: boolean
}

interface CommentDTO {
  id: string
  avatarText: string
  name: string
  time: string
  content: string
}

// 返回列表时带回最新互动数据（列表可据此局部更新，暂不强制使用）
interface DetailBackData {
  postId: string
  likeCount: number
  commentCount: number
  isLiked: boolean
  isFavorited: boolean
}

function displayTime(raw: string): string {
  if (raw.length < 16) {
    return raw
  }
  return raw.substring(5, 10).replace('-', '/') + ' ' + raw.substring(11, 16)
}

function coverOf(coverUrl: string): ResourceStr | null {
  if (coverUrl.length === 0) {
    return null
  }
  const parts: string[] = coverUrl.split('/')
  const fileName: string = parts[parts.length - 1]
  return fileName.length > 0 ? $rawfile(fileName) : null
}

function toPostDTO(vo: PostVO): PostDTO {
  const channelName: string = vo.channel >= 1 && vo.channel <= 5 ? CHANNEL_NAME[vo.channel] : '动态'
  const dto: PostDTO = {
    id: vo.id.toString(),
    authorId: vo.studentId.toString(),
    authorName: vo.authorName.length > 0 ? vo.authorName : ('跑友' + vo.studentId),
    avatarText: vo.authorName.length > 0 ? vo.authorName.substring(0, 1) : '跑',
    channelName: channelName,
    content: vo.content,
    cover: coverOf(vo.coverUrl),
    time: displayTime(vo.createTime),
    viewCount: vo.viewCount,
    likeCount: vo.likeCount,
    commentCount: vo.commentCount,
    favoriteCount: 0,
    isLiked: false,
    isFavorited: false
  }
  return dto
}

function toCommentDTO(vo: CommentVO): CommentDTO {
  const dto: CommentDTO = {
    id: vo.id.toString(),
    avatarText: vo.authorName.length > 0 ? vo.authorName.substring(0, 1) : '友',
    name: vo.authorName,
    time: displayTime(vo.createTime),
    content: vo.content
  }
  return dto
}

class ApiClient {
  private static token(): string {
    try {
      return PreferencesUtil.getSync('token', '') as string
    } catch (err) {
      return ''
    }
  }

  private static headers(): Record<string, string> {
    const header: Record<string, string> = {
      'Content-Type': 'application/json',
      'authorization': ApiClient.token()
    }
    return header
  }

  static async get<T>(path: string, query: string): Promise<T> {
    const client = http.createHttp()
    try {
      const response = await client.request(BASE_URL + path + query, {
        method: http.RequestMethod.GET,
        header: ApiClient.headers(),
        expectDataType: http.HttpDataType.STRING,
        connectTimeout: 6000,
        readTimeout: 10000
      })
      return JSON.parse(response.result as string) as T
    } finally {
      client.destroy()
    }
  }

  static async post<T>(path: string, body: object): Promise<T> {
    const client = http.createHttp()
    try {
      const response = await client.request(BASE_URL + path, {
        method: http.RequestMethod.POST,
        header: ApiClient.headers(),
        extraData: body,
        expectDataType: http.HttpDataType.STRING,
        connectTimeout: 6000,
        readTimeout: 10000
      })
      return JSON.parse(response.result as string) as T
    } finally {
      client.destroy()
    }
  }
}

class PostRepository {
  static async fetchPost(postId: string): Promise<PostDTO> {
    const res = await ApiClient.get<ApiResponse<PostVO>>('/post/detail', '?id=' + encodeURIComponent(postId))
    if (res.code !== 0 || !res.data) {
      throw new Error(res.msg.length > 0 ? res.msg : '帖子不存在或已删除')
    }
    return toPostDTO(res.data)
  }

  static async fetchComments(postId: string): Promise<CommentDTO[]> {
    const res = await ApiClient.get<ApiResponse<CommentVO[]>>('/post/comments',
      '?postId=' + encodeURIComponent(postId))
    if (res.code !== 0) {
      throw new Error(res.msg.length > 0 ? res.msg : '评论加载失败')
    }
    return res.data.map((vo: CommentVO): CommentDTO => toCommentDTO(vo))
  }

  static async fetchInteraction(postId: string): Promise<InteractionVO> {
    const res = await ApiClient.get<ApiResponse<InteractionVO>>('/post/interaction',
      '?postId=' + encodeURIComponent(postId))
    if (res.code !== 0 || !res.data) {
      throw new Error(res.msg.length > 0 ? res.msg : '互动状态加载失败')
    }
    return res.data
  }

  static async setLike(postId: string, liked: boolean): Promise<InteractionResult> {
    const body: LikeBody = { postId: postId, liked: liked }
    const res = await ApiClient.post<ApiResponse<InteractionResult>>('/post/like', body)
    if (res.code !== 0 || !res.data) {
      throw new Error(res.msg.length > 0 ? res.msg : '点赞失败')
    }
    return res.data
  }

  static async setFavorite(postId: string, favorited: boolean): Promise<InteractionResult> {
    const body: FavoriteBody = { postId: postId, favorited: favorited }
    const res = await ApiClient.post<ApiResponse<InteractionResult>>('/post/favorite', body)
    if (res.code !== 0 || !res.data) {
      throw new Error(res.msg.length > 0 ? res.msg : '收藏失败')
    }
    return res.data
  }

  static async addComment(postId: string, content: string): Promise<CommentDTO> {
    const body: CommentBody = { postId: postId, content: content }
    const res = await ApiClient.post<ApiResponse<CommentVO>>('/post/comment', body)
    if (res.code !== 0 || !res.data) {
      throw new Error(res.msg.length > 0 ? res.msg : '评论失败')
    }
    return toCommentDTO(res.data)
  }
}

@HMRouter({ pageUrl: 'DetailsPage' })
@ComponentV2
export struct DetailsPage {
  // 兼容两种传参：HMRouter 的 param 与直接构造时传入的 @Param
  @Param postId: string = ''
  @Local resolvedId: string = ''
  @Local post: PostDTO | null = null
  @Local comments: CommentDTO[] = []
  @Local loading: boolean = true
  @Local commentsLoading: boolean = true
  @Local errorMsg: string = ''

  @Local isFollowed: boolean = false
  @Local inputText: string = ''
  @Local posting: boolean = false
  @Local isInputFocused: boolean = false
  @Local likeBusy: boolean = false
  @Local favBusy: boolean = false
  @Local previewVisible: boolean = false
  @Local topSafe: number = 0

  private scroller: Scroller = new Scroller()
  private retryTimer: number = -1

  aboutToAppear(): void {
    this.topSafe = this.readSafeTop()
    this.syncSafeTop()
    this.getUIContext().setKeyboardAvoidMode(KeyboardAvoidMode.RESIZE)

    const id: string = this.resolveId()
    if (id.length > 0) {
      this.loadAll()
      return
    }
    // 路由参数偶尔会晚一帧就绪，这里补一次；仍取不到才报错，避免白屏
    this.retryTimer = setTimeout(() => {
      if (this.resolveId().length > 0) {
        this.loadAll()
      } else {
        this.loading = false
        this.commentsLoading = false
        this.errorMsg = '没有拿到帖子信息，请返回列表重新进入'
      }
    }, 200)
  }

  aboutToDisappear(): void {
    if (this.retryTimer !== -1) {
      clearTimeout(this.retryTimer)
      this.retryTimer = -1
    }
  }

  private resolveId(): string {
    if (this.resolvedId.length > 0) {
      return this.resolvedId
    }
    if (this.postId.length > 0) {
      this.resolvedId = this.postId
      return this.resolvedId
    }
    try {
      const param = HMRouterMgr.getCurrentParam() as DetailRouteParam | null
      if (param && param.postId) {
        this.resolvedId = param.postId.toString()
      }
    } catch (err) {
      console.error('[PostDetail] read route param failed: ' + JSON.stringify(err))
    }
    return this.resolvedId
  }

  private readSafeTop(): number {
    const stored: number | undefined = AppStorage.get<number>('topSafeHeight')
    return stored !== undefined && stored > 0 ? stored : 0
  }

  // EntryAbility 里已经算过一次；这里再兜一层，保证从预览器/热重启进来也不会被状态栏遮住
  private syncSafeTop(): void {
    try {
      const ctx = this.getUIContext().getHostContext() as common.UIAbilityContext
      window.getLastWindow(ctx).then((win: window.Window) => {
        try {
          const area = win.getWindowAvoidArea(window.AvoidAreaType.TYPE_SYSTEM)
          const height: number = px2vp(area.topRect.height)
          if (height > 0 && height < 100 && this.topSafe === 0) {
            this.topSafe = height
          }
        } catch (err) {
          console.error('[PostDetail] avoid area failed: ' + JSON.stringify(err))
        }
      })
    } catch (err) {
      console.error('[PostDetail] sync safe top failed: ' + JSON.stringify(err))
    }
  }

  private toast(msg: string): void {
    try {
      promptAction.showToast({ message: msg })
    } catch (err) {
      console.error('[PostDetail] toast failed: ' + JSON.stringify(err))
    }
  }

  private async loadAll(): Promise<void> {
    const id: string = this.resolveId()
    this.loading = true
    this.errorMsg = ''
    this.commentsLoading = true
    try {
      const post: PostDTO = await PostRepository.fetchPost(id)
      this.post = post
      this.loading = false
      // 正文先出来，评论与互动状态各自加载，互不阻塞
      this.loadComments(id)
      this.loadInteraction(id)
    } catch (err) {
      const e = err as Error
      this.loading = false
      this.commentsLoading = false
      this.errorMsg = e.message && e.message.length > 0 ? e.message : '内容加载失败'
    }
  }

  private async loadComments(id: string): Promise<void> {
    try {
      const list: CommentDTO[] = await PostRepository.fetchComments(id)
      this.comments = list
    } catch (err) {
      console.error('[PostDetail] comments failed: ' + JSON.stringify(err))
    } finally {
      this.commentsLoading = false
    }
  }

  private async loadInteraction(id: string): Promise<void> {
    try {
      const data: InteractionVO = await PostRepository.fetchInteraction(id)
      const current: PostDTO | null = this.post
      if (!current) {
        return
      }
      this.post = {
        id: current.id,
        authorId: current.authorId,
        authorName: current.authorName,
        avatarText: current.avatarText,
        channelName: current.channelName,
        content: current.content,
        cover: current.cover,
        time: current.time,
        viewCount: current.viewCount,
        likeCount: data.likeCount,
        commentCount: current.commentCount,
        favoriteCount: data.favoriteCount,
        isLiked: data.liked,
        isFavorited: data.favorited
      }
    } catch (err) {
      // 未登录 / 接口异常都只影响按钮回显，不影响正文
      console.error('[PostDetail] interaction failed: ' + JSON.stringify(err))
    }
  }

  private async toggleLike(): Promise<void> {
    const current: PostDTO | null = this.post
    if (!current || this.likeBusy) {
      return
    }
    const next: boolean = !current.isLiked
    this.likeBusy = true
    this.post = {
      id: current.id, authorId: current.authorId, authorName: current.authorName,
      avatarText: current.avatarText, channelName: current.channelName, content: current.content,
      cover: current.cover, time: current.time, viewCount: current.viewCount,
      likeCount: current.likeCount + (next ? 1 : -1), commentCount: current.commentCount,
      favoriteCount: current.favoriteCount, isLiked: next, isFavorited: current.isFavorited
    }
    try {
      const result: InteractionResult = await PostRepository.setLike(current.id, next)
      this.post = {
        id: current.id, authorId: current.authorId, authorName: current.authorName,
        avatarText: current.avatarText, channelName: current.channelName, content: current.content,
        cover: current.cover, time: current.time, viewCount: current.viewCount,
        likeCount: result.count, commentCount: current.commentCount,
        favoriteCount: current.favoriteCount, isLiked: result.active, isFavorited: current.isFavorited
      }
    } catch (err) {
      this.post = current
      this.toast((err as Error).message)
    } finally {
      this.likeBusy = false
    }
  }

  private async toggleFavorite(): Promise<void> {
    const current: PostDTO | null = this.post
    if (!current || this.favBusy) {
      return
    }
    const next: boolean = !current.isFavorited
    this.favBusy = true
    this.post = {
      id: current.id, authorId: current.authorId, authorName: current.authorName,
      avatarText: current.avatarText, channelName: current.channelName, content: current.content,
      cover: current.cover, time: current.time, viewCount: current.viewCount,
      likeCount: current.likeCount, commentCount: current.commentCount,
      favoriteCount: current.favoriteCount + (next ? 1 : -1),
      isLiked: current.isLiked, isFavorited: next
    }
    try {
      const result: InteractionResult = await PostRepository.setFavorite(current.id, next)
      this.post = {
        id: current.id, authorId: current.authorId, authorName: current.authorName,
        avatarText: current.avatarText, channelName: current.channelName, content: current.content,
        cover: current.cover, time: current.time, viewCount: current.viewCount,
        likeCount: current.likeCount, commentCount: current.commentCount,
        favoriteCount: result.count, isLiked: current.isLiked, isFavorited: result.active
      }
      this.toast(result.active ? '已收藏' : '已取消收藏')
    } catch (err) {
      this.post = current
      this.toast((err as Error).message)
    } finally {
      this.favBusy = false
    }
  }

  private async submitComment(): Promise<void> {
    const content: string = this.inputText.trim()
    const current: PostDTO | null = this.post
    if (content.length === 0 || this.posting || !current) {
      return
    }
    this.posting = true
    this.hideKeyboard()
    try {
      const created: CommentDTO = await PostRepository.addComment(current.id, content)
      this.comments = [created].concat(this.comments)
      this.post = {
        id: current.id, authorId: current.authorId, authorName: current.authorName,
        avatarText: current.avatarText, channelName: current.channelName, content: current.content,
        cover: current.cover, time: current.time, viewCount: current.viewCount,
        likeCount: current.likeCount, commentCount: current.commentCount + 1,
        favoriteCount: current.favoriteCount, isLiked: current.isLiked, isFavorited: current.isFavorited
      }
      this.inputText = ''
      this.toast('评论成功')
      setTimeout(() => {
        this.scroller.scrollEdge(Edge.Bottom)
      }, 80)
    } catch (err) {
      this.toast((err as Error).message)
    } finally {
      this.posting = false
    }
  }

  private focusInput(): void {
    this.getUIContext().getFocusController().requestFocus('commentInput')
  }

  private hideKeyboard(): void {
    this.getUIContext().getFocusController().clearFocus()
  }

  private goBack(): void {
    this.hideKeyboard()
    const current: PostDTO | null = this.post
    if (current) {
      const data: DetailBackData = {
        postId: current.id,
        likeCount: current.likeCount,
        commentCount: current.commentCount,
        isLiked: current.isLiked,
        isFavorited: current.isFavorited
      }
      HMRouterMgr.pop({ param: data })
    } else {
      HMRouterMgr.pop()
    }
  }

  @Builder
  Header(): void {
    Row({ space: 4 }) {
      Row() {
        Image($r('app.media.ic_back'))
          .width(22)
          .height(22)
      }
      .width(44)
      .height(44)
      .justifyContent(FlexAlign.Center)
      .borderRadius(22)
      .onClick(() => this.goBack())

      if (this.post) {
        Text(this.post.avatarText)
          .width(34)
          .height(34)
          .borderRadius(17)
          .backgroundColor('#E8604C')
          .fontColor(Color.White)
          .fontSize(14)
          .textAlign(TextAlign.Center)
          .margin({ left: 2 })

        Column({ space: 3 }) {
          Text(this.post.authorName)
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor('#12213A')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Text(this.post.channelName + ' · ' + this.post.time)
            .fontSize(11)
            .fontColor('#9AA6AF')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Button(this.isFollowed ? '已关注' : '关注')
          .height(30)
          .fontSize(12)
          .fontColor(this.isFollowed ? '#6B7683' : Color.White)
          .backgroundColor(this.isFollowed ? '#F1F3F6' : '#12213A')
          .borderRadius(15)
          .padding({ left: 14, right: 14 })
          .onClick(() => {
            this.isFollowed = !this.isFollowed
          })
      } else {
        Text('帖子详情')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#12213A')
          .layoutWeight(1)
      }
    }
    .width('100%')
    .height(56)
    .padding({ left: 6, right: 12 })
    .backgroundColor(Color.White)
  }

  @Builder
  PostCard(): void {
    Column({ space: 12 }) {
      Text(this.post ? this.post.content : '')
        .width('100%')
        .fontSize(16)
        .fontColor('#1B2430')
        .lineHeight(26)

      if (this.post && this.post.cover !== null) {
        Image(this.post.cover)
          .width('100%')
          .aspectRatio(1.45)
          .objectFit(ImageFit.Cover)
          .borderRadius(12)
          .backgroundColor('#EDEFF2')
          .onClick(() => {
            this.previewVisible = true
          })
      }

      Row({ space: 8 }) {
        Text(this.post ? this.post.channelName : '')
          .fontSize(11)
          .fontColor('#2F6FB5')
          .backgroundColor('#EAF2FC')
          .borderRadius(10)
          .padding({ left: 9, right: 9, top: 4, bottom: 4 })

        Text(this.post ? this.post.time : '')
          .fontSize(11)
          .fontColor('#9AA6AF')

        Blank()

        Text(this.post ? this.post.viewCount + ' 浏览' : '')
          .fontSize(11)
          .fontColor('#9AA6AF')
      }
      .width('100%')
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(16)
  }

  @Builder
  CommentItem(item: CommentDTO): void {
    Row({ space: 10 }) {
      Text(item.avatarText)
        .width(30)
        .height(30)
        .borderRadius(15)
        .backgroundColor('#E7ECF3')
        .fontColor('#5A76A3')
        .fontSize(12)
        .textAlign(TextAlign.Center)

      Column({ space: 4 }) {
        Row({ space: 6 }) {
          Text(item.name).fontSize(13).fontWeight(FontWeight.Medium).fontColor('#243040')
          Text(item.time).fontSize(11).fontColor('#A6AEB8')
        }

        Text(item.content)
          .width('100%')
          .fontSize(13)
          .fontColor('#3A4552')
          .lineHeight(20)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .alignItems(VerticalAlign.Top)
    .padding({ top: 10, bottom: 10 })
  }

  @Builder
  CommentCard(): void {
    Column() {
      Row({ space: 6 }) {
        Text('评论')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#12213A')
        Text(this.post ? this.post.commentCount.toString() : '0')
          .fontSize(12)
          .fontColor('#9AA6AF')
        Blank()
        Text('说点什么')
          .fontSize(12)
          .fontColor('#2F6FB5')
          .onClick(() => this.focusInput())
      }
      .width('100%')
      .margin({ bottom: 4 })

      if (this.commentsLoading) {
        Row({ space: 6 }) {
          LoadingProgress().width(16).height(16).color('#9AA6AF')
          Text('评论加载中…').fontSize(12).fontColor('#9AA6AF')
        }
        .width('100%')
        .padding({ top: 12, bottom: 12 })
      } else if (this.comments.length === 0) {
        Column({ space: 4 }) {
          Text('还没有评论').fontSize(13).fontColor('#6B7683')
          Text('来抢个沙发，和作者聊聊').fontSize(11).fontColor('#A6AEB8')
        }
        .width('100%')
        .padding({ top: 18, bottom: 18 })
        .alignItems(HorizontalAlign.Center)
      } else {
        ForEach(this.comments, (item: CommentDTO) => {
          this.CommentItem(item)
        }, (item: CommentDTO) => item.id)
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(16)
  }

  @Builder
  ErrorView(): void {
    Column({ space: 10 }) {
      Image($r('app.media.ic_empty')).width(72).height(72).opacity(0.8)
      Text('内容加载不出来').fontSize(16).fontWeight(FontWeight.Medium).fontColor('#12213A')
      Text(this.errorMsg)
        .fontSize(12)
        .fontColor('#8A94A0')
        .textAlign(TextAlign.Center)
        .lineHeight(18)
        .padding({ left: 40, right: 40 })
      Text('后端服务没启动时，接口会超时，页面就会停在这里')
        .fontSize(11)
        .fontColor('#B0B8C1')
        .textAlign(TextAlign.Center)
        .padding({ left: 40, right: 40 })
      Button('重新加载')
        .height(36)
        .fontSize(14)
        .fontColor(Color.White)
        .backgroundColor('#12213A')
        .borderRadius(18)
        .padding({ left: 24, right: 24 })
        .margin({ top: 6 })
        .onClick(() => this.loadAll())
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  BottomBar(): void {
    Row({ space: 8 }) {
      TextInput({ placeholder: '说点什么吧', text: this.inputText })
        .id('commentInput')
        .height(38)
        .layoutWeight(1)
        .backgroundColor(this.isInputFocused ? '#EEF3FA' : '#F3F5F8')
        .borderRadius(19)
        .fontSize(13)
        .padding({ left: 14, right: 14 })
        .enterKeyType(EnterKeyType.Send)
        .onChange((value: string) => {
          this.inputText = value
        })
        .onFocus(() => {
          this.isInputFocused = true
        })
        .onBlur(() => {
          this.isInputFocused = false
        })
        .onSubmit(() => this.submitComment())

      Button('发送')
        .height(34)
        .fontSize(13)
        .fontColor(Color.White)
        .backgroundColor('#12213A')
        .borderRadius(17)
        .padding({ left: 16, right: 16 })
        .enabled(this.inputText.trim().length > 0 && !this.posting)
        .opacity(this.inputText.trim().length > 0 ? 1 : 0.35)
        .onClick(() => this.submitComment())

      Column({ space: 2 }) {
        Image(this.post && this.post.isFavorited ? $r('app.media.ic_star_filled') : $r('app.media.ic_star'))
          .width(22)
          .height(22)
        Text(this.post && this.post.favoriteCount > 0 ? this.post.favoriteCount.toString() : '收藏')
          .fontSize(10)
          .fontColor('#8A94A0')
      }
      .width(38)
      .onClick(() => this.toggleFavorite())

      Column({ space: 2 }) {
        Image(this.post && this.post.isLiked ? $r('app.media.ic_heart_filled') : $r('app.media.ic_heart'))
          .width(22)
          .height(22)
        Text(this.post ? this.post.likeCount.toString() : '0')
          .fontSize(10)
          .fontColor('#8A94A0')
      }
      .width(38)
      .onClick(() => this.toggleLike())
    }
    .width('100%')
    .height(60)
    .padding({ left: 12, right: 10, bottom: 6 })
    .backgroundColor(Color.White)
    .border({ width: { top: 1 }, color: '#EEF0F3' })
  }

  @Builder
  PreviewOverlay(): void {
    Stack({ alignContent: Alignment.TopEnd }) {
      if (this.post && this.post.cover !== null) {
        Image(this.post.cover)
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Contain)
      }

      Text('关闭')
        .fontSize(13)
        .fontColor(Color.White)
        .backgroundColor('#66000000')
        .borderRadius(14)
        .padding({ left: 12, right: 12, top: 6, bottom: 6 })
        .margin({ top: 48, right: 16 })
        .onClick(() => {
          this.previewVisible = false
        })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F0000000')
    .onClick(() => {
      this.previewVisible = false
    })
  }

  build() {
    Stack() {
      Column() {
        this.Header()

        if (this.loading) {
          Column({ space: 12 }) {
            LoadingProgress().width(34).height(34).color('#12213A')
            Text('正在加载…').fontSize(13).fontColor('#8A94A0')
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else if (this.errorMsg.length > 0) {
          this.ErrorView()
        } else if (this.post) {
          Scroll(this.scroller) {
            Column({ space: 10 }) {
              this.PostCard()
              this.CommentCard()
            }
            .width('100%')
            // Scroll 在内容比视口短时会默认居中，这里强制至少撑满视口并顶部对齐，
            // 否则作者栏和正文之间会空出一大段（评论少的时候特别明显）
            .constraintSize({ minHeight: '100%' })
            .justifyContent(FlexAlign.Start)
            .padding({ left: 12, right: 12, top: 10, bottom: 16 })
          }
          .width('100%')
          .layoutWeight(1)
          .scrollBar(BarState.Off)
          .edgeEffect(EdgeEffect.Spring)
          .onClick(() => {
            if (this.isInputFocused) {
              this.hideKeyboard()
            }
          })

          this.BottomBar()
        }
      }
      .width('100%')
      .height('100%')
      .padding({ top: this.topSafe })
      .backgroundColor('#F4F5F7')

      if (this.previewVisible) {
        this.PreviewOverlay()
      }
    }
    .width('100%')
    .height('100%')
  }
}
