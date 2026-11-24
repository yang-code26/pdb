import { HMRouter, HMRouterMgr } from '@hadss/hmrouter';
import { promptAction } from '@kit.ArkUI'
import { http } from '@kit.NetworkKit'
import { PreferencesUtil } from '@pura/harmony-utils'

const BASE_URL = 'http://10.0.2.2:8888'
const EMPTY_PARAMS: Record<string, string> = {}

interface ApiResponse<T> { code: number; msg: string; data: T }
interface DraftVO {
  channel: number
  tag: string
  title: string
  content: string
  coverUrl: string
}
interface PublishBody {
  channel: number
  tag: string
  title: string
  content: string
  coverUrl: string
}
interface PublishResult { postId: number }
interface TaskRewardResult { reward: number; coinCount: number; taskId: number; taskRecordId: number }
interface TaskRewardBody { taskCode: string }
// 后端响应都带 code 字段，归一化时只依赖这个字段
interface CodeBody { code: number }

// 社区模块无网络依赖，沿用详情页自建的 http 客户端，并带上登录 token
class ApiClient {
  // 后端成功返回 code:0，这里与 axiosUtil 保持一致统一转成 200，便于前端判断
  // 用泛型约束保证 body 一定有 code 字段，直接改即可，无需 any/unknown 强转
  private static normalize<T extends CodeBody>(body: T): T {
    if (body && body.code === 0) {
      body.code = 200
    }
    return body
  }

  static async get<T extends CodeBody>(path: string, params: Record<string, string> = EMPTY_PARAMS): Promise<T> {
    const client = http.createHttp()
    try {
      const token: string = PreferencesUtil.getSync('token', '') as string
      const header: Record<string, string> = { 'Content-Type': 'application/json', 'authorization': token }
      let url = BASE_URL + path
      const keys = Object.keys(params)
      if (keys.length > 0) {
        const pairs = keys.map((k: string) => encodeURIComponent(k) + '=' + encodeURIComponent(params[k]))
        url = url + '?' + pairs.join('&')
      }
      const response = await client.request(url, {
        method: http.RequestMethod.GET,
        header: header,
        expectDataType: http.HttpDataType.STRING,
        connectTimeout: 10000,
        readTimeout: 10000
      })
      return ApiClient.normalize<T>(JSON.parse(response.result as string) as T)
    } finally {
      client.destroy()
    }
  }

  static async post<T extends CodeBody>(path: string, body: object): Promise<T> {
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
      return ApiClient.normalize<T>(JSON.parse(response.result as string) as T)
    } finally {
      client.destroy()
    }
  }
}

class PostRepository {
  static async getDraft(): Promise<ApiResponse<DraftVO | null>> {
    return ApiClient.get<ApiResponse<DraftVO | null>>('/draft/get')
  }
  static async saveDraft(body: PublishBody): Promise<ApiResponse<null>> {
    return ApiClient.post<ApiResponse<null>>('/draft/save', body)
  }
  static async publish(body: PublishBody): Promise<ApiResponse<PublishResult>> {
    return ApiClient.post<ApiResponse<PublishResult>>('/post/publish', body)
  }

  // 发帖成功后领取「发一天跑步日记」任务金币，后端按当天防重
  static async claimPublishReward(): Promise<ApiResponse<TaskRewardResult>> {
    const body: TaskRewardBody = { taskCode: 'publish_post' }
    return ApiClient.post<ApiResponse<TaskRewardResult>>('/coin/agl/doTask', body)
  }
  static async getMyCount(): Promise<ApiResponse<number>> {
    return ApiClient.get<ApiResponse<number>>('/post/my-count')
  }
}

