import { HMRouter } from '@hadss/hmrouter'
import { common } from '@kit.AbilityKit'
import { window } from '@kit.ArkUI'
import finding from './component/finding'
import PostFloatButton from './component/postfloatbutton'

@HMRouter({ pageUrl: 'FindPage' })
@ComponentV2
export struct FindPage {
  @Local currentIndex: number = 0
  @Local topSafe: number = 0
  private tabNames: string[] = ['发现', '关注', '校园墙', '找校友']

  aboutToAppear(): void {
    const stored: number | undefined = AppStorage.get<number>('topSafeHeight')
    if (stored !== undefined && stored > 0) {
      this.topSafe = stored
    }
    // 应用是沉浸式全屏，Tab 标题栏要避开状态栏；EntryAbility 里没算到时这里再取一次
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
          console.error('[FindPage] avoid area failed: ' + JSON.stringify(err))
        }
      })
    } catch (err) {
      console.error('[FindPage] get window failed: ' + JSON.stringify(err))
    }
  }

  @Builder
  TabItem(title: string, index: number) {
    Column() {
      Text(title)
        .fontSize(this.currentIndex === index ? 18 : 16)
        .fontWeight(this.currentIndex === index ? FontWeight.Bold : FontWeight.Medium)
        .fontColor(this.currentIndex === index ? '#12213A' : '#8A94A0')

      Row()
        .width(20)
        .height(3)
        .borderRadius(2)
        .backgroundColor(this.currentIndex === index ? '#C1502E' : Color.Transparent)
        .margin({ top: 7 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.currentIndex = index
    })
  }

  // 关注 / 校园墙 / 找校友：还没接后端，给出明确的空态，而不是只飘一行标题
  @Builder
  Placeholder(title: string, desc: string) {
    Column({ space: 8 }) {
      Image($r('app.media.ic_empty')).width(76).height(76).opacity(0.75)
      Text(title).fontSize(16).fontWeight(FontWeight.Medium).fontColor('#12213A')
      Text(desc)
        .fontSize(12)
        .fontColor('#8A94A0')
        .textAlign(TextAlign.Center)
        .lineHeight(18)
        .padding({ left: 40, right: 40 })
      Button('去发现看看')
        .height(34)
        .fontSize(13)
        .fontColor(Color.White)
        .backgroundColor('#12213A')
        .borderRadius(17)
        .padding({ left: 18, right: 18 })
        .margin({ top: 8 })
        .onClick(() => {
          this.currentIndex = 0
        })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      Column() {
        Tabs({ index: this.currentIndex }) {
          ForEach(this.tabNames, (title: string, index: number) => {
            TabContent() {
              if (index === 0) {
                finding()
              } else if (index === 1) {
                this.Placeholder('还没有关注的跑友', '在发现页遇到合拍的跑友，点进主页就能关注，\n他们的新动态会出现在这里')
              } else if (index === 2) {
                this.Placeholder('校园墙还在搭建中', '之后可以在这里发校园大小事、失物招领和约练信息')
              } else {
                this.Placeholder('找校友即将上线', '很快就能按学院、年级找到一起跑步的同学')
              }
            }
            .tabBar(this.TabItem(title, index))
          }, (title: string) => title)
        }
        .barMode(BarMode.Fixed)
        .barHeight(52)
        .width('100%')
        .height('100%')
        .onChange((index: number) => {
          this.currentIndex = index
        })
      }
      .width('100%')
      .height('100%')
      .padding({ top: this.topSafe })

      // 悬浮发帖按钮：贴在底栏上方，避开卡片内容
      PostFloatButton()
        .margin({ right: 18, bottom: 22 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F4F5F7')
  }
}
