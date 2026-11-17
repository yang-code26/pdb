import { RunStyle } from '../utils/RunStyle'   // 设计规格本：颜色、字体、玻璃常量

// ============================================================
// 数据类：ArkTS 要求对象有"户口"（显式声明的类）
// ============================================================

// 跑步规则（第 8 步接接口后，值改成 findRule 从服务器拉）
export class RunRule {
  paceMinSec: number = 240    // 配速下限（秒/公里）= 4'00"
  paceMaxSec: number = 600    // 配速上限 = 10'00"
  targetKm: number = 2.0      // 每日目标里程
  coinAward: number = 20      // 打卡奖励金币
}

// 单条跑步记录（先做端侧演示数据；第 8 步换成 findHistory 拉服务器数据）
export class RunRecord {
  runDate: string             // 日期，如 '11-15'
  distanceKm: number          // 里程
  durationSec: number         // 用时（秒）
  isValid: boolean            // 是否有效（配速达标 = 有效）

  constructor(runDate: string, distanceKm: number, durationSec: number, isValid: boolean) {
    this.runDate = runDate
    this.distanceKm = distanceKm
    this.durationSec = durationSec
    this.isValid = isValid
  }
}

@Preview                // 替代 @Entry：预览器可单独渲染，无 ACE 警告
@ComponentV2            // V2 状态管理，全项目统一
export struct Run {

  // ============================================================
  // 一、会变的数据（@Local：一变界面自动刷新）
  // ============================================================
  @Local durationSec: number = 0               // 用时（秒）
  @Local distanceKm: number = 0                // 本次里程（公里）
  @Local isPressed: boolean = false            // 按钮是否被按下（缩放反馈用）
  @Local btnPhase: string = 'running'          // 按钮阶段：running / success / done
  @Local listState: string = 'done'            // 记录列表状态：loading / empty / error / done
  @Local records: Array<RunRecord> = [         // 演示数据：含 1 条无效记录，展示双编码
    new RunRecord('11-14', 2.15, 1341, true),
    new RunRecord('11-13', 2.30, 1145, false), // 这条配速越界 → 无效
    new RunRecord('11-12', 2.08, 1278, true),
    new RunRecord('11-11', 2.22, 1352, true)
  ]

  private timerId: number = -1                 // 秒表定时器编号
  private flashTimerId: number = -1            // "打卡成功"绿色闪 400ms 的定时器
  private lastClickTs: number = 0              // 上次点击时间戳（防连点用）
  private readonly demoSpeedKmh: number = 8.6  // 演示速度 8.6 km/h，正式版换定位增量
  private readonly rule: RunRule = new RunRule()

  // ============================================================
  // 二、算出来的数据（@Computed：来源一变自动重算）
  // ============================================================
  @Computed
  get durationDisplay(): string {              // 724 秒 → 12'04"
    const m = Math.floor(this.durationSec / 60)
    const s = this.durationSec % 60
    return m.toString().padStart(2, '0') + "'" + s.toString().padStart(2, '0') + '"'
  }

  @Computed
  get paceDisplay(): string {                  // 424 秒/公里 → 6'29"
    if (this.distanceKm < 0.01) return "--'--\""
    return this.formatPace(Math.round(this.durationSec / this.distanceKm))
  }

  @Computed
  get isPaceValid(): boolean {                 // 配速是否在规则区间内
    if (this.distanceKm < 0.01) return true
    const p = Math.round(this.durationSec / this.distanceKm)
    return p >= this.rule.paceMinSec && p <= this.rule.paceMaxSec
  }

  @Computed
  get kcal(): number {                         // 热量估算：约 60 千卡/公里
    return Math.round(this.distanceKm * 60)
  }

  @Computed
  get progressPct(): number {                  // 目标完成百分比，封顶 100
    return Math.min(100, Math.round(this.distanceKm / this.rule.targetKm * 100))
  }

  // 普通工具方法：秒 → 6'29" 格式（给记录行复用）
  private formatPace(sec: number): string {
    return Math.floor(sec / 60) + "'" + (sec % 60).toString().padStart(2, '0') + '"'
  }

