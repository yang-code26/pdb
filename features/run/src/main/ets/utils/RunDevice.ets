import { deviceInfo } from '@kit.BasicServicesKit'

/**
 * 运行环境判定。
 *
 * 背景：跑步页依赖真实 GPS 与高德原生地图，模拟器/预览器上既拿不到真实定位，
 * 高德 native 层也可能崩溃。因此只在真机上展示并启用跑步，
 * 非真机给出明确提示，不再退化成静态图冒充跑步。
 *
 * 官方口径：模拟器的 deviceInfo.productModel === 'emulator'（HarmonyOS FAQ）。
 * FORCE_DESKTOP 仅供本地预览 UI 调试用，答辩演示请保持 false。
 */
const FORCE_DESKTOP: boolean = false

export class RunDevice {
  /** 是否为模拟器/预览器环境 */
  static isEmulator(): boolean {
    if (FORCE_DESKTOP) {
      return true
    }
    try {
      return deviceInfo.productModel === 'emulator'
    } catch (err) {
      console.error('[RunDevice] 读取设备型号失败，按模拟器处理')
      return true
    }
  }

  /** 是否允许进入真实跑步（真机才放行） */
  static canRun(): boolean {
    return !RunDevice.isEmulator()
  }

  /** 提示文案，页面直接展示，避免各处硬编码 */
  static blockReason(): string {
    return '当前为模拟器/预览环境，跑步功能需要真实 GPS 与地图服务，请在真机上运行。'
  }
}
