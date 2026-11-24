import { image } from '@kit.ImageKit'
import { drawing } from '@kit.ArkGraphics2D'
import { BitmapDescriptorFactory, BitmapDescriptor } from '@amap/amap_lbs_map3d'
import { BusinessError } from '@kit.BasicServicesKit'

/**
 * 高德式「我的位置」蓝色箭头图标（跑步页中心用户图标）。
 *
 * - 96×96 像素透明底：白色光晕 + 白色圆盘 + 高德蓝圆芯 + 白色导航箭头；
 * - 箭头默认指向正北（0°），图标锚点在圆心，旋转时不漂移；
 * - 方向由手机朝向 + 地图方位共同决定：
 *   首选「投影实测地理北的屏幕方向」+ 手机朝向（toMarkerAngleByNorthScreen），
 *   回退「地图 bearing - 手机朝向」（toMarkerAngle）。这样地图旋转时箭头
 *   始终指向真实地理方位，与高德导航蓝箭头行为一致。
 */
const ICON_SIZE: number = 96
const CENTER: number = ICON_SIZE / 2

export class RunnerMarkerIcon {
  private static cached: BitmapDescriptor | undefined = undefined

  /** 生成（或取缓存的）用户朝向图标；失败返回 undefined，由调用方回退默认图钉 */
  static get(): BitmapDescriptor | undefined {
    if (RunnerMarkerIcon.cached !== undefined) {
      return RunnerMarkerIcon.cached
    }
    try {
      const buffer: ArrayBuffer = new ArrayBuffer(ICON_SIZE * ICON_SIZE * 4)
      const opts: image.InitializationOptions = {
        editable: true,
        pixelFormat: image.PixelMapFormat.RGBA_8888,
        size: { height: ICON_SIZE, width: ICON_SIZE }
      }
      const pixelMap: image.PixelMap = image.createPixelMapSync(buffer, opts)
      const canvas = new drawing.Canvas(pixelMap)

      // 外圈柔光：地图上更醒目
      const halo = new drawing.Brush()
      halo.setColor({ alpha: 100, red: 255, green: 255, blue: 255 })
      canvas.attachBrush(halo)
      canvas.drawCircle(CENTER, CENTER, 44)

      // 白色圆盘 + 蓝芯
      const disc = new drawing.Brush()
      disc.setColor({ alpha: 255, red: 255, green: 255, blue: 255 })
      canvas.attachBrush(disc)
      canvas.drawCircle(CENTER, CENTER, 36)
      const core = new drawing.Brush()
      core.setColor({ alpha: 255, red: 47, green: 123, blue: 245 })
      canvas.attachBrush(core)
      canvas.drawCircle(CENTER, CENTER, 30)

      // 白色导航箭头：顶点朝正北（canvas y 向下，故顶点 y 最小）
      const arrow = new drawing.Brush()
      arrow.setColor({ alpha: 255, red: 255, green: 255, blue: 255 })
      canvas.attachBrush(arrow)
      const path = new drawing.Path()
      path.moveTo(CENTER, CENTER - 28)
      path.lineTo(CENTER + 14, CENTER + 10)
      path.lineTo(CENTER, CENTER + 1)
      path.lineTo(CENTER - 14, CENTER + 10)
      path.close()
      canvas.drawPath(path)
      canvas.detachBrush()

      const descriptor: BitmapDescriptor | undefined =
        BitmapDescriptorFactory.fromPixelMapSync(pixelMap)
      RunnerMarkerIcon.cached = descriptor
      return descriptor
    } catch (err) {
      const e = err as BusinessError
      console.error(`[RunnerMarkerIcon] 生成用户图标失败：${e.code} ${e.message}`)
      return undefined
    }
  }

  /** 地图实例重建时清缓存，避免复用上一个地图的 BitmapDescriptor 导致图标不显示 */
  static clearCache(): void {
    RunnerMarkerIcon.cached = undefined
  }