  // ============================================================
  // 三、生命周期
  // ============================================================
  aboutToAppear(): void {                      // 进页面：起秒表
    this.timerId = setInterval(() => {
      this.durationSec += 1
      this.distanceKm =
        Math.round((this.distanceKm + this.demoSpeedKmh / 3600) * 1000) / 1000
    }, 1000)
  }

  aboutToDisappear(): void {                   // 离页面：两个定时器都要清
    if (this.timerId !== -1) {
      clearInterval(this.timerId)
      this.timerId = -1
    }
    if (this.flashTimerId !== -1) {
      clearTimeout(this.flashTimerId)
      this.flashTimerId = -1
    }
  }

  // ============================================================
  // 四、打卡动作（防连点 + 停表 + 变绿回弹 + 列表联动）
  // ============================================================
  private onFinish(): void {
    const now = Date.now()                     // 防连点：800ms 内的第二次点击直接忽略
    if (now - this.lastClickTs < 800) {
      return
    }
    this.lastClickTs = now
    if (this.btnPhase !== 'running') {         // 已打卡过就不再执行
      return
    }

    clearInterval(this.timerId)                // 停表
    this.timerId = -1
    this.btnPhase = 'success'                  // 按钮变绿："打卡成功"

    // 把本次跑步插到记录列表最顶部（重新赋值数组，保证界面刷新）
    const today = new RunRecord('11-15', this.distanceKm, this.durationSec, this.isPaceValid)
    this.records = [today, ...this.records]

    this.flashTimerId = setTimeout(() => {     // 400ms 后从"成功"切到"已打卡"禁用态
      this.btnPhase = 'done'
      this.flashTimerId = -1
    }, 400)
  }

  // ============================================================
  // 五、模块一：玻璃计时牌（左里程 · 右用时 · 下排三胶囊）
  // ============================================================
  @Builder
  TimerCard() {
    Column() {
      Row() {                                  // 第一行：左"里程" 右"用时"
        Column({ space: 4 }) {
          Text('本次里程')
            .fontSize(11)
            .fontColor(RunStyle.LABEL_BLUE)
            .letterSpacing(1)
          Row({ space: 6,  }) {
            Text(this.distanceKm.toFixed(2))   // 活数据：里程 2 位小数
              .fontSize(44)                    // 全页唯一主角
              .fontWeight(700)
              .fontColor('#FFFFFF')
              .fontFamily(RunStyle.SERIF)
              .width(148)                      // 固定盒子防数字横跳
              .textAlign(TextAlign.LEFT)       // 你这套 SDK：TextAlign 是全大写家族
            Text('km')
              .fontSize(13)
              .fontColor(RunStyle.LABEL_BLUE)
              .margin({ bottom: 9 })           // 抬 9，与大数字基线对齐
          }
        }
        .alignItems(HorizontalAlign.Start)

        Blank()                                // 弹簧：把左右两栏推到两端

        Column({ space: 4 }) {
          Text('用时')
            .fontSize(11)
            .fontColor(RunStyle.LABEL_BLUE)
            .letterSpacing(1)
          Text(this.durationDisplay)           // 活数据：12'04"
            .fontSize(23)
            .fontWeight(500)
            .fontColor(RunStyle.GOLD_TEXT)     // 金色只绑成绩
            .fontFamily(RunStyle.SERIF)
        }
        .alignItems(HorizontalAlign.End)
      }
      .width('100%')

      Row({ space: 8 }) {                      // 第二行：三颗胶囊
        Text(`配速 ${this.paceDisplay}`)
          .fontSize(10.5)
          .fontColor(this.isPaceValid ? '#95DDC0' : '#F0B4A3')
          .padding({ left: 10, right: 10 })
          .height(26).borderRadius(13)
          .backgroundColor(this.isPaceValid ? 'rgba(46,125,91,0.24)' : 'rgba(180,71,46,0.24)')

        Text(`热量 ${this.kcal} kcal`)
          .fontSize(10.5)
          .fontColor('#EDC98A')
          .padding({ left: 10, right: 10 })
          .height(26).borderRadius(13)
          .backgroundColor('rgba(201,150,63,0.22)')

        Text(this.distanceKm >= this.rule.targetKm ? '已达标' : '配速达标')
          .fontSize(10.5)
          .fontColor('#F0B4A3')
          .padding({ left: 10, right: 10 })
          .height(26).borderRadius(13)
          .backgroundColor('rgba(180,71,46,0.24)')
      }
      .width('100%')
      .margin({ top: 12 })
    }
    .width('100%')
    .height(142)
    .padding({ left: 20, right: 20, top: 16, bottom: 12 })
    .borderRadius(20)
    .linearGradient({                          // 染层：斜向深靛渐变
      angle: 160,
      colors: [[RunStyle.TIMER_BG_1, 0.0], [RunStyle.TIMER_BG_2, 1.0]]
    })
    .backgroundBlurStyle(BlurStyle.COMPONENT_REGULAR, { colorMode: ThemeColorMode.DARK })
    .border({ width: 1, color: 'rgba(255,255,255,0.18)' })   // 边缘反光
  }

