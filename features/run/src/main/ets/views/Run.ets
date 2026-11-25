import { HMRouter } from '@hadss/hmrouter'                    // 路由注解
import { promptAction, window } from '@kit.ArkUI'             // 吐司 + 窗口(取状态栏高度)
import { LocationUtil } from '@pura/harmony-utils'            // 定位库：采点、算距离、转坐标
import { geoLocationManager } from '@kit.LocationKit'         // 定位数据类型 Location
import { mapCommon } from '@kit.MapKit'                       // 仅用坐标类型（LocationUtil 转换需要）
import { RunStyle } from '../utils/RunStyle'                  // 设计规格本
import {
  claimRunReward, fetchRule, fetchRecords, fetchSummary,
  RunRuleVO, RunRecordVO, RunSummaryVO
} from '../api/RunApi'                                         // 跑步接口：领奖 + 规则 + 历史 + 统计
import { RunDevice } from '../utils/RunDevice'                 // 真机门禁：模拟器禁用并提示
import { RunnerMarkerIcon } from '../utils/RunnerMarkerIcon'   // 带朝向的图标 + 方位角换算
import { CoinStore } from '@pdb/coin'                          // 共享金币余额，所有页面同一份
import { RunHeading } from '../utils/RunHeading'               // 手机物理朝向（方向传感器 alpha）
import { RunLiveView, RunLiveSnapshot } from '../liveview/RunLiveView' // 系统级实况窗
import {                                                      // 高德鸿蒙地图 SDK
  AMap, MapsInitializer, MapView, MapViewComponent, MapViewManager,
  LatLng, CameraUpdateFactory, Polyline, PolylineOptions,
  Marker, MarkerOptions, BitmapDescriptorFactory,
  OnCameraChangeListener, CameraPosition,                      // ★地图旋转监听：箭头要补偿 bearing
  Projection, Point                                            // ★投影：实测地理北在屏幕上的方向
} from '@amap/amap_lbs_map3d'

// ===== 顶层初始化：必须在使用地图组件之前调用 =====
MapsInitializer.setApiKey('a27a7469d8a18923a3ccad81d1476a43') // 你的高德 Key

let amapInstance: AMap | null = null                          // 全局地图对象
let pendingTarget: mapCommon.LatLng | null = null             // ★首次定位点（地图异步就绪后用它对准）
const FALLBACK_POINT: mapCommon.LatLng = { latitude: 36.651, longitude: 117.121 } // 无定位时的兜底落点
let mapReadyHandler: (() => void) | null = null               // 地图就绪回调：重建 Marker（模块级，不捕获组件实例）
let mapBearingHandler: ((bearing: number) => void) | null = null // ★地图旋转回调：模块级，不捕获组件实例
let latestMapBearing: number = 0                              // ★模块级 bearing 缓存：规避回调注册时序，页面可随时读取

// 注册地图创建回调（全局，一次）
MapViewManager.getInstance().registerMapViewCreatedCallback((mapview?: MapView, mapViewName?: string) => {
  if (!mapview) { return }
  mapview.onCreate()
  mapview.getMapAsync((map: AMap): void => {
    amapInstance = map
    // 高德原生指南针按钮：地图被手势旋转时可一键回正，和参考效果一致
    const ui = map.getUiSettings()
    if (ui !== undefined) { ui.setCompassEnabled(true) }
    // ★地图旋转监听：用户双指旋转/指南针回正时，实时把 bearing 回传页面，
    //   用户图标方向需要它做补偿，否则地图一转箭头就偏离真实地理方位。
    const onCamera = (pos: CameraPosition): void => {
      if (pos === undefined) { return }
      latestMapBearing = pos.bearing                // 无条件缓存，不依赖页面回调是否已注册
      if (mapBearingHandler !== null) { mapBearingHandler(latestMapBearing) }
    }
    map.setOnCameraChangeListener(new OnCameraChangeListener(onCamera, onCamera))
    // ★地图就绪后：若已拿到真实定位就对准真实位置，否则先放济南兜底
    if (pendingTarget !== null) {
      map.moveCamera(CameraUpdateFactory.newLatLngZoom(
        new LatLng(pendingTarget.latitude, pendingTarget.longitude), 17))
    } else {
      map.moveCamera(CameraUpdateFactory.newLatLngZoom(
        new LatLng(FALLBACK_POINT.latitude, FALLBACK_POINT.longitude), 17))
    }
    // ★图标生成与地图实例绑定：地图重建时清缓存并把 Marker 引用交给页面重挂
    RunnerMarkerIcon.clearCache()
    // ★同步当前 bearing：首次进入或地图重建时拿到真实旋转角，避免箭头首帧用旧值
    const cam: CameraPosition | undefined = map.getCameraPosition()
    if (cam !== undefined) {
      latestMapBearing = cam.bearing
      if (mapBearingHandler !== null) { mapBearingHandler(latestMapBearing) }
    }
    if (mapReadyHandler !== null) { mapReadyHandler() }
  })
})

