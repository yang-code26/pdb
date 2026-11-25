import { promptAction, KeyboardAvoidMode, window } from '@kit.ArkUI'
import { common } from '@kit.AbilityKit'
import { http } from '@kit.NetworkKit'
import { HMRouter, HMRouterMgr } from '@hadss/hmrouter'
import { PreferencesUtil } from '@pura/harmony-utils'

const BASE_URL = 'http://10.0.2.2:8888'

export class RoutePath {
  static readonly HOME: string = 'HomePage'
  static readonly POST_DETAIL: string = 'DetailsPage'
  static readonly SHARE: string = 'SharePage'
  static readonly COMMENT_LIST: string = 'CommentListPage'
  static readonly USER_PROFILE: string = 'UserProfilePage'
  static readonly TOPIC: string = 'TopicPage'
}

interface DetailRouteParam { postId: string }
interface ShareRouteParam { postId: string; title: string }
interface CommentListRouteParam { postId: string }
interface ProfileRouteParam { authorId: string; authorName: string }
interface TopicRouteParam { topic: string }
interface ApiResponse<T> { code: number; msg: string; data: T }
// 后端点赞/收藏接口返回 data: { active, count }
interface InteractionResult { active: boolean; count: number }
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

const CHANNEL_NAME: string[] = ['', '跑步日记', '约跑搭子', '装备', '求助', '其他']

function coverImages(coverUrl: string): ResourceStr[] {
  if (coverUrl.length === 0) {
    return []
  }
  const parts: string[] = coverUrl.split('/')
  const fileName: string = parts[parts.length - 1]
  if (fileName.length === 0) {
    return []
  }
  const images: ResourceStr[] = [$rawfile(fileName)]
  return images
}

function displayTime(iso: string): string {
  if (iso.length < 16) {
    return iso
  }
  return iso.substring(5, 10).replace('-', '/') + ' ' + iso.substring(11, 16)
}

function mapPostVO(vo: PostVO): PostDTO {
  const channelName: string = vo.channel >= 1 && vo.channel <= 5 ? CHANNEL_NAME[vo.channel] : '动态'
  const dto: PostDTO = {
    id: vo.id.toString(),
    authorId: vo.studentId.toString(),
    authorName: vo.authorName,
    avatarText: vo.authorName.length > 0 ? vo.authorName.substring(0, 1) : '跑',
    grade: channelName + ' · ' + vo.viewCount + '浏览',
    content: vo.content,
    images: coverImages(vo.coverUrl),
    topic: channelName,
    likeCount: vo.likeCount,
    commentCount: vo.commentCount,
    favoriteCount: 0,
    isLiked: false,
    isFavorited: false
  }
  return dto
}

function mapCommentVO(vo: CommentVO): CommentDTO {
  const dto: CommentDTO = {
    id: vo.id.toString(),
    avatarText: vo.authorName.length > 0 ? vo.authorName.substring(0, 1) : '友',
    name: vo.authorName,
    time: displayTime(vo.createTime),
    content: vo.content
  }
  return dto
}

interface PostDTO {
  id: string
  authorId: string
  authorName: string
  avatarText: string
  grade: string
  content: string
  images: ResourceStr[]
  topic: string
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

const EMPTY_PARAMS: Record<string, string> = {}

// 后端互动状态：{ code, msg, data: { liked, favorited, likeCount, favoriteCount } }
interface InteractionVO {
  liked: boolean
  favorited: boolean
  likeCount: number
  favoriteCount: number
}
// 互动请求体（ArkTS 对象字面量需显式类型）
interface LikeBody { postId: string; liked: boolean }
interface FavoriteBody { postId: string; favorited: boolean }
// 发表评论请求体
interface CommentBody { postId: string; content: string }
// 发表评论返回：评论字段与列表接口一致，另带后端重算后的评论数
interface CommentCreateVO extends CommentVO { commentCount: number }

export interface DetailBackData {
  postId: string
  likeCount: number
  commentCount: number
  isLiked: boolean
  isFavorited: boolean
}

class ApiClient {
  private static buildQuery(params: Record<string, string>): string {
    const keys = Object.keys(params)
    if (keys.length === 0) {
      return ''
    }
    const pairs = keys.map((key: string) => {
      return encodeURIComponent(key) + '=' + encodeURIComponent(params[key])
    })
    return '?' + pairs.join('&')
  }

