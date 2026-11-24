import { HMRouter, HMRouterMgr } from "@hadss/hmrouter";
import { IBestButton } from "@ibestservices/ibest-ui";
import lottie, { AnimationItem } from "@ohos/lottie";
import { CoinStore } from '../common/CoinStore'; // ★★ 改动1：引入 Store

// ★★ 改动2：九宫格配置常量（放 struct 外，不占状态）
const RING: number[] = [0,1,2,5,8,7,6,3]; // 外圈顺时针跳格顺序，跳过中间 4
const PRIZES: string[] = ['跑鞋券','电影券','金币翻倍','补签卡','抽奖','校园周边券','+8金币','外卖券','谢谢参与'];
const EMOJI: string[] = ['👟','🎬','💰','📅','✨','🎁','🪙','🛵','🍀'];
const ODDS: string[] = ['5%','5%','10%','6%','','6%','34%','6%','28%'];

@HMRouter({ pageUrl:'XunbaoPage' })
@ComponentV2
export struct XunbaoPage {
  @Local store: CoinStore = CoinStore.connect(); // ★★ 改动3：连接全局 Store

  private renderingSettings: RenderingContextSettings = new RenderingContextSettings(true);
  private canvasRenderingContext: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.renderingSettings);
  private animateItem: AnimationItem | null = null;
  private animateName: string = 'xunbao_animation'; // 与打卡动画名不同，别改

  // ★★ 改动4：九宫格状态，全部 @Local
  @Local highlight: number = -1; // 当前高亮格，-1 表示无
  @Local spinning: boolean = false; // 是否抽奖中
  @Local showResult: boolean = false; // 是否显示结果弹窗
  @Local winIndex: number = -1; // 中奖格下标
  @Local winPrizeName: string = ''; // 服务端下发的中奖品名（不再前端随机决定）
  private drawTimer: number = -1; // 定时器句柄，普通字段

  aboutToAppear(): void {
    // 进页面同步服务端今日寻宝次数与余额
    this.store.loadFromServer()
  }

  aboutToDisappear(): void {
    if (this.animateItem != null) { // ★★ 改动5：只在动画加载过时才销毁
      lottie.destroy(this.animateName); // 按名字销毁，别改成无参
    }
    clearTimeout(this.drawTimer); // ★★ 改动6：清九宫格定时器，防止重进页面叠加
  }
  loadAnimation() {
    this.animateItem = lottie.loadAnimation({
      container: this.canvasRenderingContext, renderer: 'canvas',
      loop: true, autoplay: true, name: this.animateName,
      contentMode: 'Contain', path: 'common/gift.json',
    })
    this.animateItem.addEventListener('DOMLoaded', (args: Object): void => {
      this.animateItem?.play();
    });
  }
  destroy() {
    this.animateItem?.removeEventListener('DOMLoaded');
    lottie.destroy(this.animateName);
    this.animateItem = null;
  }

  private async draw(): Promise<void> { // ★★ 改动7：抽奖核心方法（奖品由后端裁决）
    if (this.spinning || this.store.leftTimes <= 0) return; // 防连点、防没次数
    this.spinning = true; // 立即锁住，防止请求期间重复点击
    this.showResult = false; // 关掉上次弹窗
    this.highlight = -1; // 清掉上次高亮

    // 先请求后端：扣 50 币 + 服务端抽奖，拿到中奖结果后再播动画
    const prize = await this.store.lotteryRemote();
    if (prize === null) { // 网络失败或金币不足/今日已抽：回滚 UI 状态并刷新
      this.spinning = false;
      this.store.loadFromServer();
      return;
    }

    const landOn = prize.winIndex; // 服务端指定的九宫格下标
    const target = RING.indexOf(landOn); // 换算成外圈步序
    const safeTarget = target >= 0 ? target : 0; // 兜底：中间格不会作为落点
    const steps = 4 * RING.length + safeTarget; // 跑 4 圈再落到目标格

    const raw: number[] = []; // 每步权重，决定快慢
    for (let i = 0; i < steps; i++) { // 遍历每一步
      const p = i / (steps - 1); // 进度 0 到 1
      const bell = Math.abs(p - 0.5) * 2; // 两头大中间小
      raw.push(55 + 560 * Math.pow(bell, 3)); // 权重：两头慢中间快
    }
    const total = raw.reduce((a, b) => a + b, 0); // 权重求和
    const gaps: number[] = raw.map(x => x * 5000 / total); // 换算毫秒，总时长锁 5 秒

    let step = 0; // 步数计数器
    const tick = (): void => { // 递归定时任务，每跳一格调一次
      this.highlight = RING[step % RING.length]; // 点亮当前外圈格
      if (step >= steps) { // 已到目标格
        this.drawTimer = setTimeout(() => { // 停 380ms 再弹窗，制造悬念
          this.spinning = false; // 结束跑马灯
          // 金币已由后端事务入账；这里只展示结果，不再本地加币
          this.winPrizeName = prize.name; // 服务端下发的中奖文案
          this.winIndex = landOn; // 记录中奖格
          this.showResult = true; // 弹结果
        }, 380);
        return; // 停止递归
      }
      step++; // 步数加 1
      this.drawTimer = setTimeout(tick, gaps[step - 1]); // 按本步时长安排下一跳
    };
    tick(); // 启动第一次跳动
  }

  @Builder
  gridView(): void { // ★★ 改动8：九宫格视图
    Grid() {
      ForEach(PRIZES, (name: string, i: number) => {
        GridItem() {
          if (i === 4) {
            Button() {
              Text(this.spinning ? '抽奖中…' : (this.store.leftTimes <= 0 ? '已抽完' : '抽奖'))
                .fontSize(17).fontColor('#FFFFFF'); // 三态文案
            }
            .width('100%').height(84).borderRadius(13)
            .backgroundColor(this.store.leftTimes <= 0 ? '#C9C1D6' : '#F1745A') // 没次数置灰
            .enabled(!this.spinning && this.store.leftTimes > 0) // 禁止重复点
            .onClick(() => { this.draw(); })
          } else {
            Column() {
              Text(ODDS[i]).fontSize(9).fontColor('#B7AEC8'); // 概率角标
              Text(EMOJI[i]).fontSize(27); // 图标
              Text(name).fontSize(10).fontColor('#443B58'); // 奖品名
            }
            .backgroundColor(this.highlight === i ? '#FFF8E6' : '#FFFFFF')
            .border({ width: 2.5, color: this.highlight === i ? '#FFD645' : 'transparent' }) // 金框宽度固定防抖
            .scale({ x: this.highlight === i ? 1.05 : 1, y: this.highlight === i ? 1.05 : 1 })
            .animation({ duration: 90, curve: Curve.Linear }) // 必须写在被动画属性后面
          }
        }
      }, (name: string, i: number) => i.toString())
    }
    .columnsTemplate('1fr 1fr 1fr').rowsTemplate('1fr 1fr 1fr')
    .width('100%').height(272).padding(10).borderRadius(20)
    .backgroundColor('#fffdfdfd');
  }

  build() {
    Stack() { // ★★ 改动9：Stack 叠加结果弹窗
      Column() {
        Row() { // 顶部返回栏，保留原样
          IBestButton({
            round:true, text:'<', color:'#ffded3f5', fontColor:'#ff0e0d0d',
            btnFontSize:20, onBtnClick:()=>{ HMRouterMgr.pop() }
          })
          Text('幸运九宫格').margin({left:20})
        }.width('100%').margin({top:40})

        Row() { // ★★ 改动10：金币与次数栏，从 Store 读取
          Text(`金币 ${this.store.coinCount}`).fontSize(15).fontColor('#8B5CF6')
          Text(`今日剩余 ${this.store.leftTimes} 次`).fontSize(13).fontColor('#F1745A')
        }.width('90%').justifyContent(FlexAlign.SpaceBetween).margin({top:20,bottom:10})


        Canvas(this.canvasRenderingContext)
          .width(80).height(80).backgroundColor(Color.Transparent)
          .onReady(() => {
            if (this.animateItem != null) { this.animateItem?.resize(); }
            else {
              this.canvasRenderingContext.imageSmoothingEnabled = true;
              this.canvasRenderingContext.imageSmoothingQuality = 'medium';
              this.loadAnimation();
            }
          })

        this.gridView() // ★★ 调用九宫格（替换了原来的 Canvas 礼盒）
      }.width('100%').height('100%').padding({left:16,right:16}).backgroundColor('#FBF9FD')

      if (this.showResult && this.winIndex >= 0) { // ★★ 改动11：结果弹窗，V2 条件渲染
        Column() {
          Column() {
            Text(EMOJI[this.winIndex]).fontSize(52)
            Text('CONGRATULATIONS').fontSize(11).fontColor('#C08A2E')
            Text(this.winPrizeName).fontSize(22).fontColor('#5A2E14').fontWeight(FontWeight.Bold)
            Button('开心收下').width('80%').height(42).borderRadius(21)
              .backgroundColor('#F1745A').fontColor('#FFFFFF')
              .onClick(() => { this.showResult = false; })
          }.padding(24).borderRadius(22).backgroundColor('#FFFFFF')
        }.width('100%').height('100%').justifyContent(FlexAlign.Center)
        .backgroundColor('rgba(32,22,52,0.56)')
      }
    }.width('100%').height('100%')
  }
}