  // ============================================================
  // 六、模块二：目标玻璃卡（左文字 + 自制渐变进度条，右缩略图）
  // ============================================================
  @Builder
  TargetCard() {
    Row({ space: 12 }) {
      Column({ space: 6 }) {
        Text('今日目标')
          .fontSize(10.5)
          .fontColor('#C4D3DF')
          .letterSpacing(1)

        Row({ space: 6 }) {
          Text(this.rule.targetKm.toFixed(1))  // 2.0，从规则来，不写死
            .fontSize(38)                      // 第二大字
            .fontWeight(700)
            .fontColor('#FFFFFF')
            .fontFamily(RunStyle.SERIF)
          Text('km')
            .fontSize(12)
            .fontColor('#C4D3DF')
            .margin({ bottom: 8 })
        }

        Stack({ alignContent: Alignment.Start }) {   // 自制进度条：两层叠
          Row()                                // 底槽：全长半透明白
            .width('100%').height(6)
            .borderRadius(3)
            .backgroundColor('rgba(255,255,255,0.15)')
          Row()                                // 前景：宽度 = 百分比，绿→金渐变
            .width(this.progressPct + '%')
            .height(6)
            .borderRadius(3)
            .linearGradient({
              angle: 90,                       // 90 度 = 从左往右
              colors: [['#3FAE82', 0.0], ['#C9963F', 1.0]]
            })
        }
        .width('100%')

        Text(`已完成 ${this.progressPct}%`)
          .fontSize(10.5)
          .fontColor('#C4D3DF')
      }
      .layoutWeight(1)                         // 弹簧占比：占满缩略图以外的宽度
      .alignItems(HorizontalAlign.Start)

      Image($r('app.media.img_1'))       // 右侧缩略图：与底图同源
        .width(74).height(74)
        .borderRadius(14)
        .objectFit(ImageFit.Cover)
    }
    .width('100%')
    .height(112)
    .padding({ left: 18, right: 18 })
    .borderRadius(18)
    .linearGradient({                          // 白玻璃：比计时牌"轻"一档
      angle: 160,
      colors: [['rgba(255,255,255,0.18)', 0.0], ['rgba(255,255,255,0.08)', 1.0]]
    })
    .backgroundBlurStyle(BlurStyle.COMPONENT_REGULAR, { colorMode: ThemeColorMode.DARK })
    .border({ width: 1, color: 'rgba(255,255,255,0.24)' })
    .alignItems(VerticalAlign.Center)
  }

