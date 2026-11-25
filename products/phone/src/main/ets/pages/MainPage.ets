import { HMNavigation } from '@hadss/hmrouter'
import { Coin } from '@pdb/coin'
import { Community } from '@pdb/community'
import { Home } from '@pdb/home'
import { ShanXinPage, refreshUnreadBadge } from '@pdb/message'
import { Mine } from '@pdb/mine'
import { TabBarData, TabsInfo, Type } from '../model/TabBarModel'
// ===== [HDS 悬浮底栏改造 BEGIN] 新增依赖；撤销时删掉本行即可 =====
import { HdsTabs, HdsTabsController, hdsMaterial } from '@kit.UIDesignKit'
// ===== [HDS 悬浮底栏改造 END] =====

/** V1 子组件：V2 不支持 @StorageLink，用 V1 组件订阅角标数 */
@Component
struct MsgBadge {
  @StorageLink('msgUnreadTotal') count: number = 0

  build() {
    if (this.count > 0) {
      Text(this.count > 99 ? '99+' : this.count.toString())
        .fontSize(9)
        .fontColor(Color.White)
        .backgroundColor('#8E2F22')
        .borderRadius(8)
        .height(16)
        .padding({ left: 4, right: 4 })
        .textAlign(TextAlign.Center)
    }
  }
}

@Entry
@ComponentV2
struct MainPage {
  @Local currentIndex: number = 0

  // ===== [HDS 悬浮底栏改造 BEGIN] 新增状态与能力探测，不触碰任何原有逻辑 =====
  @Local matType: hdsMaterial.MaterialType = hdsMaterial.MaterialType.IMMERSIVE
  private controller: HdsTabsController = new HdsTabsController()
  // 闪信未读角标的全局轮询句柄（任何 Tab 下都刷新，不再依赖闪信页是否打开）
  private badgeTimerId: number = -1

  aboutToAppear(): void {
    try {
      // 仅探测系统材质能力：不支持沉浸光感时降级，避免低端机掉帧/发热
      if (hdsMaterial.getSystemMaterialTypes().indexOf(hdsMaterial.MaterialType.IMMERSIVE) < 0) {
        this.matType = hdsMaterial.MaterialType.NONE
      }
    } catch (e) {
      this.matType = hdsMaterial.MaterialType.NONE
    }
    this.startBadgePolling()
  }

  aboutToDisappear(): void {
    if (this.badgeTimerId !== -1) {
      clearInterval(this.badgeTimerId)
      this.badgeTimerId = -1
    }
  }

  /** 先立即刷一次，再每 15 秒轮询一次未读总数 */
  private startBadgePolling(): void {
    refreshUnreadBadge()
    if (this.badgeTimerId === -1) {
      this.badgeTimerId = setInterval(() => {
        refreshUnreadBadge()
      }, 15000)
    }
  }
  // ===== [HDS 悬浮底栏改造 END] =====

  @Builder
  tabBarBuilder(tabInfo: TabBarData) {
    Stack() {
      Column({ space: 5 }) {
        Image(this.currentIndex == tabInfo.id ? tabInfo.activeIcon : tabInfo.defaultIcon)
          .width(24)
        Text(tabInfo.title)
          .fontColor(this.currentIndex == tabInfo.id ? '#6A5CFF' : "#7d7d7d") // [HDS] 仅改选中文字色：Color.Red → 紫蓝；改回 Color.Red 即撤销
          .fontSize(10)
      }

      if (tabInfo.id == Type.Message) {
        MsgBadge()
          .align(Alignment.TopEnd)
          .offset({ x: 14, y: -2 })
      }
    }
    .width(40)
    .height(44)
  }