// ============ 数据类 ============
/** 配速滑动窗口的一个采样段：从上一点到本点的位移与耗时 */
class PaceSample {
  meters: number
  sec: number
  constructor(m: number, s: number) {
    this.meters = m
    this.sec = s
  }
}
export class RunRule {
  paceMinSec: number = 240                      // 配速下限 4'00"/km
  paceMaxSec: number = 600                      // 配速上限 10'00"/km
  targetKm: number = 2.0
  coinAward: number = 20
}
export class RunRecord {
  runDate: string; distanceKm: number; durationSec: number; isValid: boolean; reward: number
  constructor(date: string, km: number, sec: number, valid: boolean, reward: number = 0) {
    this.runDate = date; this.distanceKm = km; this.durationSec = sec
    this.isValid = valid; this.reward = reward
  }
}

@HMRouter({ pageUrl: 'runPage' })
@ComponentV2
export struct Run {

  // ===== 一、会变的数据 (@Local) =====
  @Local phase: string = 'ready'
  @Local durationSec: number = 0                // 墙钟时长（显示"总时长"）
  @Local distanceKm: number = 0                 // 总距离（公里，真实GPS累计）
  @Local instantPaceSec: number = 0             // ★配速（秒/公里，滑动窗口累计算，稳定）
  @Local locating: boolean = false
  @Local gpsTip: string = '定位中…'
  @Local showRecords: boolean = false
  @Local topPad: number = 0                     // ★状态栏高度(vp)，给顶部留白
  @Local headingSource: string = '罗盘'          // 朝向来源提示：罗盘 / GPS
  @Local headingDeg: number = 0                  // ★手机当前朝向（正北0°顺时针），直接驱动用户图标
  @Local mapBearingDeg: number = 0               // ★地图旋转角（bearing）：用户图标方向要补偿它才是真方位
  @Local rule: RunRule = new RunRule()            // ★规则改 @Local：启动时从后端拉取，不再写死
  @Local totalKm: number = 0                      // 累计有效里程（后端统计）
  @Local recordsLoading: boolean = false

  // ===== 二、算出来的数据 (@Computed) =====
  @Computed get distDisplay(): string {
    return this.distanceKm.toFixed(2)
  }
  @Computed get timeDisplay(): string {
    const h = Math.floor(this.durationSec / 3600)
    const m = Math.floor((this.durationSec % 3600) / 60)
    const s = this.durationSec % 60
    return h.toString().padStart(2, '0') + ':' + m.toString().padStart(2, '0') + ':' + s.toString().padStart(2, '0')
  }
  @Computed get paceDisplay(): string {         // ★用GPS算出的实时配速
    if (this.instantPaceSec <= 0) { return "-'--\"" }
    return this.formatPace(Math.round(this.instantPaceSec))
  }
  @Computed get isPaceValid(): boolean {
    if (this.instantPaceSec <= 0) { return true }
    return this.instantPaceSec >= this.rule.paceMinSec && this.instantPaceSec <= this.rule.paceMaxSec
  }

  // ===== 三、非状态字段 =====
  private timerId: number = -1
  private polylines: Polyline[] = []
  private myMarker: Marker | null = null        // 我的位置标记（钉在真实经纬度）
  private allPoints: mapCommon.LatLng[] = []
  private lastPoint: mapCommon.LatLng | null = null
  private lastFixTime: number = 0               // ★上一个有效点的真实时间戳(ms)
  private paceWindow: PaceSample[] = []         // ★配速滑动窗口（累计距离/累计时间，抗GPS抖动）
  private readonly PACE_WINDOW_METERS: number = 60    // 窗口覆盖最近约 60 米
  private readonly PACE_MIN_METERS: number = 8        // 不足 8 米不输出配速（噪声区）
  private readonly PACE_MAX_SEC: number = 1200        // 配速上限 20'00"/km，超出当异常丢弃
  private records: RunRecord[] = []
  private claiming: boolean = false                  // 领奖请求在途，防连点/防重复提交
  private canRun: boolean = RunDevice.canRun()       // 真机门禁（构造期判定一次）
  private liveView: RunLiveView = new RunLiveView()  // 实况窗能力封装
  private liveViewReady: boolean = false             // 权益 + 用户开关就绪
  private lastLiveUpdateMs: number = 0               // 实况窗节流：避免每秒都刷新
  private compassOn: boolean = false                // 方向传感器是否可用（false 则 GPS 方位角兜底）
  private locationCallback = (loc: geoLocationManager.Location): void => { this.onLocation(loc) }
  private headingCallback = (heading: number): void => { this.onHeading(heading) }