@HMRouter({pageUrl:"PostPage"})
// @Entry
@ComponentV2
export struct PostPage{
  @Param onBack: () => void = () => {
    HMRouterMgr.pop({ navigationId: 'mainNavId' })
  };
  @Local currentTabIndex: number = 0;       // Tabs 组件内部显示用
  @Local selectedChannel: number = -1;      // -1=未选频道，用户点击后才 >=0
  @Local selectedTag: number = -1;          // -1=未选标签
  @Local title: string = ''
  @Local content: string = ''
  @Local coverUrl: string = ''
  tabs: string[] = ['跑步日记', '校园日常', '约跑搭子', '装备', '求助'];
  // 后端 channel 枚举：1跑步日记 2约跑搭子 3装备 4求助 5其他；发布页 Tab 顺序与之不同，需显式映射
  tabToChannel: number[] = [1, 5, 2, 3, 4];
  types: string[] = ['记录打卡', '装备晒单', '约跑召集', '跑姿交流'];
  tabsController: TabsController = new TabsController();

  // 由选中的 Tab 索引换算成后端 channel 值
  private channelOf(tabIndex: number): number {
    return tabIndex >= 0 && tabIndex < this.tabToChannel.length ? this.tabToChannel[tabIndex] : 0
  }

  aboutToAppear(): void {
    const self = this
    PostRepository.getDraft().then((res: ApiResponse<DraftVO | null>) => {
      if (res.code === 200 && res.data) {
        const d = res.data as DraftVO
        promptAction.showDialog({
          title: '发现草稿',
          message: '上次有未发布的草稿，是否载入继续编辑？',
          buttons: [
            { text: '取消', color: '#666666' },
            { text: '载入草稿', color: '#C34E2C' }
          ]
        }).then((data) => {
          if (data.index === 1) {
            // 从后端 channel 反查发布页 Tab 索引
            let tabIdx = -1
            for (let i = 0; i < self.tabToChannel.length; i++) {
              if (self.tabToChannel[i] === d.channel) { tabIdx = i; break }
            }
            self.selectedChannel = tabIdx
            const tagIndex = self.types.indexOf(d.tag)
            self.selectedTag = tagIndex >= 0 ? tagIndex : -1
            self.title = d.title
            self.content = d.content
            self.coverUrl = d.coverUrl
          }
        }).catch(() => {})
      }
    }).catch(() => {})
  }

  // 组装当前表单数据
  private buildBody(channel: number, tag: string): PublishBody {
    const body: PublishBody = {
      channel: channel,
      tag: tag,
      title: this.title,
      content: this.content,
      coverUrl: this.coverUrl
    }
    return body
  }

  @Builder
  NavBar(){
    Row(){
      Text('‹').fontSize(28).fontColor('#2E3136').width(32).height(32).margin({left:20}).margin({top:25,left:30})
        .onClick(() => {HMRouterMgr.replace({navigationId:'mainNavId',pageUrl:'FindPage'})})
      Text('发布').fontSize(17).fontColor('#1F2329').margin({left:110,top:2}).margin({top:30}).textAlign(TextAlign.Center).margin({top:25,left:60})
    }.width('100%').height(44).backgroundColor('#F4F6F8')
  }

  @Builder
  TabBarItem(label: string, index: number){
    Column(){
      Text(label).fontSize(14).fontColor(this.selectedChannel === index ? '#1C2A3A' : '#A6AAB1').fontWeight(this.selectedChannel === index ? FontWeight.Medium : FontWeight.Normal).textAlign(TextAlign.Center)
      if(this.selectedChannel === index){
        Row().width(26).height(2).margin({top: 4}).backgroundColor('#B23A2E').borderRadius(1)
      }else{
        Row().width(26).height(6)
      }
    }.width('100%').height(38).justifyContent(FlexAlign.Center)
    .onClick(() => { this.selectedChannel = index })
  }

  @Builder
  TypeChips(){
    Scroll(){
      Row({space: 10}){
        ForEach(this.types,(type: string, index: number) => {
          Row(){
            Text(type).fontSize(12).fontColor(index === this.selectedTag ? '#FFFFFF' : '#666B73').fontWeight(index === this.selectedTag ? FontWeight.Medium : FontWeight.Normal).margin({top:10,left:10,right:10})
          }.height(32).padding({left: 15,right: 15}).borderRadius(16).backgroundColor(index === this.selectedTag ? '#183A5C' : '#FFFFFF').border({width: 1,color: index === this.selectedTag ? '#183A5C' : '#E4E6E9'})
          .onClick(() => { this.selectedTag = index })
        }, (type: string) => type)
      }
    }.scrollable(ScrollDirection.Horizontal).scrollBar(BarState.Off).width('100%').padding({ left: 18, right: 18 })
  }

