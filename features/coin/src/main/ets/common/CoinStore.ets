import { PersistenceV2 } from '@kit.ArkUI'; // 持久化 API

@ObservedV2
export class CoinStore {
  @Trace coinCount: number = 111; // 金币余额
  @Trace dataParam: number = 2; // 连续打卡天数
  @Trace leftTimes: number = 1; // 九宫格今日剩余次数
  @Trace lastDate: string = ''; // 九宫格上次重置日期
  @Trace lastCheckDate: string = ''; // ★★新增：上次打卡日期，判定每日一次 + 连续性
  @Trace checkedToday: boolean = false; // ★★新增：今天是否已打卡，驱动按钮状态

  deduct(n: number): boolean { // 扣币
    if (this.coinCount < n) return false;
    this.coinCount -= n;
    return true;
  }

  checkIn(): boolean { // ★★改造：返回 boolean 表示是否真的打上了
    if (this.checkedToday && this.lastCheckDate === this.todayKey()) return false; // 今天打过了，直接拒绝
    const today: string = this.todayKey(); // 今天日期
    if (this.lastCheckDate !== '' && this.lastCheckDate === this.yesterdayKey()) {
      // 上次是昨天 → 连续，天数+1（封顶7）
      this.dataParam = this.dataParam >= 7 ? 7 : this.dataParam + 1;
    } else {
      // 上次为空(首次) 或 不是昨天(断签) → 从第1天重新开始
      this.dataParam = 1;
    }
    this.coinCount += 10; // 打卡奖励 10 金币
    this.lastCheckDate = today; // 记录本次日期
    this.checkedToday = true; // 标记今日已打卡
    return true; // 打卡成功
  }

  drawCost(): boolean { // 九宫格扣费
    if (this.leftTimes <= 0) return false;
    if (!this.deduct(50)) return false;
    this.leftTimes -= 1;
    return true;
  }

  private todayKey(): string { // 今天日期 YYYY-MM-DD
    const d: Date = new Date();
    const m: string = `${d.getMonth() + 1}`.padStart(2, '0');
    const day: string = `${d.getDate()}`.padStart(2, '0');
    return `${d.getFullYear()}-${m}-${day}`;
  }

  private yesterdayKey(): string { // ★★新增：昨天日期 YYYY-MM-DD
    const d: Date = new Date(); // 当前时间
    d.setDate(d.getDate() - 1); // 往前推一天（自动处理跨月跨年）
    const m: string = `${d.getMonth() + 1}`.padStart(2, '0');
    const day: string = `${d.getDate()}`.padStart(2, '0');
    return `${d.getFullYear()}-${m}-${day}`;
  }

  ensureToday(): void { // 跨天检查
    const today: string = this.todayKey();
    if (this.lastDate !== today) { // 跨天了
      this.leftTimes = 1; // 恢复抽奖次数
      this.lastDate = today;
    }
    // ★★新增：跨天时重置打卡标记，让按钮恢复可点（天数连续性由 checkIn 判定，这里只管按钮状态）
    if (this.lastCheckDate !== today) {
      this.checkedToday = false;
    }
  }

  static connect(): CoinStore {
    const store: CoinStore = PersistenceV2.connect(CoinStore, 'coinStore', () => new CoinStore())!;
    store.ensureToday(); // 连接时做跨天检查
    return store;
  }
}