  // ===== 四、生命周期 =====
  aboutToAppear(): void {                       // ★进页面：取状态栏高度 + 首次定位
    this.readStatusBarHeight()
    this.loadRuleAndRecords()
    if (!this.canRun) {
      return
    }
    this.initMyLocation()
    // ★手机物理朝向：独立于 GPS，转身也能实时刷新图标箭头
    this.compassOn = RunHeading.start(this.headingCallback)
    this.headingSource = this.compassOn ? '罗盘' : 'GPS'
    // ★地图可能比单次定位更早/更晚就绪：就绪后无条件重挂用户图标
    mapReadyHandler = (): void => {
      if (this.myMarker !== null) { this.myMarker.remove(); this.myMarker = null }
      if (this.lastPoint === null) {
        this.lastPoint = pendingTarget !== null ? pendingTarget : FALLBACK_POINT
      }
      this.updateMyMarker(this.lastPoint)
      this.moveCamera(this.lastPoint)
    }
    // ★地图旋转桥接：地图 bearing 变化时立即刷新图标角度（双指旋转/指南针回正都会触发）
    mapBearingHandler = (bearing: number): void => {
      if (!Number.isFinite(bearing)) { return }
      this.mapBearingDeg = ((bearing % 360) + 360) % 360
      if (this.lastPoint !== null) { this.updateMyMarker(this.lastPoint) }
    }
    if (amapInstance !== null) { mapReadyHandler() } // 地图实例已存在（页面重入）立即重挂
    // ★页面重入：无论回调是否已触发，都从模块缓存读一次 bearing，避免首帧用旧值
    this.mapBearingDeg = ((latestMapBearing % 360) + 360) % 360
    RunLiveView.available().then((ok: boolean): void => {
      this.liveViewReady = ok
      if (!ok) {
        console.info('[Run] 实况窗未开通或开关关闭，已降级为页面内展示')
      }
    })
  }
  aboutToDisappear(): void {
    this.stopClock(); this.stopLocation(); this.clearPath()
    RunHeading.stop()                             // ★释放方向传感器，避免后台耗电
    mapReadyHandler = null                        // ★页面销毁后不再向旧实例挂 Marker
    mapBearingHandler = null                      // ★断开地图旋转回调，避免页面销毁后刷新
    this.liveView.stopQuietly()               // 页面销毁兜底：不留悬挂胶囊
  }

  // ===== 五、从后端拉规则与历史记录 =====
  private async loadRuleAndRecords(): Promise<void> {
    this.recordsLoading = true
    // 规则：后端失败就保留本地默认值，跑步功能不受影响
    const ruleVO: RunRuleVO | null = await fetchRule()
    if (ruleVO !== null) {
      const next: RunRule = new RunRule()
      next.paceMinSec = ruleVO.paceMinSec
      next.paceMaxSec = ruleVO.paceMaxSec
      next.targetKm = ruleVO.dailyTargetKm
      next.coinAward = ruleVO.coinAward
      this.rule = next
    }
    // 历史记录：后端持久化数据，替换原来的内存数组
    const page = await fetchRecords(0, 20)
    this.records = page.list.map((vo: RunRecordVO): RunRecord => {
      return new RunRecord(vo.runDate, vo.distanceKm, vo.durationSec, vo.isValid, vo.coinAward)
    })
    const summary: RunSummaryVO | null = await fetchSummary()
    if (summary !== null) { this.totalKm = summary.totalKm }
    this.recordsLoading = false
  }

  // ===== 五、状态栏高度 + 首次定位 =====
  private readStatusBarHeight(): void {         // ★解决文字压状态栏
    try {
      window.getLastWindow(getContext(this)).then((win: window.Window) => {
        const area = win.getWindowAvoidArea(window.AvoidAreaType.TYPE_SYSTEM)
        this.topPad = px2vp(area.topRect.height) // px → vp
      }).catch(() => { this.topPad = 24 })
    } catch (e) { this.topPad = 24 }            // 拿不到就给个兜底值
  }
  private async initMyLocation(): Promise<void> { // ★解决初始定位不准
    try {
      const grant = await LocationUtil.requestLocationPermissions()
      if (!grant) { this.gpsTip = '未授权定位'; return }
      if (!LocationUtil.isLocationEnabled()) { this.gpsTip = '请开定位开关'; return }
      const loc = await LocationUtil.getCurrentLocationEasy()   // 单次定位(WGS84)
      const raw: mapCommon.LatLng = { latitude: loc.latitude, longitude: loc.longitude }
      const gcj: mapCommon.LatLng = LocationUtil.convertCoordinateEasy(raw) // 转GCJ02
      pendingTarget = gcj                       // 存起来给地图回调用
      this.lastPoint = gcj                      // 作为轨迹起点
      this.lastFixTime = Date.now()
      this.moveCamera(gcj)                      // 若地图已就绪立即对准
      this.updateMyMarker(gcj)                  // 放蓝色图标
      this.gpsTip = '已定位'
    } catch (e) {
      this.gpsTip = '定位中…'
      // ★定位失败也要有可见图标：先落兜底点，等待下一次定位或地图就绪重挂
      if (this.lastPoint === null) {
        this.lastPoint = FALLBACK_POINT
        pendingTarget = FALLBACK_POINT
      }
    }
  }

  // ===== 六、计时 + 持续定位 =====
  private startClock(): void {
    if (this.timerId !== -1) { return }
    this.timerId = setInterval(() => {
      this.durationSec += 1                       // 只走墙钟，距离全靠GPS
      this.syncLiveView()                         // 实况窗与页面共用同一份数据
    }, 1000)
  }

  /** 从页面 @Local 字段组装实况窗快照，保证胶囊/卡片与 run 界面数字一致 */
  private snapshot(paused: boolean = false): RunLiveSnapshot {
    return {
      distanceKm: this.distDisplay,
      duration: this.timeDisplay,
      pace: this.paceDisplay,
      paused: paused,
      validPace: this.isPaceValid
    }
  }