  build() {
    Column() {
      HMNavigation({
        navigationId:'mainNavId'
      }){
        // [HDS] Tabs → HdsTabs：仅换容器；下方 5 个 TabContent / tabBar / onChange 全部原样保留
        HdsTabs({ index: this.currentIndex, controller: this.controller }) {
          ForEach(TabsInfo, (tabInfo: TabBarData, index: number) => {
            TabContent() {
              // ===== [底部留白] 内容整体上移，避开悬浮底栏 BEGIN =====
              Column() {
                if (index == Type.Home) {
                  Home()
                }
                else if (index == Type.Community) {
                  Community()
                }
                else if (index == Type.Coin) {
                  Coin()
                }
                else if (index == Type.Message) {
                  ShanXinPage()
                }
                else if (index == Type.Mine) {
                  Mine()
                }
              }
              .width('100%')
              .height('100%')
              .padding({ bottom: 90 })
              // ===== [底部留白] 内容整体上移，避开悬浮底栏 END =====
            }
            .tabBar(this.tabBarBuilder(tabInfo))
          }, (tabInfo: TabBarData) => tabInfo.id.toString())
        }
        .onChange((index: number) => {
          this.currentIndex = index
          // 切 Tab 时顺手刷一次角标，返回闪信前就能看到新数字
          refreshUnreadBadge()
          console.log(index + '')
        })
        .barMode(BarMode.Fixed)
        .barPosition(BarPosition.End)
        // ===== [HDS 悬浮底栏改造 BEGIN] 新增/调整样式，交互逻辑未动 =====
        .vertical(false)                       // [HDS] 悬浮样式前置条件
        .barOverlap(true)                      // [HDS] 栏浮在内容之上；若底部内容被遮挡，删此行即可撤销
        .barFloatingStyle({
          barWidth: { smallWidth: 328, mediumWidth: 360, largeWidth: 400 },
          barBottomMargin: 24,
          gradientMask: { maskColor: '#66F1F3F5', maskHeight: 92 },
          lightColor: '#CC4A32E0',             // [HDS 光效加深] 仅调「拖动/滑动切换 tab」时沉浸材质投射的光晕：原 '#806A5CFF' (50% 亮紫) → 深靛紫 + 不透明度 80%，颜色更深更浓、底部更醒目；改回 '#806A5CFF' 即撤销本项。其余状态/布局/功能一律未动
          barOpacity: 0.82,
          adaptToHandedness: true,
          systemMaterialEffect: {
            materialType: this.matType,
            materialLevel: hdsMaterial.MaterialLevel.ADAPTIVE // 系统按算力自动降档
          }
        })
        .animationDuration(300)                // [HDS] 原为 0（硬切）→ 300ms 过渡；改回 0 即恢复原行为
        // ===== [HDS 悬浮底栏改造 END] =====
      }

    }
  }
}


/*
 * ╔══════════════════════════════════════════════════════════╗
 * ║  ◉  CYBER BUDDHA  //  赛博佛祖            [ 在线加持中 ] ║
 * ╠══════════════════════════════════════════════════════════╣
 * ║  佛光  [████████████████████████████████]  100%  ONLINE  ║
 * ╚══════════════════════════════════════════════════════════╝
 *
 *                    _ooOoo_
 *                   o8888888o
 *                   88" . "88
 *                   (| -_- |)
 *                   O\  =  /O
 *                ____/`---'\____
 *              .'  \\|     |//  `.
 *             /  \\|||  :  |||//  \
 *            /  _||||| -:- |||||-  \
 *            |   | \\\  -  /// |   |
 *            | \_|  ''\---/''  |   |
 *            \  .-\__  `-`  ___/-. /
 *          ___`. .'  /--.--\  `. . __
 *       ."" '<  `.___\_<|>_/___.'  >'"".
 *      | | :  `- \`.;`\ _ /`;.`/ - ` : | |
 *      \  \ `-.   \_ __\ /__ _/   .-` /  /
 * ======`-.____`-.___\_____/___.-`____.-'======
 *                    `=---='
 *          ══════  莲 花 座  ══════
 *
 *          ✧  佛 祖 保 佑  ·  永 无 B U G  ✧
 *
 * ╔══════════════════════════════════════════════════════════╗
 * ║  南无加特林菩萨  ·  编译一次过  ·  服务器长存            ║
 * ║  [ 已开光 ]   [ PING 0ms ]   [ 功德 +1 ]                 ║
 * ╚══════════════════════════════════════════════════════════╝
 */