  /**
   * 计算「我的位置」Marker 的旋转角（高德 setRotateAngle：从正北起逆时针为正）。
   *
   * 本页图标使用 setFlat(false)（面对镜头、不贴地）。这类 Marker 的旋转基准是
   * 屏幕上方，且不会随地图 bearing 自动补偿：地图转多少，图标在屏幕上的朝向不变，
   * 其对应的地理方位却变了 bearing 度。所以必须把地图 bearing 补进去。
   *
   * 推导（方位角均为「正北 0°、顺时针增大」）：
   *   图标尖端在屏幕上的方向 = -rotateAngle（因为高德 rotateAngle 逆时针为正）
   *   图标尖端的地理方位   = bearing + 屏幕方向 = bearing - rotateAngle
   *   令地理方位 = 手机朝向 H  →  rotateAngle = bearing - H
   *
   * 校验：
   *   bearing=0（北朝上）、H=90（手机朝东）  → rotate=270（逆时针270=顺时针90，指屏幕右=东）✓
   *   bearing=90（东朝上）、H=90（手机朝东） → rotate=0（指屏幕上方，此时上方就是东）✓
   */
  static toMarkerAngle(headingDeg: number, mapBearingDeg: number): number {
    const h: number = Number.isFinite(headingDeg) ? headingDeg : 0
    const b: number = Number.isFinite(mapBearingDeg) ? mapBearingDeg : 0
    return ((b - h) % 360 + 360) % 360
  }

  /**
   * 兼容保留：仅按手机朝向换算（假设地图 bearing=0，北朝上）。
   * 地图可旋转的场景请改用 toMarkerAngle(heading, bearing)。
   */
  static toAmapAngle(bearingDeg: number): number {
    return RunnerMarkerIcon.toMarkerAngle(bearingDeg, 0)
  }

  /**
   * 实测方位法：已知地理北在「屏幕上」的方向角，求 Marker 的 rotateAngle。
   *
   * northScreenDeg：地理正北相对屏幕正上方的顺时针夹角（0=北就在屏幕上方，
   *   90=北在屏幕右侧）。它可由投影 API 测出，天然包含地图 bearing 且不受其
   *   正/逆时针文档歧义影响。
   *
   * 推导（全部按顺时针、屏幕上方为 0）：
   *   1) 图标要指向的屏幕方向 = northScreenDeg + heading
   *      （heading 是手机相对真北的顺时针角，真北已投影到 northScreenDeg）
   *   2) 图标画布默认尖端朝上（屏幕上方 0°）。高德 rotateAngle 从正北「逆时针」
   *      计，等价于屏幕上的「逆时针」旋转；要让画布尖端从 0° 顺时针转到目标方向，
   *      需要 rotateAngle = -目标方向（逆时针与顺时针相反）。
   *   3) 故 rotateAngle = -(northScreenDeg + heading)，归一到 [0,360)。
   *
   * 校验：北在屏幕上方(0)、手机朝东(90) → 目标 90 → rotate=270（逆时针270=顺时针90，指右）✓
   *       北在屏幕右方(90)、手机朝北(0) → 目标 90 → rotate=270（指右=地理北所在处）✓
   */
  static toMarkerAngleByNorthScreen(northScreenDeg: number, headingDeg: number): number {
    const n: number = Number.isFinite(northScreenDeg) ? northScreenDeg : 0
    const h: number = Number.isFinite(headingDeg) ? headingDeg : 0
    return ((-(n + h)) % 360 + 360) % 360
  }

  /** 两点经纬度算方位角（正北 0°、顺时针），GPS 无 direction 时兜底 */
  static bearing(fromLat: number, fromLng: number, toLat: number, toLng: number): number {
    const rad: number = Math.PI / 180
    const lat1: number = fromLat * rad
    const lat2: number = toLat * rad
    const dLng: number = (toLng - fromLng) * rad
    const y: number = Math.sin(dLng) * Math.cos(lat2)
    const x: number = Math.cos(lat1) * Math.sin(lat2) -
      Math.sin(lat1) * Math.cos(lat2) * Math.cos(dLng)
    const deg: number = Math.atan2(y, x) / rad
    return (deg + 360) % 360
  }
}