  /** 节流同步：每秒最多一次实况窗更新（暂停/恢复/结束不走节流，立即刷新） */
  private syncLiveView(force: boolean = false): void {
    if (!this.liveViewReady || !this.liveView.isActive()) { return }
    const now: number = Date.now()
    if (!force && now - this.lastLiveUpdateMs < 900) { return }
    this.lastLiveUpdateMs = now
    this.liveView.update(this.snapshot(this.phase === 'paused'))
  }
  /**
   * ★手机物理朝向回调：由方向传感器驱动，与 GPS 位移无关。
   * 站着转身也会实时旋转图标；仅在有定位点时才需要重画 Marker。
   */
  private onHeading(heading: number): void {
    this.headingDeg = heading
    // ★立即重画用户图标：位置不变，只旋转图标本身，与地图 bearing 无关
    if (this.lastPoint !== null) {
      this.updateMyMarker(this.lastPoint)
    }
  }

  private stopClock(): void {
    if (this.timerId !== -1) { clearInterval(this.timerId); this.timerId = -1 }
  }
  private async startRealLocation(): Promise<void> {
    try {
      const grant = await LocationUtil.requestLocationPermissions()
      if (!grant) { this.gpsTip = '未授权定位'; return }
      if (!LocationUtil.isLocationEnabled()) { this.gpsTip = '请开定位开关'; return }
      const request: geoLocationManager.LocationRequest = {
        priority: geoLocationManager.LocationRequestPriority.FIRST_FIX,
        scenario: geoLocationManager.LocationRequestScenario.UNSET,
        timeInterval: 1, distanceInterval: 0, maxAccuracy: 0   // ★1秒采点，轨迹更细
      }
      LocationUtil.onLocationChange(request, this.locationCallback)
      LocationUtil.onLocationError((err: geoLocationManager.LocationError): void => {
        this.gpsTip = '定位异常 ' + err
      })
      this.locating = true; this.gpsTip = 'GPS 信号强'
    } catch (e) { this.gpsTip = '定位启动失败' }
  }
  private stopLocation(): void {
    if (this.locating) { LocationUtil.offLocationChange(); LocationUtil.offLocationError(); this.locating = false }
  }
  private onLocation(loc: geoLocationManager.Location): void { // ★真实点 → 距离 + 配速窗口
    if (this.phase !== 'running') { return }
    if (loc.accuracy > 60) { return }            // 精度太差丢弃(室外一般5~30米)
    const raw: mapCommon.LatLng = { latitude: loc.latitude, longitude: loc.longitude }
    const gcj: mapCommon.LatLng = LocationUtil.convertCoordinateEasy(raw)
    const now: number = Date.now()

    if (this.lastPoint === null) {                // 兜底：没有起点就初始化
      this.lastPoint = gcj; this.lastFixTime = now; this.allPoints.push(gcj)
      return
    }
    const meters: number = LocationUtil.calculateDistanceEasy(
      this.lastPoint.latitude, this.lastPoint.longitude, gcj.latitude, gcj.longitude)
    if (meters > 100) { return }                  // 跳点(信号漂移)直接丢弃，不动起点

    // ★朝向：罗盘可用时由传感器驱动（onHeading），这里只在罗盘不可用时用 GPS 方位角兜底。
    // 注意：即使罗盘可用，也顺便更新 GPS 方位供参考，但不覆盖 headingDeg。
    if (!this.compassOn && meters >= 0.5) {
      const gpsDir: number = (loc.direction !== undefined && loc.direction !== null)
        ? Number(loc.direction) : -1
      this.headingDeg = gpsDir >= 0
        ? gpsDir
        : RunnerMarkerIcon.bearing(
            this.lastPoint.latitude, this.lastPoint.longitude, gcj.latitude, gcj.longitude)
      // ★罗盘不可用时，GPS 方位角同样直接驱动用户图标
      this.updateMyMarker(this.lastPoint)
    }

    const dtSec: number = (now - this.lastFixTime) / 1000
    if (dtSec > 0 && dtSec <= 10) {
      // ★距离：所有真实位移都累加，不再丢弃亚米级移动（修正距离被系统性低估）
      this.distanceKm += meters / 1000
      this.allPoints.push(gcj)
      this.addSegment(this.lastPoint, gcj)
      // ★配速：把这段位移/耗时压入滑动窗口，按窗口累计量算，抗单点GPS噪声
      if (meters > 0) {
        this.paceWindow.push(new PaceSample(meters, dtSec))
        this.trimPaceWindow()
        this.recomputePace()
      }
    }
    if (dtSec > 10) {
      // GPS 中断>10秒：这段位移不计入（避免漂移污染），给用户明确提示而不是静默丢数据
      this.gpsTip = '信号中断·重新定位'
    }
    // 推进起点与时间戳：正常段计入后推进；超时段重置基准避免后续 dtSec 一直超限
    this.lastPoint = gcj
    this.lastFixTime = now
    this.updateMyMarker(gcj)                      // 图标钉到新位置 + 朝向
    this.moveCamera(gcj)                          // ★高德式跟随：用户始终在地图中心
    this.syncLiveView()                           // 里程/配速变化同步到实况窗
  }

