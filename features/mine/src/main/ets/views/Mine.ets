import { HMRouter, HMRouterMgr, HMRouterPathCallback } from "@hadss/hmrouter"
import { MineApi, PostVO, RunStatsVO } from '../api/MineApi'
import { MinePostData, toMinePost } from '../model/MinePostData'

interface MineSonInfo {
  icon: Resource,
  value: string,
  unit: string,
  label: string
}

interface MineEntryInfo {
  name: string,
  icon: Resource,
  color: string
}

// 详情页只需要 id，正文/标签/评论由两边共用的数据源按 id 取，保证卡片和详情一致
interface MinePostRouteParam {
  id: string,
  img: Resource,
  title: string,
  views: string,
  likes: string
}

// 六款默认头像，按 user_id 哈希分配：同一用户固定同一张，不同用户尽量分散
const DEFAULT_AVATARS: Resource[] = [
  $r('app.media.avatar_01'),
  $r('app.media.avatar_02'),
  $r('app.media.avatar_03'),
  $r('app.media.avatar_04'),
  $r('app.media.avatar_05'),
  $r('app.media.avatar_06')
]

// 累计里程保留一位小数：15.50 → 15.5，整数不补零
function formatKm(v: number): string {
  const one: number = Math.round(v * 10) / 10
  return one.toString()
}

@HMRouter({pageUrl:'MinePage'})
// @Entry
@ComponentV2
export struct Mine {
  @Local currentTab: number = 0
  @Local scrollY: number = 0
  private scroller: Scroller = new Scroller()
  // 顶部四个统计数字：初始 0，进页面后从 /user/run-stats 拉真实值覆盖
  @Local stats: MineSonInfo[] = [
    { icon: $r('app.media.ic_pulse_24'), value: '0', unit: 'km', label: '累计里程' },
    { icon: $r('app.media.ic_calendar_check_24'), value: '0', unit: '', label: '有效打卡' },
    { icon: $r('app.media.ic_comment_24'), value: '0', unit: '', label: '帖子' },
    { icon: $r('app.media.ic_like_24'), value: '0', unit: '', label: '获赞' }
  ]

  private entries: MineEntryInfo[] = [
    { name: '奖状墙', icon: $r('app.media.ic_cert_24'), color: '#2E5588' },
    { name: '寻宝记录', icon: $r('app.media.ic_flag_24'), color: '#B8682A' },
    { name: '本院排名', icon: $r('app.media.ic_rank_24'), color: '#2E7D63' }
  ]

  // 帖子数据全部来自后端：帖子 / 收藏 / 喜欢 各一个接口，切 Tab 时按需拉取
  @Local currentPosts: MinePostData[] = []
  @Local myPosts: MinePostData[] = []
  @Local myFavorites: MinePostData[] = []
  @Local myLikes: MinePostData[] = []
  @Local postLoading: boolean = false
  // 本周运动周报：里程、打卡天数、超过多少比例的同学，都从 /user/run-stats 来
  @Local weekKm: string = '0.0'
  @Local weekDays: number = 0
  @Local beatPercent: number = 0
  @Local currentId: string = ''
  @Local currentName: string = '跑友'
  // 默认头像：按 user_id 稳定分配，不同用户不同图、同一用户每次登录同一张
  @Local currentAvatar: Resource = $r('app.media.avatar_06')
  // 状态栏高度（vp），写死一个经验值；收起后的顶栏靠它避开状态栏，否则昵称会和时间重叠
  private readonly safeTop: number = 25

  aboutToAppear(): void {
    // 昵称和 id 都调接口取真实数据（token 是随机串，不能当 id 显示）
    this.loadProfile()
    this.loadStats()
    this.loadTab(0)
  }

  // 首次显示由 aboutToAppear 负责，之后才由可见性变化触发刷新，
  // 否则进页面本来就会请求一遍，再触发一次等于白跑一趟
  private firstShow: boolean = true

  // 静默刷新资料、统计和当前 Tab：不显示"加载中"，避免页面闪一下
  private refreshQuietly(): void {
    this.loadProfile()
    this.loadStats()
    this.loadTab(this.currentTab, true)
  }

  // 底部 Tab 切回来时刷新：从社区收藏了新帖、刚跑完步，切回「我的」就能看到最新数字。
  // 首次显示由 aboutToAppear 负责，这里跳过，否则进页面会白请求一遍。
  private refreshOnShow(): void {
    if (this.firstShow) {
      this.firstShow = false
      return
    }
    this.refreshQuietly()
  }

