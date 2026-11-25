import { promptAction } from '@kit.ArkUI'
import { HMRouter, HMRouterMgr } from '@hadss/hmrouter'

// 从「我的」帖子卡片传过来的数据（结构类型，两个页面各自声明同名 interface）
interface MinePostRouteParam {
  img: Resource
  title: string
  views: string
  likes: string
}

interface MinePostComment {
  name: string
  avatarText: string
  content: string
}

// 把「第 4 道是我的」拆成两行：前一段 + 「是我的」（后者做黄色高亮）
function buildTitleLines(title: string): string[] {
  const clean: string = title.split(' ').join('')
  const idx: number = clean.indexOf('是我的')
  if (idx >= 0) {
    return [clean.substring(0, idx), '是我的']
  }
  return [clean]
}

@HMRouter({ pageUrl: 'MinePostDetailPage' })
@ComponentV2
export struct MinePostDetail {
  @Local cover: Resource = $r('app.media.campus_path')
  @Local title: string = ''
  @Local views: string = ''
  @Local likes: string = ''
  @Local authorName: string = '夜跑团的小李'
  @Local followed: boolean = false
  @Local favorited: boolean = false
  @Local liked: boolean = false
  @Local commentText: string = ''

  // 状态栏高度经验值，与 Mine 页对齐，避免顶部内容被时间/信号遮挡
  private readonly safeTop: number = 25

  private readonly contentText: string =
    '今晚操场依旧热闹，跑在第 4 道，风从耳边掠过。和夜跑团的小伙伴一起完成五公里，配速比上次快了一点。夜风很舒服，下次继续。'

  private comments: MinePostComment[] = [
    { name: '两杰', avatarText: '两', content: '第四道风景确实好，下次一起跑！' },
    { name: '小潇', avatarText: '潇', content: '配速又进步了，带带我。' }
  ]

  aboutToAppear(): void {
    const param = HMRouterMgr.getCurrentParam() as MinePostRouteParam | null
    if (param) {
      this.cover = param.img
      this.title = param.title
      this.views = param.views
      this.likes = param.likes
    }
  }

  private goBack(): void {
    HMRouterMgr.pop()
  }

  private toggleFollow(): void {
    this.followed = !this.followed
    promptAction.showToast({ message: this.followed ? '关注成功' : '已取消关注' })
  }

  private toggleFavorite(): void {
    this.favorited = !this.favorited
    promptAction.showToast({ message: this.favorited ? '收藏成功' : '已取消收藏' })
  }

  private toggleLike(): void {
    this.liked = !this.liked
    promptAction.showToast({ message: this.liked ? '点赞成功' : '已取消点赞' })
  }

  private sendComment(): void {
    const text: string = this.commentText.trim()
    if (text.length === 0) {
      return
    }
    this.commentText = ''
    promptAction.showToast({ message: '评论成功' })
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

        Image($r('app.media.touxiang'))
          .width(32)
          .height(32)
          .borderRadius(16)

        Column({ space: 2 }) {
          Text(this.authorName)
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333333')
          Text('大三')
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

          Text(this.contentText)
            .width('100%')
            .fontSize(15)
            .fontColor('#222222')
            .lineHeight(22)
            .padding({ left: 16, right: 16, top: 16, bottom: 10 })

          Text('#夜跑团召集')
            .fontSize(12)
            .fontColor('#7B4FC8')
            .backgroundColor('#F2EAFB')
            .borderRadius(14)
            .padding({ left: 10, right: 10, top: 5, bottom: 5 })
            .margin({ left: 16, top: 2, bottom: 14 })

          Divider().color('#EEEEEE').strokeWidth(1)

          Text('评论 (2)')
            .width('100%')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor('#222222')
            .padding({ left: 16, right: 16, top: 14, bottom: 6 })

          ForEach(this.comments, (item: MinePostComment) => {
            this.CommentRow(item)
          }, (item: MinePostComment) => item.name)

          Divider().color('#EEEEEE').strokeWidth(1)
        }
        .width('100%')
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
          .onSubmit(() => this.sendComment())

        Row({ space: 12 }) {
          this.ActionItem('↗', '分享', false, '#666666', () => {
            promptAction.showToast({ message: '分享功能开发中' })
          })
          this.ActionItem('▤', '评论', false, '#666666', () => {
            promptAction.showToast({ message: '评论区见' })
          })
          this.ActionItem(this.favorited ? '★' : '☆', '收藏', this.favorited, '#F5A623', () => this.toggleFavorite())
          this.ActionItem(this.liked ? '♥' : '♡', '点赞', this.liked, '#E8604C', () => this.toggleLike())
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