  /** 滑动窗口裁剪：总距离超过窗口上限时，从最老的段开始丢弃 */
  private trimPaceWindow(): void {
    let total: number = 0
    for (const s of this.paceWindow) { total += s.meters }
    while (total > this.PACE_WINDOW_METERS && this.paceWindow.length > 1) {
      const old: PaceSample | undefined = this.paceWindow.shift()
      if (old !== undefined) { total -= old.meters }
    }
  }

  /**
   * ★按窗口累计量算配速：pace = 累计时间 / 累计距离 × 1000（秒/公里）。
   * 比"单段 dt/位移"稳定得多——1 秒采点的 ±5m 噪声会被 60m 窗口平均掉。
   * 单位换算：sec(秒) / meters(米) × 1000(米/公里) = 秒/公里 ✓
   */
  private recomputePace(): void {
    let totalMeters: number = 0
    let totalSec: number = 0
    for (const s of this.paceWindow) {
      totalMeters += s.meters
      totalSec += s.sec
    }
    // 样本不足：保留上一次配速，避免起步阶段数字乱跳
    if (totalMeters < this.PACE_MIN_METERS || totalSec <= 0) {
      return
    }
    const pace: number = totalSec / totalMeters * 1000
    // 不合理配速（>20'/km，含静止被误判）：不更新，等窗口积累正常数据
    if (pace <= 0 || pace > this.PACE_MAX_SEC) {
      return
    }
    this.instantPaceSec = pace
  }

  // ===== 七、高德地图：标记 + 轨迹 =====
  /**
   * ★实测「地理正北」在当前屏幕上相对屏幕正上方的顺时针角（0~360）。
   * 做法：以用户位置为起点，取正北 100 米处的点（纬度+0.0009°，经度不变），
   * 两点都用高德投影投到屏幕坐标，连线方向即"北在屏幕上朝哪"。
   * 这样得到的角度天然包含地图 bearing、旋转、倾斜，不受 SDK 文档 bearing
   * 正/逆时针歧义影响，是箭头指向真实地理方位的最可靠依据。
   * 返回 null 表示投影不可用（地图未就绪等），调用方回退到 bearing 公式。
   */
  private northScreenAngle(point: mapCommon.LatLng): number | null {
    if (amapInstance === null) { return null }
    try {
      const projection: Projection | undefined = amapInstance.getProjection()
      if (projection === undefined) { return null }
      const from = new LatLng(point.latitude, point.longitude)
      // 纬度 +0.0009° ≈ 正北 100 米；小范围内经线近似竖直，经度不变即可
      const northPoint = new LatLng(point.latitude + 0.0009, point.longitude)
      const a: Point = projection.toScreenLocationSync(from)
      const b: Point = projection.toScreenLocationSync(northPoint)
      const dx: number = b.x - a.x
      const dy: number = b.y - a.y               // 屏幕坐标 y 向下
      if (Math.abs(dx) < 0.01 && Math.abs(dy) < 0.01) { return null } // 两点重合，投影未就绪
      // atan2(dx, -dy)：屏幕上方为 0，顺时针为正 → 北点相对起点的屏幕方向
      const deg: number = Math.atan2(dx, -dy) * 180 / Math.PI
      return (deg % 360 + 360) % 360
    } catch (e) {
      return null
    }
  }

  private updateMyMarker(point: mapCommon.LatLng): void {
    if (amapInstance === null) { return }
    const pos = new LatLng(point.latitude, point.longitude)
    // ★方向 = 手机朝向 + 地图方位，让图标尖端始终指向真实地理方位：
    //   首选投影实测「地理北的屏幕方向」，回退到 bearing 公式。
    //   三种变化都会走到这里重算：手机转动(onHeading)、位移(onLocation)、地图旋转(onCamera)。
    const northScreen: number | null = this.northScreenAngle(point)
    const angle: number = northScreen !== null
      ? RunnerMarkerIcon.toMarkerAngleByNorthScreen(northScreen, this.headingDeg)
      : RunnerMarkerIcon.toMarkerAngle(this.headingDeg, this.mapBearingDeg)
    if (this.myMarker === null) {
      const opts: MarkerOptions = new MarkerOptions()
      opts.setPosition(pos)
      // 朝向图标生成失败时回退默认图钉，不影响跑步主流程
      const icon = RunnerMarkerIcon.get()
      if (icon !== undefined) {
        opts.setIcon(icon)
        opts.setAnchor(0.5, 0.5)                  // 圆心锚点：旋转/缩放不漂移
        opts.setFlat(false)                       // 始终面向镜头，箭头方向清晰
      } else {
        opts.setIcon(BitmapDescriptorFactory.defaultMarker(BitmapDescriptorFactory.HUE_AZURE))
        opts.setAnchor(0.5, 1.0)
      }
      opts.setRotateAngle(angle)
      opts.setZIndex(100)                         // 压在轨迹线之上
      opts.setVisible(true)                       // ★显式可见，避免 SDK 默认状态差异
      opts.setTitle('我的位置')
      const marker: Marker | undefined = amapInstance.addMarker(opts)
      if (marker) { this.myMarker = marker }
    } else {
      this.myMarker.setPosition(pos)             // 位置更新
      this.myMarker.setRotateAngle(angle)        // 朝向同步（原地旋转，锚点不漂移）
      this.myMarker.setVisible(true)             // ★任何状态变化后都保证可见
    }
  }
  private addSegment(from: mapCommon.LatLng, to: mapCommon.LatLng): void {
    if (amapInstance === null) { return }
    const options: PolylineOptions = new PolylineOptions()
    options.add(new LatLng(from.latitude, from.longitude))
    options.add(new LatLng(to.latitude, to.longitude))
    options.setColor(0xFF4A90F5)
    options.setWidth(8)
    const line: Polyline | undefined = amapInstance.addPolyline(options)
    if (line) { this.polylines.push(line) }
  }
  private clearPath(): void {
    for (const line of this.polylines) { line.remove() }
    this.polylines = []
    if (this.myMarker !== null) { this.myMarker.remove(); this.myMarker = null }
  }
  /** 跟随时只改中心点，保留用户手动缩放/旋转的地图视角 */
  private moveCamera(point: mapCommon.LatLng): void {
    if (amapInstance === null) { return }
    amapInstance.moveCamera(CameraUpdateFactory.newLatLng(
      new LatLng(point.latitude, point.longitude)))
  }