  // 四个统计数字：里程和打卡来自 lyf_run_record，帖子数和获赞来自 ljh_post
  async loadStats(): Promise<void> {
    try {
      const res = await MineApi.getRunStats()
      if (res.code === 200 && res.data) {
        const s: RunStatsVO = res.data
        const list: MineSonInfo[] = [
          { icon: $r('app.media.ic_pulse_24'), value: formatKm(s.totalKm), unit: 'km', label: '累计里程' },
          {
            icon: $r('app.media.ic_calendar_check_24'),
            value: s.validCount.toString(),
            unit: '',
            label: '有效打卡'
          },
          { icon: $r('app.media.ic_comment_24'), value: s.postCount.toString(), unit: '', label: '帖子' },
          { icon: $r('app.media.ic_like_24'), value: s.likeCount.toString(), unit: '', label: '获赞' }
        ]
        this.stats = list
        // 周报卡片跟着一起填，避免上面写 15.5 km、下面写 32.6 km 这种自相矛盾
        this.weekKm = s.weekKm.toFixed(1)
        this.weekDays = s.weekDays
        this.beatPercent = s.beatPercent
      }
    } catch (err) {
      console.error('[Mine] 加载统计数据失败，保留 0：' + JSON.stringify(err))
    }
  }

  // 按 Tab 拉对应接口：0 我发布的 1 我收藏的 2 我点赞的
  // silent = true 时不显示"加载中"，用于从详情页返回后的静默刷新，避免页面闪一下
  async loadTab(index: number, silent: boolean = false): Promise<void> {
    if (!silent) {
      this.postLoading = true
    }
    try {
      if (index === 1) {
        const res = await MineApi.getMyFavorites()
        if (res.code === 200 && res.data) {
          const list: MinePostData[] = res.data.map((vo: PostVO): MinePostData => toMinePost(vo))
          this.myFavorites = list
        }
        this.currentPosts = this.myFavorites
      } else if (index === 2) {
        const res = await MineApi.getMyLikes()
        if (res.code === 200 && res.data) {
          const list: MinePostData[] = res.data.map((vo: PostVO): MinePostData => toMinePost(vo))
          this.myLikes = list
        }
        this.currentPosts = this.myLikes
      } else {
        const res = await MineApi.getMyPosts()
        if (res.code === 200 && res.data) {
          const list: MinePostData[] = res.data.map((vo: PostVO): MinePostData => toMinePost(vo))
          this.myPosts = list
        }
        this.currentPosts = this.myPosts
      }
    } catch (err) {
      console.error('[Mine] 加载帖子失败，保留上次结果：' + JSON.stringify(err))
    }
    this.postLoading = false
  }

  // 空列表时的提示语，按 Tab 给不同说法
  private emptyHint(): string {
    if (this.currentTab === 1) {
      return '在社区看到喜欢的帖子，点收藏就会出现在这里'
    }
    if (this.currentTab === 2) {
      return '点过赞的帖子都会收在这里'
    }
    return '还没有发过帖子，去社区记一条吧'
  }

  async loadProfile(): Promise<void> {
    try {
      const result = await MineApi.getProfile()
      if (result.code === 200 && result.data) {
        if (result.data.nickName !== undefined && result.data.nickName.length > 0) {
          this.currentName = result.data.nickName
        }
        // 显示 8 位 user_id（由后端按手机号稳定生成，同一账号每次登录都一致）
        if (result.data.user_id !== undefined && result.data.user_id.length > 0) {
          this.currentId = result.data.user_id
          // 用整个 user_id 做哈希再取模，保证六款头像分得匀
          let h: number = 0
          for (let i = 0; i < this.currentId.length; i++) {
            h = (h * 31 + this.currentId.charCodeAt(i)) % 1000000
          }
          this.currentAvatar = DEFAULT_AVATARS[h % DEFAULT_AVATARS.length]
        }
      }
    } catch (err) {
      console.error('[Mine] 加载昵称失败，保留默认值：' + JSON.stringify(err))
    }
  }

  private folded(): number {
    let t: number = this.scrollY / 90
    if (t < 0) {
      t = 0
    }
    if (t > 1) {
      t = 1
    }
    return t
  }

  private mix(from: number, to: number): number {
    return from + (to - from) * this.folded()
  }