  static async get<T>(path: string, params: Record<string, string> = EMPTY_PARAMS): Promise<T> {
    const client = http.createHttp()
    try {
      const token: string = PreferencesUtil.getSync('token', '') as string
      const header: Record<string, string> = { 'Content-Type': 'application/json', 'authorization': token }
      const response = await client.request(BASE_URL + path + ApiClient.buildQuery(params), {
        method: http.RequestMethod.GET,
        header: header,
        expectDataType: http.HttpDataType.STRING,
        connectTimeout: 10000,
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
      const token: string = PreferencesUtil.getSync('token', '') as string
      const header: Record<string, string> = { 'Content-Type': 'application/json', 'authorization': token }
      const response = await client.request(BASE_URL + path, {
        method: http.RequestMethod.POST,
        header: header,
        extraData: body,
        expectDataType: http.HttpDataType.STRING,
        connectTimeout: 10000,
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
    const params: Record<string, string> = { 'id': postId }
    const res = await ApiClient.get<ApiResponse<PostVO>>('/post/detail', params)
    if (res.code !== 0 || !res.data) {
      throw new Error(res.msg || '获取帖子失败')
    }
    return mapPostVO(res.data)
  }

  static async fetchComments(postId: string): Promise<CommentDTO[]> {
    const params: Record<string, string> = { 'postId': postId }
    const res = await ApiClient.get<ApiResponse<CommentVO[]>>('/post/comments', params)
    if (res.code !== 0) {
      throw new Error(res.msg || '获取评论失败')
    }
    return res.data.map((vo: CommentVO): CommentDTO => mapCommentVO(vo))
  }

  static async setLike(postId: string, liked: boolean): Promise<InteractionResult> {
    const body: LikeBody = { postId: postId, liked: liked }
    const res = await ApiClient.post<ApiResponse<InteractionResult>>('/post/like', body)
    if (res.code !== 0 || !res.data) {
      throw new Error(res.msg || '点赞失败')
    }
    return res.data
  }

  static async setFavorite(postId: string, favorited: boolean): Promise<InteractionResult> {
    const body: FavoriteBody = { postId: postId, favorited: favorited }
    const res = await ApiClient.post<ApiResponse<InteractionResult>>('/post/favorite', body)
    if (res.code !== 0 || !res.data) {
      throw new Error(res.msg || '收藏失败')
    }
    return res.data
  }

  // 进详情页时读取当前用户的点赞/收藏状态与计数
  static async fetchInteraction(postId: string): Promise<InteractionVO> {
    const params: Record<string, string> = { 'postId': postId }
    const res = await ApiClient.get<ApiResponse<InteractionVO>>('/post/interaction', params)
    if (res.code !== 0 || !res.data) {
      throw new Error(res.msg || '获取互动状态失败')
    }
    return res.data
  }

  // 发表评论：POST /post/comment 真正写库，成功返回新评论与最新评论数
  static async addComment(postId: string, content: string): Promise<CommentCreateVO> {
    const body: CommentBody = { postId: postId, content: content }
    const res = await ApiClient.post<ApiResponse<CommentCreateVO>>('/post/comment', body)
    if (res.code !== 0 || !res.data) {
      throw new Error(res.msg || '评论失败')
    }
    return res.data
  }
}

@HMRouter({ pageUrl: 'DetailsPage' })
@Entry
@ComponentV2
export struct DetailsPage {
  @Param postId: string = ''
  @Event onBackData: (data: DetailBackData) => void = () => {}

  @Local routePostId: string = ''

  @Local post: PostDTO | null = null
  @Local comments: CommentDTO[] = []
  @Local loading: boolean = true
  @Local errorMsg: string = ''

  @Local isFollowed: boolean = false
  @Local inputText: string = ''
  @Local posting: boolean = false
  @Local isInputFocused: boolean = false

  @Local pressedIndex: number = -1
  @Local previewIndex: number = -1
  @Local zoomScale: number = 1

  @Local topSafeHeight: number = 0

  private scroller: Scroller = new Scroller()
  private swiperController: SwiperController = new SwiperController()
  private keyboardWindow: window.Window | undefined = undefined
  private keyboardCallback: ((height: number) => void) | undefined = undefined

  private getPostId(): string {
    return this.routePostId.length > 0 ? this.routePostId : this.postId
  }

  aboutToAppear(): void {
    const param = HMRouterMgr.getCurrentParam() as DetailRouteParam | null
    if (param && param.postId) {
      this.routePostId = param.postId
    }
    this.getUIContext().setKeyboardAvoidMode(KeyboardAvoidMode.RESIZE)
    this.registerKeyboardListener()
    this.loadData()
  }

  aboutToDisappear(): void {
    if (this.keyboardWindow && this.keyboardCallback) {
      this.keyboardWindow.off('keyboardHeightChange', this.keyboardCallback)
    }
  }

  private registerKeyboardListener(): void {
    try {
      const ctx = this.getUIContext().getHostContext() as common.UIAbilityContext
      const self = this
      window.getLastWindow(ctx).then((win: window.Window) => {
        self.keyboardWindow = win
        try {
          const avoidArea = win.getWindowAvoidArea(window.AvoidAreaType.TYPE_SYSTEM)
          const raw: number = px2vp(avoidArea.topRect.height)
          self.topSafeHeight = raw > 0 && raw < 80 ? raw : 0
        } catch (e) {
          self.topSafeHeight = 0
        }
        const callback: (height: number) => void = (height: number): void => {
          if (height > 0 && self.comments.length > 0) {
            self.scroller.scrollEdge(Edge.Bottom)
          }
        }
        self.keyboardCallback = callback
        win.on('keyboardHeightChange', callback)
      })
    } catch (err) {
      console.error(`[PostDetail] keyboard listener failed: ${JSON.stringify(err)}`)
    }
  }

  async loadData(): Promise<void> {
    this.loading = true
    this.errorMsg = ''
    try {
      const post = await PostRepository.fetchPost(this.getPostId())
      const comments = await PostRepository.fetchComments(this.getPostId())
      // 读取当前用户的点赞/收藏状态并回显（失败则保留帖子接口返回的默认计数）
      try {
        const interaction = await PostRepository.fetchInteraction(this.getPostId())
        const merged: PostDTO = {
          id: post.id,
          authorId: post.authorId,
          authorName: post.authorName,
          avatarText: post.avatarText,
          grade: post.grade,
          content: post.content,
          images: post.images,
          topic: post.topic,
          likeCount: interaction.likeCount,
          commentCount: post.commentCount,
          favoriteCount: interaction.favoriteCount,
          isLiked: interaction.liked,
          isFavorited: interaction.favorited
        }
        this.post = merged
      } catch (e) {
        this.post = post
      }
      this.comments = comments
    } catch (err) {
      this.errorMsg = '加载失败，请检查后端服务是否启动'
    } finally {
      this.loading = false
    }
  }

  async toggleLike(): Promise<void> {
    const oldPost = this.post
    if (!oldPost) {
      return
    }
    const nextLiked = !oldPost.isLiked
    // 乐观更新：先切 UI，反应即时
    const optimistic: PostDTO = {
      id: oldPost.id,
      authorId: oldPost.authorId,
      authorName: oldPost.authorName,
      avatarText: oldPost.avatarText,
      grade: oldPost.grade,
      content: oldPost.content,
      images: oldPost.images,
      topic: oldPost.topic,
      likeCount: oldPost.likeCount + (nextLiked ? 1 : -1),
      commentCount: oldPost.commentCount,
      favoriteCount: oldPost.favoriteCount,
      isLiked: nextLiked,
      isFavorited: oldPost.isFavorited
    }
    this.post = optimistic
    try {
      const result = await PostRepository.setLike(this.getPostId(), nextLiked)
      // 用后端权威计数与状态覆盖，避免多端不一致
      const confirmed: PostDTO = {
        id: optimistic.id,
        authorId: optimistic.authorId,
        authorName: optimistic.authorName,
        avatarText: optimistic.avatarText,
        grade: optimistic.grade,
        content: optimistic.content,
        images: optimistic.images,
        topic: optimistic.topic,
        likeCount: result.count,
        commentCount: optimistic.commentCount,
        favoriteCount: optimistic.favoriteCount,
        isLiked: result.active,
        isFavorited: optimistic.isFavorited
      }
      this.post = confirmed
      promptAction.showToast({ message: result.active ? '点赞成功' : '已取消点赞' })
    } catch (err) {
      this.post = oldPost
      promptAction.showToast({ message: '点赞失败，请重试' })
    }
  }

  async toggleFavorite(): Promise<void> {
    const oldPost = this.post
    if (!oldPost) {
      return
    }
    const nextFav = !oldPost.isFavorited
    const optimistic: PostDTO = {
      id: oldPost.id,
      authorId: oldPost.authorId,
      authorName: oldPost.authorName,
      avatarText: oldPost.avatarText,
      grade: oldPost.grade,
      content: oldPost.content,
      images: oldPost.images,
      topic: oldPost.topic,
      likeCount: oldPost.likeCount,
      commentCount: oldPost.commentCount,
      favoriteCount: oldPost.favoriteCount + (nextFav ? 1 : -1),
      isLiked: oldPost.isLiked,
      isFavorited: nextFav
    }
    this.post = optimistic
    try {
      const result = await PostRepository.setFavorite(this.getPostId(), nextFav)
      const confirmed: PostDTO = {
        id: optimistic.id,
        authorId: optimistic.authorId,
        authorName: optimistic.authorName,
        avatarText: optimistic.avatarText,
        grade: optimistic.grade,
        content: optimistic.content,
        images: optimistic.images,
        topic: optimistic.topic,
        likeCount: optimistic.likeCount,
        commentCount: optimistic.commentCount,
        favoriteCount: result.count,
        isLiked: optimistic.isLiked,
        isFavorited: result.active
      }
      this.post = confirmed
      promptAction.showToast({ message: result.active ? '收藏成功' : '已取消收藏' })
    } catch (err) {
      this.post = oldPost
      promptAction.showToast({ message: '收藏失败，请重试' })
    }
  }

  async submitComment(): Promise<void> {
    const content = this.inputText.trim()
    if (!content || this.posting) {
      return
    }
    this.posting = true
    this.hideKeyboard()
    try {
      const vo: CommentCreateVO = await PostRepository.addComment(this.getPostId(), content)
      const newComment: CommentDTO = mapCommentVO(vo)
      // 与服务端 create_time 正序保持一致，刷新后不会出现位置跳变
      this.comments = [...this.comments, newComment]
      const cur = this.post
      if (cur) {
        const updated: PostDTO = {
          id: cur.id,
          authorId: cur.authorId,
          authorName: cur.authorName,
          avatarText: cur.avatarText,
          grade: cur.grade,
          content: cur.content,
          images: cur.images,
          topic: cur.topic,
          likeCount: cur.likeCount,
          commentCount: vo.commentCount > 0 ? vo.commentCount : cur.commentCount + 1,
          favoriteCount: cur.favoriteCount,
          isLiked: cur.isLiked,
          isFavorited: cur.isFavorited
        }
        this.post = updated
      }
      this.inputText = ''
      promptAction.showToast({ message: '评论成功' })
    } catch (err) {
      promptAction.showToast({ message: '评论失败，请重试' })
    } finally {
      this.posting = false
    }
  }

  focusCommentInput(): void {
    this.getUIContext().getFocusController().requestFocus('commentInput')
  }

  hideKeyboard(): void {
    this.getUIContext().getFocusController().clearFocus()
  }

  goShare(): void {
    const params: ShareRouteParam = {
      postId: this.getPostId(),
      title: this.post?.content ?? ''
    }
    HMRouterMgr.push({ navigationId: 'mainNavId', pageUrl: RoutePath.SHARE, param: params })
  }

  goCommentList(): void {
    const params: CommentListRouteParam = { postId: this.getPostId() }
    HMRouterMgr.push({ navigationId: 'mainNavId', pageUrl: RoutePath.COMMENT_LIST, param: params })
  }

  goProfile(): void {
    if (!this.post) {
      return
    }
    const params: ProfileRouteParam = {
      authorId: this.post.authorId,
      authorName: this.post.authorName
    }
    HMRouterMgr.push({ navigationId: 'mainNavId', pageUrl: RoutePath.USER_PROFILE, param: params })
  }

  goTopic(): void {
    if (!this.post) {
      return
    }
    const params: TopicRouteParam = { topic: this.post.topic }
    HMRouterMgr.push({ navigationId: 'mainNavId', pageUrl: RoutePath.TOPIC, param: params })
  }

  goBack(): void {
    const data: DetailBackData = {
      postId: this.getPostId(),
      likeCount: this.post?.likeCount ?? 0,
      commentCount: this.post?.commentCount ?? 0,
      isLiked: this.post?.isLiked ?? false,
      isFavorited: this.post?.isFavorited ?? false
    }
    this.onBackData(data)
    this.hideKeyboard()
    HMRouterMgr.pop({ param: data })
  }

  @Builder Header(post: PostDTO) {
    Row({ space: 10 }) {
      Text('‹')
        .fontSize(28)
        .fontColor('#333333')
        .width(24)
        .textAlign(TextAlign.Center)
        .onClick(() => this.goBack())

      Text(post.avatarText)
        .width(32)
        .height(32)
        .borderRadius(16)
        .backgroundColor('#E8604C')
        .fontColor(Color.White)
        .fontSize(14)
        .textAlign(TextAlign.Center)
        .onClick(() => this.goProfile())

      Column({ space: 2 }) {
        Text(post.authorName).fontSize(15).fontWeight(FontWeight.Medium)
        Text(post.grade).fontSize(11).fontColor('#999999')
      }
      .alignItems(HorizontalAlign.Start)
      .onClick(() => this.goProfile())

      Blank()

      Button(this.isFollowed ? '已关注' : '关注')
        .height(32)
        .fontSize(13)
        .backgroundColor(this.isFollowed ? '#F2F2F2' : '#1A3E66')
        .fontColor(this.isFollowed ? '#666666' : Color.White)
        .borderRadius(16)
        .padding({ left: 16, right: 16 })
        .onClick(() => { this.isFollowed = !this.isFollowed })
    }
    .width('100%')
    .height(44)
    .padding({ left: 12, right: 12 })
    .backgroundColor(Color.White)
  }

  @Builder Photo(url: ResourceStr, index: number) {
    Image(url)
      .width('100%')
      .height(100)
      .objectFit(ImageFit.Cover)
      .borderRadius(10)
      .scale({
        x: this.pressedIndex === index ? 0.98 : 1,
        y: this.pressedIndex === index ? 0.98 : 1
      })
      .animation({ duration: 120, curve: Curve.EaseInOut })
      .onTouch((event: TouchEvent) => {
        if (event.type === TouchType.Down) {
          this.pressedIndex = index
        } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
          this.pressedIndex = -1
        }
      })
      .onClick(() => {
        this.hideKeyboard()
        this.previewIndex = index
        this.zoomScale = 1
        this.swiperController.changeIndex(index, false)
      })
  }

  @Builder ImageGrid(post: PostDTO) {
    if (post.images.length > 0) {
      Grid() {
        ForEach(post.images, (url: ResourceStr, index: number) => {
          GridItem() {
            this.Photo(url, index)
          }
        }, (url: string, index: number) => index.toString())
      }
      .columnsTemplate('1fr 1fr')
      .rowsTemplate(post.images.length <= 2 ? '1fr' : '1fr 1fr')
      .columnsGap(8)
      .rowsGap(8)
      .height(post.images.length <= 2 ? 108 : 208)
      .width('100%')
      .padding({ left: 16, right: 16 })
      .margin({ top: 12 })
    }
  }

  @Builder CommentRow(item: CommentDTO) {
    Row({ space: 10 }) {
      Text(item.avatarText)
        .width(28)
        .height(28)
        .borderRadius(14)
        .backgroundColor('#E0E8F5')
        .fontColor('#5A76A3')
        .fontSize(12)
        .textAlign(TextAlign.Center)

      Column({ space: 4 }) {
        Row({ space: 6 }) {
          Text(item.name).fontSize(13).fontWeight(FontWeight.Medium)
          Text(item.time).fontSize(11).fontColor('#AAAAAA')
        }
        Text(item.content).fontSize(13).fontColor('#333333').lineHeight(19)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 10, bottom: 10 })
    .alignItems(VerticalAlign.Top)
  }

  @Builder ActionIcon(symbol: string, label: string, color: ResourceColor, onClick: () => void) {
    Column({ space: 2 }) {
      Text(symbol).fontSize(19).fontColor(color)
      Text(label).fontSize(10).fontColor('#888888')
    }
    .onClick(onClick)
  }

  @Builder InteractionBar() {
    Row({ space: 8 }) {
      TextInput({ placeholder: '说点什么吧', text: this.inputText })
        .id('commentInput')
        .height(36)
        .layoutWeight(1)
        .backgroundColor(this.isInputFocused ? '#EBF1F8' : '#F2F2F2')
        .borderRadius(18)
        .fontSize(13)
        .enterKeyType(EnterKeyType.Send)
        .onChange((value: string) => { this.inputText = value })
        .onFocus(() => { this.isInputFocused = true })
        .onBlur(() => { this.isInputFocused = false })
        .onSubmit(() => this.submitComment())

      if (this.inputText.trim().length > 0) {
        Button('发送')
          .height(32)
          .fontSize(12)
          .borderRadius(16)
          .opacity(this.posting ? 0.5 : 1)
          .enabled(!this.posting)
          .onClick(() => this.submitComment())
      }

      Row({ space: 12 }) {
        this.ActionIcon('↗', '分享', '#666666', () => this.goShare())
        this.ActionIcon('▤', '评论', '#666666', () => this.focusCommentInput())

        // 收藏/点赞：直接内联读 @Local 状态，避免 @Builder 按值传参不刷新
        Column({ space: 2 }) {
          Text(this.post?.isFavorited ? '★' : '☆')
            .fontSize(19).fontColor(this.post?.isFavorited ? '#F5A623' : '#666666')
          Text('收藏').fontSize(10).fontColor('#888888')
        }
        .onClick(() => this.toggleFavorite())

        Column({ space: 2 }) {
          Text(this.post?.isLiked ? '♥' : '♡')
            .fontSize(19).fontColor(this.post?.isLiked ? '#E8604C' : '#666666')
          Text('点赞').fontSize(10).fontColor('#888888')
        }
        .onClick(() => this.toggleLike())
      }
    }
    .width('100%')
    .height(58)
    .padding({ left: 12, right: 12 })
    .backgroundColor(Color.White)
    .border({ width: { top: 1 }, color: '#EEEEEE' })
  }

  @Builder FullScreenPreview() {
    Stack({ alignContent: Alignment.TopEnd }) {
      Swiper(this.swiperController) {
        ForEach(this.post?.images ?? [], (url: ResourceStr, i: number) => {
          Image(url)
            .width('100%')
            .height('100%')
            .objectFit(ImageFit.Contain)
            .scale({
              x: i === this.previewIndex ? this.zoomScale : 1,
              y: i === this.previewIndex ? this.zoomScale : 1
            })
        }, (url: ResourceStr, i: number) => i.toString())
      }
      .width('100%')
      .height('100%')
      .loop(false)
      .onChange((index: number) => {
        this.previewIndex = index
        this.zoomScale = 1
      })
      .gesture(
        PinchGesture({ fingers: 2 })
          .onActionUpdate((event: PinchGestureEvent) => {
            this.zoomScale = Math.max(1, Math.min(3, event.scale))
          })
      )

      Text('×')
        .fontSize(26)
        .fontColor(Color.White)
        .padding(12)
        .onClick(() => {
          this.previewIndex = -1
          this.zoomScale = 1
        })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#000000')
  }

  @Builder Content(post: PostDTO) {
    Column({ space: 0 }) {
      Text(post.content)
        .width('100%')
        .fontSize(15)
        .fontColor('#222222')
        .lineHeight(22)
        .padding({ left: 16, right: 16, top: 12, bottom: 4 })

      this.ImageGrid(post)

      Text(post.topic)
        .fontSize(12)
        .fontColor('#2F6FB5')
        .backgroundColor('#EAF2FC')
        .borderRadius(14)
        .padding({ left: 10, right: 10, top: 5, bottom: 5 })
        .margin({ left: 16, top: 12 })
        .onClick(() => this.goTopic())

      Text(`评论 (${post.commentCount})  ›`)
        .width('100%')
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor('#222222')
        .padding({ left: 16, right: 16, top: 18, bottom: 6 })
        .onClick(() => this.goCommentList())

      ForEach(this.comments, (item: CommentDTO) => {
        this.CommentRow(item)
      }, (item: CommentDTO) => item.id)
    }
    .width('100%')
    .justifyContent(FlexAlign.Start)
    .backgroundColor(Color.White)
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Column() {
        if (this.post) {
          this.Header(this.post)
        }

        Scroll(this.scroller) {
          // 固定一个顶部对齐的内容容器：避免加载态/错误态的固定高度、
          // 居中对齐在切换到正文分支后被复用，导致作者栏下方出现大块留白
          Column() {
            if (this.loading) {
              Column() {
                LoadingProgress().color('#0A59F7').width(40).height(40)
                Text('加载中...').fontSize(13).fontColor('#999999').margin({ top: 12 })
              }
              .width('100%')
              .padding({ top: 96, bottom: 96 })
            } else if (this.errorMsg.length > 0) {
              Column() {
                Text(this.errorMsg)
                  .fontSize(14).fontColor('#999999')
                  .onClick(() => this.loadData())
                Text('点击重试')
                  .fontSize(13).fontColor('#2F6FB5').margin({ top: 8 })
                  .onClick(() => this.loadData())
              }
              .width('100%')
              .padding({ top: 96, bottom: 96 })
            } else if (this.post) {
              this.Content(this.post)
            }
          }
          .width('100%')
          .justifyContent(FlexAlign.Start)
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .backgroundColor(Color.White)

        this.InteractionBar()
      }
      .width('100%')
      .height('100%')
      .padding({ top: this.topSafeHeight })
      .backgroundColor(Color.White)
      .onClick(() => {
        if (this.isInputFocused) {
          this.hideKeyboard()
        }
      })

      if (this.previewIndex >= 0) {
        this.FullScreenPreview()
      }
    }
    .width('100%')
    .height('100%')
  }
}