  // ===== 八、状态机 =====
  private startRun(): void {
    this.phase = 'running'; this.startClock()
    this.instantPaceSec = 0; this.lastFixTime = Date.now() // ★起跑重置配速/时间基准
    this.paceWindow = []                                  // ★清空上一轮配速样本
    if (this.lastPoint !== null) {                          // 起跑瞬间放一次标记
      this.updateMyMarker(this.lastPoint); this.moveCamera(this.lastPoint)
    }
    this.startRealLocation()
    if (this.liveViewReady) { this.liveView.start(this.snapshot(false)) }
  }
  private pauseRun(): void {
    this.phase = 'paused'; this.stopClock(); this.stopLocation()
    // ★暂停不清空配速窗口：保留暂停前的稳定配速，恢复后继续累积
    this.syncLiveView(true)                                 // 立即切"已暂停"，不等节流
  }
  private resumeRun(): void {
    this.phase = 'running'; this.startClock()
    // ★恢复时把起点重置到"当前位置"：暂停期间 GPS 漂移不会被算成位移
    // lastPoint 保留原轨迹点用于画线的连续性，但更新其时间为现在，让下一段 dtSec 从 0 起算
    this.lastFixTime = Date.now()
    this.startRealLocation()
    this.syncLiveView(true)                                 // 立即切回"进行中"
  }
  private async finishRun(): Promise<void> {
    if (this.claiming) { return }                       // 请求在途，忽略重复点击
    this.phase = 'finished'; this.stopClock(); this.stopLocation()

    this.liveView.stop(this.snapshot(false))               // 结束即收胶囊，最终态已落
    // 本地先做一次粗筛，不合格就不发请求；最终以服务端复核为准
    const localValid: boolean = this.isPaceValid && this.distanceKm >= this.rule.targetKm
    if (!localValid) {
      this.records = [new RunRecord(this.todayKey(), this.distanceKm, this.durationSec, false, 0), ...this.records]
      promptAction.showToast({ message: '配速或里程不达标，本次无金币' })
      return
    }

    this.claiming = true
    promptAction.showToast({ message: '正在领取奖励…' })
    // 只提交客观成绩；isValid 由后端用里程+时长自己算，端侧不参与裁决
    const resp = await claimRunReward(Number(this.distanceKm.toFixed(2)), Math.round(this.durationSec))
    this.claiming = false

    if (resp.code === 0) {
      const reward: number = resp.data.reward
      // 后端领奖事务已把跑步记录落库，这里重拉一次，保证列表与数据库一致
      this.loadRuleAndRecords()
      // 同步共享余额：首页与闪金币页立即跟随变化
      CoinStore.connect().applyTaskReward(resp.data.coinCount)
      promptAction.showToast({ message: `有效跑步 +${reward}金币，余额 ${resp.data.coinCount}` })
    } else {
      // 网络失败 / 今日已领 / 服务端复核未通过：本地不记有效，也不加币
      this.records = [new RunRecord(this.todayKey(), this.distanceKm, this.durationSec, false, 0), ...this.records]
      promptAction.showToast({ message: resp.msg && resp.msg.length > 0 ? resp.msg : '领奖失败，请稍后重试' })
    }
  }

  private todayKey(): string {
    const d: Date = new Date()
    const m: string = `${d.getMonth() + 1}`.padStart(2, '0')
    const day: string = `${d.getDate()}`.padStart(2, '0')
    return `${d.getFullYear()}-${m}-${day}`
  }
  private resetRun(): void {
    this.stopClock(); this.stopLocation(); this.clearPath()
    this.liveView.stopQuietly()                   // 重来一次前确保上一张实况窗已收
    this.phase = 'ready'; this.durationSec = 0; this.distanceKm = 0; this.instantPaceSec = 0
    this.allPoints = []; this.gpsTip = '定位中…'; this.headingDeg = 0
    this.paceWindow = []                          // ★清空配速窗口，避免上一轮样本污染
    // ★clearPath 会删 Marker，这里立刻重建，保证「再来一次」前后图标都在
    if (this.lastPoint !== null) {
      this.updateMyMarker(this.lastPoint)
      this.moveCamera(this.lastPoint)
    }
  }
  private formatPace(sec: number): string {
    return Math.floor(sec / 60) + "'" + (sec % 60).toString().padStart(2, '0') + '"'
  }