  @Builder
  statItem(item: MineSonInfo) {
    Column() {
      Image(item.icon)
        .width(24)
        .height(24)
        .margin({ bottom: 5 })
      Row() {
        Text(item.value)
          .fontSize(21)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1B3357')
        Text(item.unit)
          .fontSize(10)
          .fontColor('#5B7395')
          .margin({ left: 1 })
      }
      Text(item.label)
        .fontSize(11)
        .fontColor('#6B7F9B')
        .margin({ top: 6 })
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  entryItem(item: MineEntryInfo) {
    Row() {
      Image(item.icon)
        .width(18)
        .height(18)
        .fillColor(item.color)
      Text(item.name)
        .fontSize(14)
        .fontColor('#33445C')
        .margin({ left: 5 })
    }
    .layoutWeight(1)
    .height(40)
    .justifyContent(FlexAlign.Center)
    .backgroundColor('#FFFFFF')
    .borderRadius(13)
    .border({ width: 1, color: '#EEF1F5' })
    .margin({ right: 10 })
  }

  @Builder
  postCard(item: MinePostData) {
    Column() {
      Image(item.img)
        .width('100%')
        .height(95)
        .objectFit(ImageFit.Cover)
      Column({space:8}) {
        Text(item.title)
          .fontSize(12)
          .fontColor('#1A2A40')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Row() {
          Text(item.views + ' 浏览')
            .fontSize(10)
            .fontColor('#98A4B5')
          Blank()
          Image($r('app.media.ic_like_24'))
            .width(12)
            .height(12)
            .fillColor('#98A4B5')
          Text(item.likes)
            .fontSize(10)
            .fontColor('#98A4B5')
            .margin({ left: 3 })
        }
        .width('100%')
      }
      .padding(10)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .backgroundColor('#FFFFFF')
    .borderRadius(14)
    .border({ width: 1, color: '#EEF1F5' })
    .onClick(() => {
      const param: MinePostRouteParam = {
        id: item.id,
        img: item.img,
        title: item.title,
        views: item.views,
        likes: item.likes
      }
      // 从详情页返回时刷一遍：里面可能取消收藏、发了评论，卡片和 Tab 里的数字要跟上
      const callback: HMRouterPathCallback = {
        onResult: () => {
          this.refreshQuietly()
        }
      }
      HMRouterMgr.push({
        navigationId: 'mainNavId',
        pageUrl: 'MinePostDetailPage',
        param: param
      }, callback)
    })
  }

  @Builder
  tabItem(title: string, index: number) {
    Column() {
      Text(title)
        .fontSize(14)
        .fontColor(this.currentTab === index ? '#1B3357' : '#8A98AC')
        .fontWeight(this.currentTab === index ? FontWeight.Bold : FontWeight.Normal)
      if (this.currentTab === index) {
        Row()
          .width(22)
          .height(3)
          .borderRadius(3)
          .backgroundColor('#D9603B')
          .margin({ top: 4 })
      }
    }
    .margin({ right: 28 })
    .onClick(() => {
      this.currentTab = index
      this.loadTab(index)
    })
  }
  build() {
    Stack({ alignContent: Alignment.Top }) {
      Image($r('app.media.campus_dusk'))
        .width('100%')
        .height(250)
        .objectFit(ImageFit.Cover)
      Scroll(this.scroller) {
        Column() {
            Row()
              .width('100%')
              .height(215)
          Column({space:15}) {
            Row() {
              ForEach(this.stats, (item: MineSonInfo) => {
                this.statItem(item)
              }, (item: MineSonInfo) => item.label + item.value)
            }
            .width('100%')
            .padding({
              left: 10,
              right: 10,
              top: 14
            })

            Divider()
              .color('#D9603B')
              .strokeWidth(2)
            Row() {
              ForEach(this.entries, (item: MineEntryInfo) => {
                this.entryItem(item)
              }, (item: MineEntryInfo) => item.name)
            }
            .width('100%')
            Row({ space: 12 }) {
              Row() {
                Image($r('app.media.ic_chart_24'))
                  .width(28)
                  .height(28)
                  .fillColor(Color.White)
              }
              .width(36)
              .height(36)
              .borderRadius(10)
              .backgroundColor('rgba(255,255,255,0.16)')
              .justifyContent(FlexAlign.Center)
              Column({ space: 3 }) {
                Text('本周运动周报')
                  .fontSize(13)
                  .fontColor(Color.White)
                  .fontWeight(FontWeight.Medium)
                Text('本周打卡 ' + this.weekDays + ' 天 · 超越了 ' + this.beatPercent + '% 的同学')
                  .fontSize(11)
                  .fontColor('rgba(255,255,255,0.75)')
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)

              Row({ space: 3 }) {
                Text(this.weekKm)
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Color.White)
                Text('km')
                  .fontSize(10)
                  .fontColor('rgba(255,255,255,0.75)')
              }
            }
            .width('100%')
            .height(60)
            .padding({ left: 15, right: 15 })
            .borderRadius(14)
            .backgroundColor('#2E5486')

            Row() {
              this.tabItem('帖子', 0)
              this.tabItem('收藏', 1)
              this.tabItem('喜欢', 2)
            }
            .width('100%')
            .border({ width: { bottom: 1 }, color: '#E9EDF1' })

            if (this.postLoading) {
              Column() {
                Text('加载中…')
                  .fontSize(13)
                  .fontColor('#98A4B5')
              }
              .width('100%')
              .padding({ top: 30, bottom: 30 })
            } else if (this.currentPosts.length === 0) {
              Column({ space: 6 }) {
                Text('这里还是空的')
                  .fontSize(13)
                  .fontColor('#7B8CA6')
                Text(this.emptyHint())
                  .fontSize(11)
                  .fontColor('#A8B4C4')
                  .textAlign(TextAlign.Center)
              }
              .width('100%')
              .padding({ left: 20, right: 20, top: 30, bottom: 30 })
            } else {
              Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
                ForEach(this.currentPosts, (item: MinePostData) => {
                  Column() {
                    this.postCard(item)
                  }
                  .width('48.5%')
                  .margin({ bottom: 10 })
                }, (item: MinePostData) => item.id)
              }
              .width('100%')
            }


            Row({ space: 15 }) {
              Button('设置')
                .fontSize(14)
                .fontColor('#44546B')
                .layoutWeight(1)
                .backgroundColor('#ffcbd0d6')
                .onClick(() => {
                  HMRouterMgr.push({
                    navigationId: 'mainNavId',
                    pageUrl: 'SetPage'
                  })
                })
              Button('运动安全告知')
                .fontSize(14)
                .fontColor('#44546B')
                .layoutWeight(1)
                .backgroundColor('#ffcbd0d6')
                .onClick(() => {
                  HMRouterMgr.push({
                    navigationId: 'mainNavId',
                    pageUrl: 'SportSafetyNoticePage'
                  })
                })
            }
            .width('100%')
            .height(40)
          }
          .width('100%')
          .backgroundColor('#FFFFFF')
          .borderRadius({ topLeft: 22, topRight: 22 })
          .padding({ left: 16, right: 16, top: 6, bottom: 24 })
          .margin({ top: -22 })
        }
        .width('100%')
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)
      .onDidScroll(() => {
        this.scrollY = this.scroller.currentOffset().yOffset
      })
      Stack({ alignContent: Alignment.Top }) {
        Row()
          .width('100%')
          .height(50 + this.safeTop)
          .backgroundColor('#FFFFFF')
          .opacity(this.folded())

        Row({ space: 5 }) {
          Image(this.currentAvatar)
            .width(this.mix(65, 35))
            .height(this.mix(65, 35))
            .borderRadius(this.mix(33, 17))
            .border({ width: this.mix(3, 1), color: Color.White })
          Column() {
            Text(this.currentName)
              .fontSize(this.mix(20, 15))
              .fontWeight(FontWeight.Bold)
              .fontColor('#1B3357')
            Text('ID ' + this.currentId)
              .fontSize(this.mix(12, 10))
              .fontColor('#3E5678')
              .margin({ top: this.mix(5, 1) })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .height(this.mix(215, 50 + this.safeTop))
        .padding({ left: 20, right: 20, top: this.mix(40, this.safeTop) })
      }
      .width('100%')
      .hitTestBehavior(HitTestMode.Transparent)
      Button(){
        Image($r('app.media.ic_chevron_up_white_24'))
          .width(20)
          .height(20)
      }
        .width(40)
        .height(40)
        .position({bottom:100,right:15})
        .type(ButtonType.Circle)
        .backgroundColor('#2E5486')
        .shadow({ radius: 10, color: 'rgba(22,50,79,0.28)', offsetY: 3 })
        .opacity(this.scrollY > 60 ? 1 : 0)
        .hitTestBehavior(this.scrollY > 60 ? HitTestMode.Default : HitTestMode.None)
        .onClick(() => {
          this.scroller.scrollTo({
            xOffset:0,
            yOffset:0,
            animation:{duration:300,curve:Curve.Ease}
          })
        })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F4F5F7')
    .clip(true)
    // 整页可见性：从详情页返回、从别的底部 Tab 切回来时，可见比例会从 0 跳到 1，
    // 借这个时机把统计和当前 Tab 的列表重新拉一遍，数字才不会停在旧值
    .onVisibleAreaChange([0.0, 1.0], (isVisible: boolean, ratio: number) => {
      if (isVisible && ratio >= 1.0) {
        this.refreshOnShow()
      }
    })
  }
}
