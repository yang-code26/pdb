import { PersistenceV2 } from '@kit.ArkUI'; // 持久化 API
import * as CoinApi from '../api/CoinApi';
import { CoinBalance, CoinLog, CoinTask, PrizeView, EMPTY_BALANCE } from '../model/CoinModel';

/**
 * 闪金币全局状态。
 * 唯一权威数据源是后端 agl_coin_log / agl_task_record（findBalance 一次回包）。
 * PersistenceV2 仅作缓存与离线兜底：先进页面显示缓存，随后被服务端结果覆盖。
 */
@ObservedV2
export class CoinStore {
  @Trace coinCount: number = 0; // 金币余额（= 后端 SUM(amount)），首次渲染不写死数字
  @Trace dataParam: number = 0; // 连续打卡天数（后端计算）
  @Trace leftTimes: number = 0; // 今日寻宝剩余次数
  @Trace currency: string = '0.00'; // 换算元 = coinCount/100
  @Trace lastDate: string = ''; // 本地缓存日期
  @Trace lastCheckDate: string = ''; // 上次打卡日期
  @Trace checkedToday: boolean = false; // 今天是否已打卡，驱动按钮状态
  @Trace recentLogs: CoinLog[] = []; // 最近流水
  @Trace tasks: CoinTask[] = []; // 任务列表
  @Trace loadFailed: boolean = false; // 最近一次拉取是否失败

  /** 只刷新余额：首页等非金币页进入时同步同一份服务端余额 */
  async refreshBalance(): Promise<void> {
    const resp = await CoinApi.findBalance();
    if (resp.code === 0 && resp.data !== undefined) {
      this.applyBalance(resp.data);
      this.loadFailed = false;
    } else {
      this.loadFailed = true;
    }
  }

  /** 从后端拉取首屏数据，成功后覆盖本地字段（页面绑定字段不变） */
  async loadFromServer(): Promise<void> {
    await this.refreshBalance();
    const taskResp = await CoinApi.findTasks();
    if (taskResp.code === 0 && taskResp.data !== undefined) {
      this.tasks = taskResp.data.list;
    }
  }

  /** 服务端余额块写入本地状态 */
  private applyBalance(data: CoinBalance): void {
    this.coinCount = data.coinCount;
    this.currency = data.yuan;
    this.dataParam = data.dataParam;
    this.leftTimes = data.leftTimes;
    this.checkedToday = data.checkedToday;
    this.recentLogs = data.recentLogs;
  }

  /**
   * 用后端任务事务回包里的新余额回填。
   * 首页浏览领奖、跑步领奖、发帖领奖共用此入口，保证所有页面读到同一份余额。
   */
  applyTaskReward(coinCount: number): void {
    this.coinCount = coinCount;
    this.currency = (coinCount / 100).toFixed(2);
  }

  /** 拉取失败时的安全兜底 */
  resetToEmpty(): void {
    this.applyBalance(EMPTY_BALANCE);
  }

  deduct(n: number): boolean { // 本地扣币（保留兼容；真实扣减由后端事务完成）
    if (this.coinCount < n) return false;
    this.coinCount -= n;
    return true;
  }

  /** 每日签到：请求后端，成功后用服务端返回值回填，失败保持原状 */
  async checkInRemote(): Promise<boolean> {
    const resp = await CoinApi.checkIn();
    if (resp.code !== 0) return false;
    this.coinCount = resp.data.coinCount;
    this.currency = (resp.data.coinCount / 100).toFixed(2);
    this.dataParam = resp.data.dataParam;
    this.checkedToday = true;
    this.lastCheckDate = this.todayKey();
    return true;
  }

  /** 保留旧方法签名：本地签到（不再从 UI 调用，仅兼容历史引用） */
  checkIn(): boolean {
    if (this.checkedToday) return false;
    this.coinCount += 10;
    this.currency = (this.coinCount / 100).toFixed(2);
    this.dataParam = this.dataParam >= 7 ? 7 : this.dataParam + 1;
    this.lastCheckDate = this.todayKey();
    this.checkedToday = true;
    return true;
  }

  drawCost(): boolean { // 本地扣费（保留兼容；寻宝走 lotteryRemote）
    if (this.leftTimes <= 0) return false;
    if (!this.deduct(50)) return false;
    this.leftTimes -= 1;
    return true;
  }

  /** 每日寻宝：服务端裁决奖品，成功回填余额与次数 */
  async lotteryRemote(): Promise<PrizeView | null> {
    const resp = await CoinApi.lottery();
    if (resp.code !== 0) return null;
    this.coinCount = resp.data.coinCount;
    this.currency = (resp.data.coinCount / 100).toFixed(2);
    this.leftTimes = resp.data.leftTimes;
    return {
      name: resp.data.prize.name,
      amount: resp.data.prize.amount,
      type: resp.data.prize.type,
      winIndex: resp.data.prize.winIndex
    };
  }

  private todayKey(): string { // 今天日期 YYYY-MM-DD
    const d: Date = new Date();
    const m: string = `${d.getMonth() + 1}`.padStart(2, '0');
    const day: string = `${d.getDate()}`.padStart(2, '0');
    return `${d.getFullYear()}-${m}-${day}`;
  }

  private yesterdayKey(): string {
    const d: Date = new Date();
    d.setDate(d.getDate() - 1);
    const m: string = `${d.getMonth() + 1}`.padStart(2, '0');
    const day: string = `${d.getDate()}`.padStart(2, '0');
    return `${d.getFullYear()}-${m}-${day}`;
  }

  ensureToday(): void { // 跨天只重置本地按钮态，天数与余额以服务端为准
    const today: string = this.todayKey();
    if (this.lastDate !== today) {
      this.leftTimes = 1;
      this.lastDate = today;
    }
    if (this.lastCheckDate !== today) {
      this.checkedToday = false;
    }
  }

  static connect(): CoinStore {
    const store: CoinStore = PersistenceV2.connect(CoinStore, 'coinStore', () => new CoinStore())!;
    store.ensureToday();
    return store;
  }
}