  // ============================================================
  // 七、模块三：结束打卡按钮（四态 + 防连点 + 变绿回弹）
  // ============================================================
  @Builder
  FinishButton() {
    Row() {
      Text(this.btnPhase === 'running' ? '结束打卡'
        : (this.btnPhase === 'success' ? '打卡成功' : '今天已打卡'))
      // 三阶段文案：跑步中 → 打卡成功（绿，400ms）→ 今天已打卡（禁用）
        .fontSize(15.5)
        .fontWeight(600)
        .fontColor(this.btnPhase === 'done' ? '#E3C4BA' : '#FFFFFF')
        .letterSpacing(1)
    }
    .width('100%')
    .height(48)
    .borderRadius(24)                          // 高 48 的一半 → 完全胶囊
    .justifyContent(FlexAlign.Center)          // 文字水平居中
    .linearGradient(this.btnPhase === 'running'
      ? { angle: 90, colors: [['#B4472E', 0.0], ['#D2603F', 1.0]] }   // 默认：砖红渐变
      : { angle: 90, colors: [['#B4472E', 0.0], ['#B4472E', 1.0]] })  // 非 running 时占位
    .backgroundColor(this.btnPhase === 'success' ? '#3FAE82'          // 成功：松绿
      : (this.btnPhase === 'done' ? 'rgba(227,196,186,0.18)'          // 已打卡：禁用淡底
        : 'rgba(0,0,0,0)'))                     // running：透明底，露出渐变
    .scale({ x: this.isPressed && this.btnPhase === 'running' ? 0.97 : 1.0,
      y: this.isPressed && this.btnPhase === 'running' ? 0.97 : 1.0 })
    .animation({ duration: 150 })              // 缩放/颜色变化自动做 150ms 过渡
    .onTouch((event: TouchEvent) => {          // 按下/抬起 → 缩放反馈
      if (event.type === TouchType.Down) {
        this.isPressed = true
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.isPressed = false
      }
    })
    .onClick(() => {
      if (this.btnPhase === 'running') {       // 只有 running 阶段才响应
        this.onFinish()
      }
    })
  }

  // ============================================================
  // 八、模块四：最近记录列表（标题 + 三态 + 记录行）
  // ============================================================
  @Builder
  RecordList() {
    Column({ space: 8 }) {
      Text('最近记录')
        .fontSize(15)
        .fontWeight(500)
        .fontColor('#EDF0F3')
        .fontFamily(RunStyle.SERIF)            // 区块标题用衬线，和数字一族的气质
        .width('100%')
        .margin({ top: 4 })

      if (this.listState === 'loading') {      // 态 1：骨架屏（3 条灰块）
        ForEach([1, 2, 3], (item: number) => {
          Row()
            .width('100%').height(48)
            .borderRadius(12)
            .backgroundColor('rgba(255,255,255,0.06)')
        }, (item: number) => item.toString())
      } else if (this.listState === 'empty') { // 态 2：空态一行灰字
        Row() {
          Text('还没有跑步记录，今天跑第一段吧')
            .fontSize(12)
            .fontColor('#9AA6AF')
        }
        .width('100%').height(48)
        .borderRadius(12)
        .justifyContent(FlexAlign.Center)
        .backgroundColor('rgba(255,255,255,0.08)')
        .backgroundBlurStyle(BlurStyle.COMPONENT_REGULAR, { colorMode: ThemeColorMode.DARK })
      } else if (this.listState === 'error') { // 态 3：错误 + 重试
        Column({ space: 8 }) {
          Text('记录加载失败')
            .fontSize(12)
            .fontColor('#F0B4A3')
          Text('重试')
            .fontSize(12)
            .fontColor('#95DDC0')
            .padding({ left: 14, right: 14, top: 6, bottom: 6 })
            .borderRadius(13)
            .backgroundColor('rgba(46,125,91,0.24)')
            .onClick(() => {
              this.listState = 'done'          // 演示：点重试回到有数据状态
            })
        }
        .width('100%')
        .padding({ top: 12, bottom: 12 })
        .borderRadius(12)
        .backgroundColor('rgba(255,255,255,0.08)')
      } else {                                 // 态 4：正常数据（最多显 5 条）
        ForEach(this.records.slice(0, 5), (r: RunRecord) => {
          this.RecordRow(r)
        }, (r: RunRecord) => r.runDate)
      }
    }
    .width('100%')
  }