  @Builder
  TitleInput(){
    TextInput({placeholder: '输入标题', text: this.title}).width('100%').height(50).padding({left: 16, right: 16}).fontSize(13).placeholderColor('#A8ACB2').backgroundColor(Color.White)
      .border({width: 1, color: '#E4E6E9',radius: 12})
      .onChange((value: string) => { this.title = value })
  }

  @Builder
  ContentInput(){
    Stack({alignContent: Alignment.BottomEnd}){
      TextArea({placeholder: '输入你的想法...', text: this.content}).width('100%').height(168).padding({left: 16, right: 16, top: 14, bottom: 24}).fontSize(13).placeholderColor('#A8ACB2').backgroundColor(Color.White)
        .border({width: 1, color: '#E4E6E9',radius: 12})
        .maxLength(500)
        .onChange((value: string) => { this.content = value })
      Text(this.content.length + ' / 500').fontSize(11).fontColor('#B5B8BD').margin({ right: 14, bottom: 10 })
    }.width('100%').height(168)
  }

  @Builder
  ImagePicker(){
    Column(){
      Text('+').fontSize(24).fontColor('#8B9098').fontWeight(FontWeight.Lighter)
      Text('图片').fontSize(11).fontColor('#8B9098').margin({top: 5})
    }.width(104).height(104).justifyContent(FlexAlign.Center).backgroundColor('#F8F9FA').border({width: 1,style:BorderStyle.Dashed,color: '#C8CDD3', radius: 12})
  }

  @Builder
  ChannelSelector(){
    Column(){
      Row(){
        Text('选择频道').fontSize(13).fontColor('#33383F').fontWeight(FontWeight.Medium).margin({left:10,right:120})
        Text('选择合适话题获得更多推荐 >').fontSize(11).fontColor('#A6AAB1')
      }.width('100%').height(34)

      Row().width('100%').height(1).backgroundColor('#E9EBED').margin({top:3,bottom: 16})
    }
    .width('100%')
  }

  @Builder
  BottomActions(){
    Row({ space: 16 }){
      Row(){
        Text('存草稿').fontSize(14).fontColor('#4D535B').fontWeight(FontWeight.Medium)
      }.width('38%').height(46).justifyContent(FlexAlign.Center).backgroundColor(Color.White).border({width:1,color:'#E4E6E9',radius: 23 })
      .onClick(() => { this.saveDraft() })

      Row(){
        Text('➤').fontSize(14).fontColor(Color.White).margin({right: 7})
        Text('发布创作').fontSize(14).fontColor(Color.White).fontWeight(FontWeight.Medium)
      }.width('60%').height(46).justifyContent(FlexAlign.Center).backgroundColor('#C34E2C').borderRadius(23).shadow({ radius: 12, color: '#3AC34E2C', offsetX: 0, offsetY: 5 })
      .onClick(() => { this.publish() })
    }.width('100%').padding({left: 18,right: 18})
  }

  // 存草稿：频道/标签允许为空，原样保存，下次进来可继续编辑
  private saveDraft(): void {
    const self = this
    const channel = self.selectedChannel >= 0 ? self.channelOf(self.selectedChannel) : 0
    const tag = self.selectedTag >= 0 ? self.types[self.selectedTag] : ''
    const body = self.buildBody(channel, tag)
    PostRepository.saveDraft(body).then((res: ApiResponse<null>) => {
      if (res.code === 200) {
        promptAction.showToast({ message: '草稿已保存' })
      } else {
        promptAction.showToast({ message: res.msg || '保存失败' })
      }
    }).catch(() => {
      promptAction.showToast({ message: '连不上服务器' })
    })
  }

