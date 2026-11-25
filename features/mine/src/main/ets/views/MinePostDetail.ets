import { promptAction } from '@kit.ArkUI'
import { HMRouter, HMRouterMgr } from '@hadss/hmrouter'
import { CommentVO, MineApi, PostVO } from '../api/MineApi'
import { MinePostComment, pickCover, shortCount, toMineComment } from '../model/MinePostData'

// 从「我的」帖子卡片传过来的数据；正文/标签/评论按 id 从共用数据源取，保证和卡片一致
interface MinePostRouteParam {
  id: string
  img: Resource
  title: string
  views: string
  likes: string
}

// 与「我的」页同一套默认头像：按 user_id 哈希取，保证同一个人两页显示同一张
const DEFAULT_AVATARS: Resource[] = [
  $r('app.media.avatar_01'),
  $r('app.media.avatar_02'),
  $r('app.media.avatar_03'),
  $r('app.media.avatar_04'),
  $r('app.media.avatar_05'),
  $r('app.media.avatar_06')
]

// 把「第 4 道是我的」拆成两行：前一段 + 「是我的」（后者做黄色高亮）
function buildTitleLines(title: string): string[] {
  const clean: string = title.split(' ').join('')
  const idx: number = clean.indexOf('是我的')
  if (idx >= 0) {
    return [clean.substring(0, idx), '是我的']
  }
  return [clean]
}
@Entry
@HMRouter({ pageUrl: 'MinePostDetailPage' })
@ComponentV2
export struct MinePostDetail {
  @Local postId: string = ''
  @Local cover: Resource = $r('app.media.campus_path')
  @Local title: string = ''
  @Local views: string = ''
  @Local likes: string = ''
  // 正文、话题、评论都跟着帖子 id 从后端取，不再是每个帖子都一样的写死内容
  @Local content: string = ''
  @Local tag: string = ''
  @Local comments: MinePostComment[] = []
  // 作者信息与「我的」页同源：头像按 user_id 哈希取，昵称和 ID 取接口，两页显示一致
  @Local currentName: string = '跑友'
  @Local currentId: string = ''
  @Local currentAvatar: Resource = $r('app.media.avatar_06')
  @Local followed: boolean = false
  @Local favorited: boolean = false
  @Local liked: boolean = false
  @Local commentText: string = ''

  // 状态栏 + 前置摄像头挖孔的高度，顶部标题栏以此下移，避免头像昵称被挡住
  private readonly safeTop: number = 44

  aboutToAppear(): void {
    const param = HMRouterMgr.getCurrentParam() as MinePostRouteParam | null
    if (param) {
      this.postId = param.id
      // 先用卡片带过来的数据占位，接口回来后再用库里的最新值覆盖
      this.cover = param.img
      this.title = param.title
      this.views = param.views
      this.likes = param.likes
      this.loadDetail()
      this.loadComments()
      this.loadInteraction()
    }
    this.loadProfile()
  }

  // 帖子详情：正文、标签、浏览和点赞数都以后端为准（后端会顺带 +1 浏览量）
  async loadDetail(): Promise<void> {
    try {
      const result = await MineApi.getPostDetail(this.postId)
      if (result.code === 200 && result.data) {
        const vo: PostVO = result.data
        this.title = vo.title.length > 0 ? vo.title : vo.content
        this.content = vo.content
        this.tag = vo.tag
        this.views = shortCount(vo.viewCount)
        this.likes = shortCount(vo.likeCount)
        this.cover = pickCover(vo.id)
      }
    } catch (err) {
      console.error('[MinePostDetail] 加载帖子失败，沿用卡片数据：' + JSON.stringify(err))
    }
  }

  // 评论列表：按帖子 id 查 ljh_comment
  async loadComments(): Promise<void> {
    try {
      const result = await MineApi.getComments(this.postId)
      if (result.code === 200 && result.data) {
        const list: MinePostComment[] = result.data.map((vo: CommentVO): MinePostComment => toMineComment(vo))
        this.comments = list
      }
    } catch (err) {
      console.error('[MinePostDetail] 加载评论失败：' + JSON.stringify(err))
    }
  }

  // 回显当前用户有没有点过赞 / 收藏过，避免每次进来都是未选中的样子
  async loadInteraction(): Promise<void> {
    try {
      const result = await MineApi.getInteraction(this.postId)
      if (result.code === 200 && result.data) {
        this.liked = result.data.liked
        this.favorited = result.data.favorited
      }
    } catch (err) {
      console.error('[MinePostDetail] 加载互动状态失败：' + JSON.stringify(err))
    }
  }

