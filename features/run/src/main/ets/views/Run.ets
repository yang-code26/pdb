import { HMRouter } from '@hadss/hmrouter'                    // 路由注解
import { promptAction, window } from '@kit.ArkUI'             // 吐司 + 窗口(取状态栏高度)
import { LocationUtil } from '@pura/harmony-utils'            // 定位库：采点、算距离、转坐标
import { geoLocationManager } from '@kit.LocationKit'         // 定位数据类型 Location
import { mapCommon } from '@kit.MapKit'                       // 仅用坐标类型（LocationUtil 转换需要）
import { RunStyle } from '../utils/RunStyle'                  // 设计规格本
import {                                                      // 高德鸿蒙地图 SDK
  AMap, MapsInitializer, MapView, MapViewComponent, MapViewManager,
  LatLng, CameraUpdateFactory, Polyline, PolylineOptions,
  Marker, MarkerOptions, BitmapDescriptorFactory              // 地图标记三件套
} from '@amap/amap_lbs_map3d'

// ===== 顶层初始化：必须在使用地图组件之前调用 =====
MapsInitializer.setApiKey('a27a7469d8a18923a3ccad81d1476a43') // 你的高德 Key

let amapInstance: AMap | null = null                          // 全局地图对象
let pendingTarget: mapCommon.LatLng | null = null             // ★首次定位点（地图异步就绪后用它对准）

// 注册地图创建回调（全局，一次）
MapViewManager.getInstance().registerMapViewCreatedCallback((mapview?: MapView, mapViewName?: string) => {
  if (!mapview) { return }
  mapview.onCreate()
  mapview.getMapAsync((map: AMap): void => {
    amapInstance = map
    // ★地图就绪后：若已拿到真实定位就对准真实位置，否则先放济南兜底
    if (pendingTarget !== null) {
      map.moveCamera(CameraUpdateFactory.newLatLngZoom(
        new LatLng(pendingTarget.latitude, pendingTarget.longitude), 17))
    } else {
      map.moveCamera(CameraUpdateFactory.newLatLngZoom(new LatLng(36.651, 117.121), 17))
    }
  })
})

// ============ 数据类 ============
export class RunRule {
  paceMinSec: number = 240                      // 配速下限 4'00"/km
  paceMaxSec: number = 600                      // 配速上限 10'00"/km
  targetKm: number = 2.0
  coinAward: number = 20
}
export class RunRecord {
  runDate: string; distanceKm: number; durationSec: number; isValid: boolean
  constructor(date: string, km: number, sec: number, valid: boolean) {
    this.runDate = date; this.distanceKm = km; this.durationSec = sec; this.isValid = valid
  }
}

@HMRouter({ pageUrl: 'runPage' })
@ComponentV2
export struct Run {

  // ===== 一、会变的数据 (@Local) =====
  @Local phase: string = 'ready'
  @Local durationSec: number = 0                // 墙钟时长（显示"总时长"）
  @Local distanceKm: number = 0                 // 总距离（公里，真实GPS累计）
  @Local instantPaceSec: number = 0             // ★实时配速（秒/公里，由GPS点算，平滑）
  @Local demoMode: boolean = false
  @Local locating: boolean = false
  @Local gpsTip: string = '定位中…'
  @Local showRecords: boolean = false
  @Local topPad: number = 0                     // ★状态栏高度(vp)，给顶部留白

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
  private readonly rule: RunRule = new RunRule()
  private polylines: Polyline[] = []
  private myMarker: Marker | null = null        // 我的位置标记（钉在真实经纬度）
  private allPoints: mapCommon.LatLng[] = []
  private lastPoint: mapCommon.LatLng | null = null
  private lastFixTime: number = 0               // ★上一个有效点的真实时间戳(ms)
  private records: RunRecord[] = []
  private locationCallback = (loc: geoLocationManager.Location): void => { this.onLocation(loc) }