  // 发布：频道和标签都必须选，缺任一项提示；成功后弹窗并回到发现页
  private publish(): void {
    const self = this
    if (self.selectedChannel < 0) {
      promptAction.showToast({ message: '请先选择频道' })
      return
    }
    if (self.selectedTag < 0) {
      promptAction.showToast({ message: '请先选择标签' })
      return
    }
    if (!self.content.trim()) {
      promptAction.showToast({ message: '请输入帖子内容' })
      return
    }
    const channel = self.channelOf(self.selectedChannel)
    const tag = self.types[self.selectedTag]
    const body = self.buildBody(channel, tag)
    PostRepository.publish(body).then((res: ApiResponse<PublishResult>) => {
      if (res.code !== 200) {
        promptAction.showToast({ message: res.msg || '发布失败' })
        return
      }
      // 发布成功：查询本人帖子总数，弹窗告知；同时领取发帖任务金币
      PostRepository.getMyCount().then((cntRes: ApiResponse<number>) => {
        const count = cntRes.code === 200 ? cntRes.data : 0
        // 领奖失败不影响发帖成功流程，只提示原因（后端按当天防重）
        PostRepository.claimPublishReward().then((rewardRes: ApiResponse<TaskRewardResult>) => {
          if (rewardRes.code === 200 && rewardRes.data.reward > 0) {
            promptAction.showToast({
              message: `发帖任务 +${rewardRes.data.reward}金币，余额 ${rewardRes.data.coinCount}`
            })
          }
        }).catch(() => {
          promptAction.showToast({ message: '发帖成功，金币奖励领取失败可稍后重试' })
        })
        promptAction.showDialog({
          title: '发布成功',
          message: '你的帖子已发布成功！\n你当前共发布了 ' + count + ' 条帖子，可在发现页查看。',
          buttons: [{ text: '好的', color: '#C34E2C' }]
        }).then(() => {
          self.resetForm()
          HMRouterMgr.replace({ navigationId: 'mainNavId', pageUrl: 'FindPage' })
        }).catch(() => {
          self.resetForm()
        })
      }).catch(() => {
        promptAction.showToast({ message: '发布成功' })
        self.resetForm()
      })
    }).catch(() => {
      promptAction.showToast({ message: '连不上服务器' })
    })
  }

  private resetForm(): void {
    this.title = ''
    this.content = ''
    this.coverUrl = ''
    this.selectedChannel = -1
    this.selectedTag = -1
  }

  @Builder
  PublishForm(){
    Scroll(){
      Column(){
        Text('请选择日记类型').fontSize(13).fontColor('#6B7078').width('100%').margin({bottom: 16}).padding({left: 18}).margin({bottom:-40})
        this.TypeChips()
        Column(){
          this.TitleInput()
          this.ContentInput()
          this.ImagePicker()
        }.width('100%').padding({left: 18,right: 18})
        Column(){
          this.ChannelSelector()
        }.width('100%').padding({left: 18,right: 18}).margin({top:18})
        this.BottomActions()
        Row().width('100%').height(28)
      }.width('100%')
    }.scrollBar(BarState.Off).width('100%').height('100%').backgroundColor('#F4F6F8')
  }
  build(){
    Column(){
      this.NavBar()
      Tabs({barPosition:BarPosition.Start,controller: this.tabsController }) {
        ForEach(this.tabs, (tab: string, index: number) => {
          TabContent(){
            this.PublishForm()
          }.tabBar(this.TabBarItem(tab, index)).backgroundColor('#F4F6F8')
        }, (tab: string) => tab)
      }.barMode(BarMode.Fixed).barWidth('100%').barHeight(38).layoutWeight(1).margin({top:30})
      .onChange((index: number) => {
        this.currentTabIndex = index;
        this.selectedChannel = index;
      }).backgroundColor('#F4F6F8')
    }.width('100%').height('100%').backgroundColor('#F4F6F8')
  }
}