  // 拉当前登录用户资料，算法与「我的」页完全一致，保证两页头像/昵称对得上
  async loadProfile(): Promise<void> {
    try {
      const result = await MineApi.getProfile()
      if (result.code === 200 && result.data) {
        if (result.data.nickName !== undefined && result.data.nickName.length > 0) {
          this.currentName = result.data.nickName
        }
        if (result.data.user_id !== undefined && result.data.user_id.length > 0) {
          this.currentId = result.data.user_id
          let h: number = 0
          for (let i = 0; i < this.currentId.length; i++) {
            h = (h * 31 + this.currentId.charCodeAt(i)) % 1000000
          }
          this.currentAvatar = DEFAULT_AVATARS[h % DEFAULT_AVATARS.length]
        }
      }
    } catch (e) {
      // 接口失败就保持默认头像和昵称，不影响页面浏览
    }
  }

  private goBack(): void {
    HMRouterMgr.pop()
  }

  private toggleFollow(): void {
    this.followed = !this.followed
    promptAction.showToast({ message: this.followed ? '关注成功' : '已取消关注' })
  }

  // 收藏/取消收藏真写库，保存后「我的 - 收藏」Tab 会同步出现或消失
  private async toggleFavorite(): Promise<void> {
    const next: boolean = !this.favorited
    try {
      const result = await MineApi.toggleFavorite(this.postId, next)
      if (result.code === 200 && result.data) {
        this.favorited = result.data.active
        promptAction.showToast({ message: this.favorited ? '收藏成功' : '已取消收藏' })
      }
    } catch (err) {
      promptAction.showToast({ message: '操作失败，请检查网络' })
    }
  }

  // 点赞/取消点赞真写库，「我的 - 喜欢」Tab 跟着变
  private async toggleLike(): Promise<void> {
    const next: boolean = !this.liked
    try {
      const result = await MineApi.toggleLike(this.postId, next)
      if (result.code === 200 && result.data) {
        this.liked = result.data.active
        promptAction.showToast({ message: this.liked ? '点赞成功' : '已取消点赞' })
      }
    } catch (err) {
      promptAction.showToast({ message: '操作失败，请检查网络' })
    }
  }

  // 发评论真写库，成功后就地追加到列表（后端按时间正序返回，新评论排最后）
  private async sendComment(): Promise<void> {
    const text: string = this.commentText.trim()
    if (text.length === 0) {
      return
    }
    try {
      const result = await MineApi.addComment(this.postId, text)
      if (result.code === 200 && result.data) {
        const added: MinePostComment = toMineComment(result.data)
        const list: MinePostComment[] = this.comments.concat([added])
        this.comments = list
        this.commentText = ''
        promptAction.showToast({ message: '评论成功' })
      }
    } catch (err) {
      promptAction.showToast({ message: '评论失败，请检查网络' })
    }
  }

  @Builder ActionItem(symbol: string, label: string, active: boolean, color: string, onClick: () => void) {
    Column({ space: 3 }) {
      Text(symbol)
        .fontSize(20)
        .fontColor(active ? color : '#8A8F98')
      Text(label)
        .fontSize(10)
        .fontColor('#8A8F98')
    }
    .onClick(onClick)
  }

  @Builder CoverBlock() {
    Stack({ alignContent: Alignment.BottomStart }) {
      Image(this.cover)
        .width('100%')
        .height(230)
        .objectFit(ImageFit.Cover)

      // 半透明遮罩，保证封面上的标题文字清晰可读
      Column()
        .width('100%')
        .height(230)
        .backgroundColor('rgba(255,255,255,0.28)')

      Column({ space: 2 }) {
        ForEach(buildTitleLines(this.title), (line: string, index: number) => {
          if (line === '是我的') {
            Text(line)
              .fontSize(30)
              .fontWeight(FontWeight.Bolder)
              .fontColor('#FFFFFF')
              .backgroundColor('#F2C230')
              .padding({ left: 8, right: 8, top: 2, bottom: 2 })
              .borderRadius(4)
          } else {
            Text(line)
              .fontSize(30)
              .fontWeight(FontWeight.Bolder)
              .fontColor('#4A2E7A')
          }
        }, (line: string, index: number) => index.toString())
      }
      .padding({ left: 20, bottom: 46 })
      .alignItems(HorizontalAlign.Start)

      Text('🏃')
        .fontSize(52)
        .position({ right: 26, bottom: 40 })
    }
    .width('100%')
    .height(230)
    .clip(true)
  }

