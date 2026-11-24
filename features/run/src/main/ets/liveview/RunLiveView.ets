import { liveViewManager } from '@kit.LiveViewKit'
import { BusinessError } from '@kit.BasicServicesKit'

/**
 * 跑步实况窗（Live View Kit）。
 *
 * 设计要点：
 * - 一张实况窗贯穿本次跑步：startLiveView → 若干次 updateLiveView → stopLiveView。
 * - 同一个 LiveView 对象缓存复用，id 固定、sequence 严格单调递增（否则系统报 1003500011）。
 * - 胶囊 + 卡片同时刷新配速/里程/时长，数据与 Run 页面共用同一份来源。
 * - 应用需开通实况窗权益且用户开关打开；未开通时 isLiveViewEnabled=false，
 *   本封装静默降级，绝不影响跑步与领奖主流程。
 */
const VIEW_ID: number = 20261124
const CAPSULE_STATUS: number = 1
const CAPSULE_BG: string = '#FF7C3AED'

/** 与 Run 页面同源的实况数据（调用方每次从 @Local 字段组装传入） */
export interface RunLiveSnapshot {
  distanceKm: string      // 例 "3.24"
  duration: string        // 例 "00:18:42"
  pace: string            // 例 "5'23\"" 或 "-'--\""
  paused: boolean
  validPace: boolean
}

export class RunLiveView {
  private view: liveViewManager.LiveView | null = null
  // capsule 在 SDK 里是 TextCapsule | TimerCapsule | ProgressCapsule 联合类型，
  // 只有 TextCapsule 有 title；单独缓存一份显式类型，避免联合类型上读写 title 编译报错。
  private capsule: liveViewManager.TextCapsule | null = null
  private sequence: number = 0
  private active: boolean = false

  /** 查询能力：应用权益 + 用户开关都就绪才返回 true */
  static async available(): Promise<boolean> {
    try {
      return await liveViewManager.isLiveViewEnabled()
    } catch (err) {
      const e = err as BusinessError
      console.error(`[RunLiveView] 能力检测失败：${e.code} ${e.message}`)
      return false
    }
  }

  /** 开始跑步：创建胶囊 + 卡片 */
  async start(snap: RunLiveSnapshot): Promise<void> {
    if (this.active) {
      return
    }
    try {
      this.sequence = 0
      const view: liveViewManager.LiveView = this.build(snap)
      await liveViewManager.startLiveView(view)
      this.view = view
      this.active = true
    } catch (err) {
      const e = err as BusinessError
      console.error(`[RunLiveView] 创建失败：${e.code} ${e.message}`)
      this.active = false
    }
  }

  /** 暂停 / 恢复 / 每秒计时 / 定位更新：统一走这里，复用同一对象并递增 sequence */
  async update(snap: RunLiveSnapshot): Promise<void> {
    if (!this.active || this.view === null) {
      return
    }
    try {
      this.sequence += 1
      this.apply(this.view, snap)
      await liveViewManager.updateLiveView(this.view)
    } catch (err) {
      const e = err as BusinessError
      console.error(`[RunLiveView] 更新失败：${e.code} ${e.message}`)
    }
  }

  /** 结束跑步：先落最终态再 stop，按 keepTime 在通知中心留存 */
  async stop(snap: RunLiveSnapshot): Promise<void> {
    if (!this.active || this.view === null) {
      return
    }
    try {
      this.sequence += 1
      this.apply(this.view, snap)
      await liveViewManager.stopLiveView(this.view)
    } catch (err) {
      const e = err as BusinessError
      console.error(`[RunLiveView] 结束失败：${e.code} ${e.message}`)
    } finally {
      this.active = false
      this.view = null
      this.capsule = null
    }
  }

  /** 页面被系统销毁时的兜底清理：无最终快照也要把实况窗收掉 */
  async stopQuietly(): Promise<void> {
    if (!this.active || this.view === null) {
      return
    }
    try {
      await liveViewManager.stopLiveView(this.view)
    } catch (err) {
      const e = err as BusinessError
      console.error(`[RunLiveView] 兜底结束失败：${e.code} ${e.message}`)
    } finally {
      this.active = false
      this.view = null
      this.capsule = null
    }
  }

  isActive(): boolean {
    return this.active
  }

  private build(snap: RunLiveSnapshot): liveViewManager.LiveView {
    const title: string = snap.paused ? '已暂停 · 户外跑步' : '户外跑步进行中'
    const capsuleTitle: string = snap.paused ? '已暂停' : `${snap.distanceKm} km`
    // ★显式 TextCapsule：SDK 的 capsule 是三类型联合，只有 TextCapsule 有 title。
    // 先构造具体类型再赋给 view.liveViewData.capsule，绕开联合类型检查。
    const capsule: liveViewManager.TextCapsule = {
      type: liveViewManager.CapsuleType.CAPSULE_TYPE_TEXT,
      status: CAPSULE_STATUS,
      backgroundColor: CAPSULE_BG,
      title: capsuleTitle,
      content: snap.paused ? '点击继续跑步' : `${snap.pace} /km`
    }
    this.capsule = capsule
    const view: liveViewManager.LiveView = {
      id: VIEW_ID,
      event: 'WORKOUT',
      sequence: this.sequence,
      isMute: true,
      liveViewData: {
        primary: {
          title: title,
          content: [
            { text: `里程 ${snap.distanceKm} km`, textColor: '#FFF1F3F5' },
            { text: `  配速 ${snap.pace}`, textColor: snap.validPace ? '#FFEDC98A' : '#FFE05C3E' },
            { text: `  用时 ${snap.duration}`, textColor: '#FFF1F3F5' }
          ],
          keepTime: 15
        },
        capsule: capsule
      }
    }
    return view
  }

  /** 原地更新同一对象的展示字段；id / event / status 保持不变 */
  private apply(view: liveViewManager.LiveView, snap: RunLiveSnapshot): void {
    view.sequence = this.sequence
    view.liveViewData.primary.title = snap.paused ? '已暂停 · 户外跑步' : '户外跑步进行中'
    view.liveViewData.primary.content = [
      { text: `里程 ${snap.distanceKm} km`, textColor: '#FFF1F3F5' },
      { text: `  配速 ${snap.pace}`, textColor: snap.validPace ? '#FFEDC98A' : '#FFE05C3E' },
      { text: `  用时 ${snap.duration}`, textColor: '#FFF1F3F5' }
    ]
    // ★用显式类型的缓存对象更新，避免 view.liveViewData.capsule.title 的联合类型报错
    if (this.capsule !== null) {
      this.capsule.title = snap.paused ? '已暂停' : `${snap.distanceKm} km`
      this.capsule.content = snap.paused ? '点击继续跑步' : `${snap.pace} /km`
    }
  }
}
