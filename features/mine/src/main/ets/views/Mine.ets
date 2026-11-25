import { HMRouter, HMRouterMgr } from "@hadss/hmrouter"
import { MineApi } from '../api/MineApi'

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

interface MinePostInfo {
  id: string,
  img: Resource,
  title: string,
  views: string,
  likes: string
}

interface MinePostRouteParam {
  img: Resource,
  title: string,
  views: string,
  likes: string
}
@HMRouter({pageUrl:'MinePage'})
// @Entry
@ComponentV2
export struct Mine {
  @Local currentTab: number = 0
  @Local scrollY: number = 0
  private scroller: Scroller = new Scroller()
  private MineSon1: MineSonInfo[] = [
    { icon: $r('app.media.ic_pulse_24'), value: '128', unit: 'km', label: '累计里程' },
    { icon: $r('app.media.ic_calendar_check_24'), value: '46', unit: '', label: '有效打卡' },
    { icon: $r('app.media.ic_comment_24'), value: '12', unit: '', label: '帖子' },
    { icon: $r('app.media.ic_like_24'), value: '86', unit: '', label: '获赞' }
  ]

  private entries: MineEntryInfo[] = [
    { name: '奖状墙', icon: $r('app.media.ic_cert_24'), color: '#2E5588' },
    { name: '寻宝记录', icon: $r('app.media.ic_flag_24'), color: '#B8682A' },
    { name: '本院排名', icon: $r('app.media.ic_rank_24'), color: '#2E7D63' }
  ]

  private posts: MinePostInfo[] = [
    { id: 'p1', img: $r('app.media.campus_path'), title: '第 4 道是我的', views: '2.0w', likes: '856' },
    { id: 'p2', img: $r('app.media.track_outdoor'), title: '夜跑团召集', views: '3.1w', likes: '1.2k' },
    { id: 'p3', img: $r('app.media.stadium_night'), title: '夜跑团召集', views: '3.1w', likes: '1.2k' }
  ]

  // 收藏
  private favorites: MinePostInfo[] = [
    { id: 'f1', img: $r('app.media.post_road_run'), title: '清晨六点的环校路', views: '1.5w', likes: '623' },
    { id: 'f2', img: $r('app.media.post_shoes'), title: '新鞋上脚第一天', views: '9.8k', likes: '412' }
  ]

  // 喜欢
  private likedPosts: MinePostInfo[] = [
    { id: 'l1', img: $r('app.media.post_night_run'), title: '夜跑团周三集合', views: '3.1w', likes: '1.2k' },
    { id: 'l2', img: $r('app.media.post_track_start'), title: '第 4 道是我的', views: '2.0w', likes: '856' }
  ]

  @Local currentPosts: MinePostInfo[] = []
  @Local currentId: string = ''
  @Local currentName: string = '跑友'
  // 状态栏高度（vp），写死一个经验值；收起后的顶栏靠它避开状态栏，否则昵称会和时间重叠
  private readonly safeTop: number = 25

  aboutToAppear(): void {
    this.currentPosts = this.posts
    // 昵称和 id 都调接口取真实数据（token 是随机串，不能当 id 显示）
    this.loadProfile()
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
  postCard(item: MinePostInfo) {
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
        img: item.img,
        title: item.title,
        views: item.views,
        likes: item.likes
      }
      HMRouterMgr.push({
        navigationId: 'mainNavId',
        pageUrl: 'MinePostDetailPage',
        param: param
      })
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
      if (index === 1) {
        this.currentPosts = this.favorites
      } else if (index === 2) {
        this.currentPosts = this.likedPosts
      } else {
        this.currentPosts = this.posts
      }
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
              ForEach(this.MineSon1, (item: MineSonInfo) => {
                this.statItem(item)
              }, (item: MineSonInfo) => item.label)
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
                Text('已坚持 5 天 · 超越了 78% 的同学')
                  .fontSize(11)
                  .fontColor('rgba(255,255,255,0.75)')
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)

              Row({ space: 3 }) {
                Text('32.6')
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

            Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
              ForEach(this.currentPosts, (item: MinePostInfo) => {
                Column() {
                  this.postCard(item)
                }
                .width('48.5%')
                .margin({ bottom: 10 })
              }, (item: MinePostInfo) => item.id)
            }
            .width('100%')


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
          Image($r('app.media.touxiang'))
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
  }
}