  // 单条记录行（左状态条 + 数据 + 右状态文字）
  @Builder
  RecordRow(r: RunRecord) {
    Row({ space: 10 }) {
      Row()                                    // 左侧 3px 状态条：颜色第一重编码
        .width(3).height(26)
        .borderRadius(1.5)
        .backgroundColor(r.isValid ? '#3FAE82' : '#8B6236')

      Column({ space: 2 }) {
        Text(r.runDate)                        // 日期
          .fontSize(12)
          .fontColor('#B9C8D4')
        Text(`${r.distanceKm.toFixed(2)} km · 用时 ${this.formatPace(r.durationSec)}`)
        // 里程衬线 + 用时衬线金：记录里的数字也是"成绩"
          .fontSize(13)
          .fontWeight(500)
          .fontColor('#EDF0F3')
          .fontFamily(RunStyle.SERIF)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text(r.isValid ? '有效' : '配速越界')      // 右侧状态文字：第二重编码（色盲也能判）
        .fontSize(10)
        .fontColor(r.isValid ? '#3FAE82' : '#8B6236')
    }
    .width('100%')
    .height(48)
    .padding({ left: 12, right: 12 })
    .borderRadius(12)
    .backgroundColor(r.isValid ? 'rgba(255,255,255,0.12)' : 'rgba(255,255,255,0.09)')
    .backgroundBlurStyle(BlurStyle.COMPONENT_REGULAR, { colorMode: ThemeColorMode.DARK })
    .alignItems(VerticalAlign.Center)
  }

  // ============================================================
  // 九、模块五：底部提示条（全页最弱层级，收底不断崖）
  // ============================================================
  @Builder
  HintBar() {
    Row({ space: 10 }) {
      Image($r('app.media.img_1'))       // 34×34 小缩略图（与底图同族）
        .width(34).height(34)
        .borderRadius(8)
        .objectFit(ImageFit.Cover)
      Text('连续打卡第 3 天，明天就能解锁徽章')
        .fontSize(10.5)
        .fontColor('#B9C8D4')
        .layoutWeight(1)
    }
    .width('100%')
    .padding({ left: 12, right: 12, top: 9, bottom: 9 })
    .borderRadius(12)
    .backgroundColor('rgba(255,255,255,0.10)')
    .backgroundBlurStyle(BlurStyle.COMPONENT_REGULAR, { colorMode: ThemeColorMode.DARK })
    .alignItems(VerticalAlign.Center)
  }

  // ============================================================
  // 十、页面整体：底图 → 蒙版 → 内容列
  // ============================================================
  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      // 第 1 层（最底）：操场底图。觉得太亮就换 app.media.campus_dusk
      Image($r('app.media.img_1'))
        .objectFit(ImageFit.Cover)
        .width('100%').height('100%')
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])

      Column()                                 // 第 2 层：蒙版，压照片保文字对比度
        .width('100%').height('100%')
        .backgroundColor('rgba(10,22,35,0.55)')

      Column({ space: 12 }) {                  // 第 3 层：内容列
        Row({ space: 10 }) {                   // 顶栏：返回 + 标题
          Text('‹')                            // 返回箭头（占位，接好路由后绑 router.back()）
            .fontSize(22)
            .fontColor('#EDF0F3')
          Text('阳光跑')
            .fontSize(17)
            .fontWeight(500)
            .fontColor('#EDF0F3')
            .fontFamily(RunStyle.SERIF)
            .letterSpacing(1)
        }
        .width('100%')
        .height(32)
        .alignItems(VerticalAlign.Center)

        this.TimerCard()                       // 模块一：玻璃计时牌（含三胶囊）
        this.TargetCard()                      // 模块二：目标玻璃卡
        this.FinishButton()                    // 模块三：结束打卡按钮
        this.RecordList()                      // 模块四：最近记录列表
        this.HintBar()                         // 模块五：底部提示条
      }
      .width('100%').height('100%')
      .padding({ left: 16, right: 16, top: 20 })
    }
    .width('100%').height('100%')
    .backgroundColor(RunStyle.INK)             // 墨夜蓝兜底
  }
}
