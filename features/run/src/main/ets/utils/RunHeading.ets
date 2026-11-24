import { sensor } from '@kit.SensorServiceKit'
import { BusinessError } from '@kit.BasicServicesKit'

/**
 * 手机物理朝向（电子罗盘）封装。
 *
 * 数据源：sensor.SensorId.ORIENTATION 的 alpha 字段——九轴融合后的航向角，
 * 真北为 0°、顺时针增大（0~360），即"手机顶部指向的地理方向"。
 * 这与 GPS 的位移方位角不同：站立转身时 GPS 方向不变，但手机朝向会变。
 *
 * 关键处理：角度是环形量，359°→1° 实际只转了 2°，直接算均值会得出 180°
 * 导致图标反向猛转。故用"最短角差"做一阶低通滤波。
 */
const SMOOTH_FACTOR: number = 0.35   // 一阶低通系数，越小越稳但延迟越大

export class RunHeading {
  private static listening: boolean = false
  private static heading: number = 0       // 平滑后的航向角（正北 0°，顺时针）
  private static initialized: boolean = false
  private static callback: ((heading: number) => void) | null = null

  /** 订阅方向传感器；成功返回 true。回调频率用 'ui' 档（约 20~60Hz），足够跟手又不费电 */
  static start(callback: (heading: number) => void): boolean {
    if (RunHeading.listening) {
      RunHeading.callback = callback
      return true
    }
    try {
      const cb = (data: sensor.OrientationResponse): void => {
        const raw: number = data.alpha
        // alpha 正常 0~360；异常值直接忽略，避免图标乱转
        if (!Number.isFinite(raw) || raw < 0 || raw > 360) {
          return
        }
        RunHeading.heading = RunHeading.smooth(raw)
        if (RunHeading.callback !== null) {
          RunHeading.callback(RunHeading.heading)
        }
      }
      sensor.on(sensor.SensorId.ORIENTATION, cb, { interval: 'ui' })
      RunHeading.callback = callback
      RunHeading.listening = true
      return true
    } catch (err) {
      const e = err as BusinessError
      console.error(`[RunHeading] 方向传感器订阅失败：${e.code} ${e.message}`)
      return false
    }
  }

  /** 取消订阅。页面销毁 / 暂停跑步时调用，避免后台持续耗电 */
  static stop(): void {
    if (!RunHeading.listening) {
      return
    }
    try {
      // 不传回调则取消该传感器类型的全部监听，签名见 @ohos.sensor.d.ts off()
      sensor.off(sensor.SensorId.ORIENTATION)
    } catch (err) {
      const e = err as BusinessError
      console.error(`[RunHeading] 方向传感器取消失败：${e.code} ${e.message}`)
    }
    RunHeading.listening = false
    RunHeading.callback = null
    RunHeading.initialized = false
  }

  static isListening(): boolean {
    return RunHeading.listening
  }

  /** 取当前平滑后的航向角（正北 0°，顺时针 0~360） */
  static current(): number {
    return RunHeading.heading
  }

  /**
   * 环形角度一阶低通：先求最短角差（落在 -180~180），再按系数逼近。
   * 首帧直接采用，避免从 0° 慢慢转到真实朝向时出现明显扫圈。
   */
  private static smooth(raw: number): number {
    if (!RunHeading.initialized) {
      RunHeading.heading = raw
      RunHeading.initialized = true
      return raw
    }
    let delta: number = raw - RunHeading.heading
    if (delta > 180) {
      delta -= 360
    } else if (delta < -180) {
      delta += 360
    }
    // 小于 0.5° 的抖动忽略，静止时图标不会轻微晃动
    if (Math.abs(delta) < 0.5) {
      return RunHeading.heading
    }
    const next: number = RunHeading.heading + delta * SMOOTH_FACTOR
    RunHeading.heading = (next + 360) % 360
    return RunHeading.heading
  }
}