  // ===== 四、生命周期 =====
  aboutToAppear(): void {                       // ★进页面：取状态栏高度 + 首次定位
    this.readStatusBarHeight()
    this.initMyLocation()
  }
  aboutToDisappear(): void {
    this.stopClock(); this.stopLocation(); this.clearPath()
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
    } catch (e) { this.gpsTip = '定位中…' }
  }

  // ===== 六、计时 + 持续定位 =====
  private startClock(): void {
    if (this.timerId !== -1) { return }
    this.timerId = setInterval(() => { this.durationSec += 1 }, 1000) // 只走墙钟，距离全靠GPS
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
  private onLocation(loc: geoLocationManager.Location): void { // ★真实点 → 距离 + 实时配速
    if (this.phase !== 'running') { return }
    if (loc.accuracy > 60) { return }            // 精度太差丢弃(室外一般5~30米)
    const raw: mapCommon.LatLng = { latitude: loc.latitude, longitude: loc.longitude }
    const gcj: mapCommon.LatLng = LocationUtil.convertCoordinateEasy(raw)
    const now = Date.now()

    if (this.lastPoint === null) {                // 兜底：没有起点就初始化
      this.lastPoint = gcj; this.lastFixTime = now; this.allPoints.push(gcj)
      return
    }
    const meters = LocationUtil.calculateDistanceEasy(
      this.lastPoint.latitude, this.lastPoint.longitude, gcj.latitude, gcj.longitude)
    if (meters > 100) { return }                  // 跳点(信号漂移)直接丢弃，不动起点
    if (meters < 0.5) { return }                  // 微小抖动忽略，等累积够再算

    const dtSec = (now - this.lastFixTime) / 1000 // ★用真实时间差，不用墙钟秒表
    if (dtSec > 0 && dtSec <= 10) {
      this.distanceKm += meters / 1000           // 距离 = 真实位移累加
      const instantPace = 1000 * dtSec / meters  // 秒/公里
      // 指数平滑，避免配速跳来跳去；首点直接采用
      this.instantPaceSec = this.instantPaceSec <= 0
        ? instantPace
        : this.instantPaceSec * 0.6 + instantPace * 0.4
      this.allPoints.push(gcj)
      this.addSegment(this.lastPoint, gcj)
    }
    this.lastPoint = gcj                          // 更新起点和时间戳
    this.lastFixTime = now
    this.updateMyMarker(gcj)                      // 图标钉到新位置
  }

  // ===== 七、高德地图：标记 + 轨迹 =====
  private updateMyMarker(point: mapCommon.LatLng): void {
    if (amapInstance === null) { return }
    const pos = new LatLng(point.latitude, point.longitude)
    if (this.myMarker === null) {
      const opts: MarkerOptions = new MarkerOptions()
      opts.setPosition(pos)
      opts.setIcon(BitmapDescriptorFactory.defaultMarker(BitmapDescriptorFactory.HUE_AZURE))
      opts.setAnchor(0.5, 1.0)
      opts.setTitle('我的位置')
      const marker: Marker | undefined = amapInstance.addMarker(opts)
      if (marker) { this.myMarker = marker }
    } else {
      this.myMarker.setPosition(pos)             // 只改位置，随地图移动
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
  private moveCamera(point: mapCommon.LatLng): void {
    if (amapInstance === null) { return }
    amapInstance.moveCamera(CameraUpdateFactory.newLatLngZoom(
      new LatLng(point.latitude, point.longitude), 17))
  }

  // ===== 八、状态机 =====
  private startRun(): void {
    this.phase = 'running'; this.startClock()
    this.instantPaceSec = 0; this.lastFixTime = Date.now() // ★起跑重置配速/时间基准
    if (this.lastPoint !== null) {                          // 起跑瞬间放一次标记
      this.updateMyMarker(this.lastPoint); this.moveCamera(this.lastPoint)
    }
    if (!this.demoMode) { this.startRealLocation() }
  }
  private pauseRun(): void {
    this.phase = 'paused'; this.stopClock(); this.stopLocation()
  }
  private resumeRun(): void {
    this.phase = 'running'; this.startClock()
    this.lastFixTime = Date.now()                           // ★继续时重置时间基准，避免暂停时长算进配速
    if (!this.demoMode) { this.startRealLocation() }
  }
  private finishRun(): void {
    this.phase = 'finished'; this.stopClock(); this.stopLocation()
    const rec = new RunRecord('11-22', this.distanceKm, this.durationSec, this.isPaceValid)
    this.records = [rec, ...this.records]
    promptAction.showToast({ message: this.isPaceValid ? '本次有效 · 可领金币' : '配速越界 · 无效' })
  }
  private resetRun(): void {
    this.stopClock(); this.stopLocation(); this.clearPath()
    this.phase = 'ready'; this.durationSec = 0; this.distanceKm = 0; this.instantPaceSec = 0
    this.allPoints = []; this.gpsTip = '定位中…'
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
          Text('✕').fontSize(16).fontColor('#9A9AA5').onClick(() => { this.showRecords = false })
        }.width('100%')
        if (this.records.length === 0) {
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
  build() {
    Stack() {
      // 1) 地图层
      if (this.demoMode) {
        Image($r('app.media.img_1')).width('100%').height('100%').objectFit(ImageFit.Cover)
      } else {
        MapViewComponent().width('100%').height('100%')
      }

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

      // 4) 模式切换小按钮
      Text(this.demoMode ? '演示' : '真机').fontSize(10).fontColor('#5A5A66')
        .padding({ left: 8, right: 8, top: 3, bottom: 3 }).borderRadius(8)
        .backgroundColor('rgba(255,255,255,0.85)')
        .position({ x: 16, y: 52 + this.topPad })  // ★也跟着状态栏下移
        .onClick(() => { this.demoMode = !this.demoMode; this.resetRun() })
    }
    .width('100%').height('100%')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
    .backgroundColor('#F5F3ED')
  }
}