  // ===== 九、顶部标题条 =====
  @Builder TopBar() {
    Row({ space: 6 }) {
      Text('🏃').fontSize(20)
      Text('户外跑步').fontSize(19).fontWeight(500)
        .fontColor('#1A1A1F').fontFamily(RunStyle.SERIF)
      Blank()
      Row({ space: 4 }) {
        Circle({ width: 6, height: 6 }).fill(this.locating ? '#4A90F5' : '#E05C3E')
        Text(this.gpsTip).fontSize(11).fontColor('#5A5A66')
        Text('· ' + this.headingSource + ' ' + Math.round(this.headingDeg) + '°')
          .fontSize(10).fontColor('#9A9AA5')  // ★朝向来源 + 实时角度，便于真机确认传感器在更新
        Text('· 地图 ' + Math.round(this.mapBearingDeg) + '°')
          .fontSize(10).fontColor('#9A9AA5')  // ★地图 bearing：与朝向往返核对，二者共同决定箭头真方位
      }.padding({ left: 10, right: 10, top: 5, bottom: 5 })
      .borderRadius(14).backgroundColor('rgba(255,255,255,0.9)')
    }.width('100%').height(36)
  }

  // ===== 十、两侧悬浮控件 =====
  @Builder FloatingControls() {
    Row() {
      Row({ space: 8 }) {
        Stack() {
          Circle({ width: 26, height: 26 }).fill('#E8E8EE')
          Text('·').fontSize(18).fontColor('#9A9AA5')
        }
        Text('运动实况').fontSize(13).fontWeight(500).fontColor('#2B2B31')
      }.height(40).padding({ left: 8, right: 14 })
      .borderRadius(20).backgroundColor('#FFFFFF')
      .shadow({ radius: 10, color: 'rgba(0,0,0,0.10)', offsetY: 2 })
      .onClick(() => { this.showRecords = !this.showRecords })

      Blank()

      Stack() {
        Circle({ width: 44, height: 44 }).fill('#FFFFFF')
        Circle({ width: 18, height: 18 }).stroke('#2B2B31').strokeWidth(2).fill(Color.Transparent)
      }
      .shadow({ radius: 10, color: 'rgba(0,0,0,0.12)', offsetY: 2 })
      .onClick(() => { if (this.lastPoint !== null) { this.moveCamera(this.lastPoint) } })
    }.width('100%').padding({ left: 4, right: 4 })
  }

  // ===== 十一、底部数据面板 =====
  @Builder BottomPanel() {
    Column() {
      Row().width(36).height(4).borderRadius(2)
        .backgroundColor('rgba(255,255,255,0.25)').margin({ bottom: 14 })
      Row() {
        Column({ space: 4 }) {
          Text(this.distDisplay).fontSize(34).fontWeight(500)
            .fontColor('#FFFFFF').fontFamily(RunStyle.SERIF)
          Text('总距离').fontSize(12).fontColor('#9A9AA5')
        }.layoutWeight(1)
        Column({ space: 4 }) {
          Text(this.timeDisplay).fontSize(30).fontWeight(500)
            .fontColor('#FFFFFF').fontFamily('monospace')
          Text('总时长').fontSize(12).fontColor('#9A9AA5')
        }.layoutWeight(1)
        Column({ space: 4 }) {
          Text(this.paceDisplay).fontSize(30).fontWeight(500)
            .fontColor(this.isPaceValid ? '#FFFFFF' : '#E05C3E').fontFamily(RunStyle.SERIF)
          Text('实时配速').fontSize(12).fontColor('#9A9AA5')
        }.layoutWeight(1)
      }.width('100%')
      Row({ space: 16 }) {
        if (this.phase === 'ready') {
          Button('开始跑步').width('100%').height(46).borderRadius(23)
            .backgroundColor('#E05C3E').fontColor('#FFFFFF').fontSize(15).fontWeight(500)
            .onClick(() => { this.startRun() })
        } else if (this.phase === 'running') {
          Button('暂停').layoutWeight(1).height(46).borderRadius(23)
            .backgroundColor('rgba(255,255,255,0.14)').fontColor('#FFFFFF').fontSize(15)
            .onClick(() => { this.pauseRun() })
          Button('结束').layoutWeight(1).height(46).borderRadius(23)
            .backgroundColor('#E05C3E').fontColor('#FFFFFF').fontSize(15)
            .onClick(() => { this.finishRun() })
        } else if (this.phase === 'paused') {
          Button('继续').layoutWeight(1).height(46).borderRadius(23)
            .backgroundColor('#4A90F5').fontColor('#FFFFFF').fontSize(15)
            .onClick(() => { this.resumeRun() })
          Button('结束').layoutWeight(1).height(46).borderRadius(23)
            .backgroundColor('#E05C3E').fontColor('#FFFFFF').fontSize(15)
            .onClick(() => { this.finishRun() })
        } else {
          Button('再来一次').width('100%').height(46).borderRadius(23)
            .backgroundColor('#E05C3E').fontColor('#FFFFFF').fontSize(15).fontWeight(500)
            .onClick(() => { this.resetRun() })
        }
      }.width('100%').margin({ top: 16 })
    }
    .width('100%').padding({ left: 24, right: 24, top: 14, bottom: 28 })
    .borderRadius({ topLeft: 24, topRight: 24 })
    .backgroundColor('#2B2B31')
  }