  @Builder CommentRow(item: MinePostComment) {
    Row({ space: 10 }) {
      Text(item.avatarText)
        .width(28)
        .height(28)
        .borderRadius(14)
        .backgroundColor('#E0E8F5')
        .fontColor('#5A76A3')
        .fontSize(12)
        .textAlign(TextAlign.Center)

      Column({ space: 3 }) {
        Text(item.name)
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
        Text(item.content)
          .fontSize(13)
          .fontColor('#333333')
          .lineHeight(19)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 9, bottom: 9 })
    .alignItems(VerticalAlign.Top)
  }

  build() {
    Column() {
      // 顶部标题栏
      Row({ space: 10 }) {
        Text('‹')
          .fontSize(30)
          .fontColor('#333333')
          .width(24)
          .textAlign(TextAlign.Center)
          .onClick(() => this.goBack())

        Image(this.currentAvatar)
          .width(32)
          .height(32)
          .borderRadius(16)

        Column({ space: 2 }) {
          Text(this.currentName)
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333333')
          Text(this.currentId.length > 0 ? ('ID ' + this.currentId) : '校园跑者')
            .fontSize(11)
            .fontColor('#999999')
        }
        .alignItems(HorizontalAlign.Start)

        Blank()

        Button(this.followed ? '已关注' : '关注')
          .height(30)
          .fontSize(13)
          .backgroundColor(this.followed ? '#F2F2F2' : '#8E44E8')
          .fontColor(this.followed ? '#666666' : Color.White)
          .borderRadius(15)
          .padding({ left: 14, right: 14 })
          .onClick(() => this.toggleFollow())

        Text('⋮')
          .fontSize(22)
          .fontColor('#666666')
          .width(20)
          .textAlign(TextAlign.Center)
      }
      .width('100%')
      .height(48 + this.safeTop)
      .padding({ left: 12, right: 12, top: this.safeTop })
      .backgroundColor(Color.White)

      Scroll() {
        Column() {
          this.CoverBlock()

          Text(this.content)
            .width('100%')
            .fontSize(15)
            .fontColor('#222222')
            .lineHeight(23)
            .padding({ left: 16, right: 16, top: 14, bottom: 8 })

          if (this.tag.length > 0) {
            Text('#' + this.tag)
              .fontSize(12)
              .fontColor('#7B4FC8')
              .backgroundColor('#F2EAFB')
              .borderRadius(14)
              .padding({ left: 10, right: 10, top: 4, bottom: 4 })
              .margin({ left: 16, top: 2, bottom: 16 })
          }

          Divider().color('#EEEEEE').strokeWidth(1)

          Text('评论 (' + this.comments.length + ')')
            .width('100%')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor('#222222')
            .padding({ left: 16, right: 16, top: 12, bottom: 4 })

          ForEach(this.comments, (item: MinePostComment) => {
            this.CommentRow(item)
          }, (item: MinePostComment) => item.name + item.content)

          Divider().color('#EEEEEE').strokeWidth(1)
        }
        .width('100%')
        // 内容不足一屏时不要被 Scroll 垂直居中（否则封面顶部会空出一大块）
        .constraintSize({ minHeight: '100%' })
        .alignItems(HorizontalAlign.Start)
        .backgroundColor(Color.White)
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)

      // 底部评论输入 + 互动栏
      Row({ space: 10 }) {
        TextInput({ placeholder: '说点什么吧', text: this.commentText })
          .height(36)
          .layoutWeight(1)
          .backgroundColor('#F2F2F2')
          .borderRadius(18)
          .fontSize(13)
          .enterKeyType(EnterKeyType.Send)
          .onChange((value: string) => { this.commentText = value })
          .onSubmit(() => { this.sendComment() })

        Row({ space: 12 }) {
          this.ActionItem('↗', '分享', false, '#666666', () => {
            promptAction.showToast({ message: '分享功能开发中' })
          })
          this.ActionItem('▤', '评论', false, '#666666', () => {
            promptAction.showToast({ message: '评论区见' })
          })
          this.ActionItem(this.favorited ? '★' : '☆', '收藏', this.favorited, '#F5A623', () => { this.toggleFavorite() })
          this.ActionItem(this.liked ? '♥' : '♡', '点赞', this.liked, '#E8604C', () => { this.toggleLike() })
        }
      }
      .width('100%')
      .height(58)
      .padding({ left: 12, right: 12 })
      .backgroundColor(Color.White)
      .border({ width: { top: 1 }, color: '#EEEEEE' })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.White)
  }
}
