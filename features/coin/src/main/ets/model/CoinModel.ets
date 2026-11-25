/** 闪金币数据模型 —— 字段与后端 anlCoin.router.js 返回值一一对应 */

export interface CoinLog {
  id: number;
  amount: number;
  reasonType: number;
  remark: string;
  createTime: string;
}

/** GET /coin/agl/findBalance 的 data */
export interface CoinBalance {
  coinCount: number;
  yuan: string;
  ratio: number;
  dataParam: number;
  streakTarget: number;
  leftTimes: number;
  checkedToday: boolean;
  recentLogs: CoinLog[];
}

/** GET /coin/agl/findTasks 的 list 单项 */
export interface CoinTask {
  id: number;
  code: string;
  title: string;
  desc: string;
  reward: number;
  icon: string;
  linkType: number;
  done: boolean;
  actionText: string;
}

export interface CoinTaskList {
  list: CoinTask[];
}

/** POST /coin/agl/lottery 的中奖结果 */
export interface LotteryPrize {
  code: string;
  name: string;
  type: number;
  amount: number;
  weight: number;
  winIndex: number;
}

export interface LotteryResult {
  prize: LotteryPrize;
  cost: number;
  coinCount: number;
  leftTimes: number;
}

/** 九宫格中奖视图（UI 只需要这四项） */
export interface PrizeView {
  name: string;
  amount: number;
  type: number;
  winIndex: number;
}

/** 统一响应体 */
export interface CoinResp<T> {
  code: number;
  msg: string;
  data: T;
}

/** 流水分页 */
export interface CoinLogPage {
  list: CoinLog[];
  hasMore: boolean;
  nextCursor: number;
}

/** 接口失败时的安全兜底，避免页面拿到 undefined */
export const EMPTY_BALANCE: CoinBalance = {
  coinCount: 0,
  yuan: '0.00',
  ratio: 100,
  dataParam: 0,
  streakTarget: 7,
  leftTimes: 0,
  checkedToday: false,
  recentLogs: []
};