  // ===== 十二、运动实况浮层 =====
  @Builder RecordsSheet() {
    if (this.showRecords) {
      Column({ space: 10 }) {
        Row() {
          Text('运动实况').fontSize(15).fontWeight(500).fontColor('#2B2B31')
          Blank()
          Text(`累计 ${this.totalKm.toFixed(1)} km`).fontSize(12).fontColor('#5A5A66')
          Text('✕').fontSize(16).fontColor('#9A9AA5').onClick(() => { this.showRecords = false })
        }.width('100%')
        if (this.recordsLoading && this.records.length === 0) {
          Text('正在加载记录…').fontSize(13).fontColor('#9A9AA5')
            .width('100%').textAlign(TextAlign.Center).padding({ top: 20, bottom: 20 })
        } else if (this.records.length === 0) {
          Text('还没有记录，开始跑步吧').fontSize(13).fontColor('#9A9AA5')
            .width('100%').textAlign(TextAlign.Center).padding({ top: 20, bottom: 20 })
        } else {
          ForEach(this.records, (r: RunRecord) => {
            Row() {
              Text(r.runDate).fontSize(12).fontColor('#5A5A66')
              Blank()
              Text(r.distanceKm.toFixed(2) + ' km').fontSize(13).fontWeight(500).fontColor('#2B2B31')
              Text(r.isValid ? '有效' : '越界').fontSize(11)
                .fontColor(r.isValid ? '#4A90F5' : '#E05C3E').margin({ left: 10 })
              Text(r.reward > 0 ? `+${r.reward}金币` : '—').fontSize(11)
                .fontColor(r.reward > 0 ? '#C08A2E' : '#9A9AA5').margin({ left: 10 })
            }.width('100%').height(34)
          }, (r: RunRecord) => r.runDate + r.durationSec)
        }
      }
      .width('calc(100% - 40vp)').padding(16).borderRadius(18)
      .backgroundColor('#FFFFFF')
      .shadow({ radius: 16, color: 'rgba(0,0,0,0.15)', offsetY: 4 })
      .position({ x: 20, y: 160 })
    }
  }

  // ===== 十三、页面整体 =====
  @Builder
  BlockedNotice() {
    Column({ space: 14 }) {
      Stack() {
        Circle({ width: 64, height: 64 }).fill('rgba(224,92,62,0.12)')
        Text('!').fontSize(30).fontWeight(500).fontColor('#E05C3E')
      }
      Text('跑步功能需在真机使用')
        .fontSize(20).fontWeight(500).fontColor('#1A1A1F')
      Text(RunDevice.blockReason())
        .fontSize(14).fontColor('#5A5A66')
        .textAlign(TextAlign.Center)
        .width('80%')
        .lineHeight(22)
      Text('连接真机后重新进入本页面即可开始跑步')
        .fontSize(12).fontColor('#9A9AA5')
    }
    .width('100%').height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor('#F5F3ED')
    .padding({ left: 24, right: 24 })
  }

  @Builder
  RunningView() {
    Stack() {
      // 1) 地图层（仅真机）
      MapViewComponent().width('100%').height('100%')

      // 2) 悬浮覆盖层（★顶部 padding = 状态栏高度，解决文字重合）
      Column() {
        Column() {
          this.TopBar()
        }.width('100%').padding({ left: 16, right: 16 }).margin({ top: 6 })

        Stack() {
        }.width('100%').layoutWeight(1).hitTestBehavior(HitTestMode.Transparent)

        this.FloatingControls()
        this.BottomPanel()
      }.width('100%').height('100%')
      .padding({ top: this.topPad })              // ★关键：避开状态栏
      .hitTestBehavior(HitTestMode.Transparent)

      // 3) 运动实况浮层
      this.RecordsSheet()

      // 4) 实况窗状态标：让用户在页面上也能确认系统级同步是否生效
      Text(this.liveViewReady ? '实况窗已就绪' : '实况窗未开通')
        .fontSize(10).fontColor(this.liveViewReady ? '#3FAE82' : '#9A9AA5')
        .padding({ left: 8, right: 8, top: 3, bottom: 3 }).borderRadius(8)
        .backgroundColor('rgba(255,255,255,0.85)')
        .position({ x: 16, y: 52 + this.topPad })  // ★也跟着状态栏下移
    }
    .width('100%').height('100%')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
    .backgroundColor('#F5F3ED')
  }

  build() {
    // 真机门禁：模拟器/预览器不渲染地图与交互，只给明确提示
    if (!this.canRun) {
      this.BlockedNotice()
    } else {
      this.RunningView()
    }
  }
}
