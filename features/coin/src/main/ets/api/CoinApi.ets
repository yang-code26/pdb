import axios, { AxiosResponse } from '@ohos/axios'
import { promptAction } from '@kit.ArkUI'
import { PreferencesUtil } from '@pura/harmony-utils'
import {
  CoinBalance,
  CoinResp,
  CoinTaskList,
  CoinLogPage,
  LotteryResult,
  PrizeView,
  EMPTY_BALANCE
} from '../model/CoinModel'

/**
 * 闪金币模块统一网络层。与 MsgApi 写法保持一致，但地址用后端真实端口 8888。
 * - 模拟器：10.0.2.2 指向宿主机；真机：改成电脑局域网 IP（当前 10.160.132.150）。
 * - 身份：复用登录时写入 PreferencesUtil 的 token（纯数字学生 id），放 authorization 头。
 * - 失败：返回带 code 的响应，调用方按 code 判断；网络异常回退安全值，不让页面崩。
 */
const BASE_URL: string = 'http://10.0.2.2:8888'
const COIN_PATH: string = `${BASE_URL}/coin/agl`
const DEFAULT_STUDENT_ID: number = 1

/** 与登录流程一致：token 是学生 id 字符串 */
export function currentStudentId(): string {
  try {
    const token: string = PreferencesUtil.getSync('token', '') as string
    const id: number = Number(token)
    if (Number.isInteger(id) && id > 0) {
      return token
    }
    const explicit: number = Number(PreferencesUtil.getSync('student_id', 0))
    if (explicit > 0) {
      return String(explicit)
    }
  } catch (err) {
    console.error('[CoinApi] 读取登录态失败，回退默认学生')
  }
  return String(DEFAULT_STUDENT_ID)
}

function headers(): Record<string, string> {
  return { 'authorization': currentStudentId(), 'Content-Type': 'application/json' }
}

function notifyFail(action: string, err: Object): void {
  console.error(`[CoinApi] ${action} 失败：${JSON.stringify(err)}`)
  promptAction.showToast({ message: `${action}失败，请检查网络或后端服务` })
}

/** GET /findBalance —— 余额 / 换算元 / 连续天数 / 寻宝态 / 最近流水 */
export async function findBalance(): Promise<CoinResp<CoinBalance>> {
  try {
    const res: AxiosResponse<CoinResp<CoinBalance>> = await axios.get<CoinResp<CoinBalance>>(
      `${COIN_PATH}/findBalance`, { headers: headers() }
    )
    return res.data as CoinResp<CoinBalance>
  } catch (err) {
    notifyFail('读取金币余额', err as Object)
    return { code: -1, msg: '网络错误', data: EMPTY_BALANCE }
  }
}

/** GET /findTasks —— 三条任务与今日完成态 */
export async function findTasks(): Promise<CoinResp<CoinTaskList>> {
  try {
    const res: AxiosResponse<CoinResp<CoinTaskList>> = await axios.get<CoinResp<CoinTaskList>>(
      `${COIN_PATH}/findTasks`, { headers: headers() }
    )
    return res.data as CoinResp<CoinTaskList>
  } catch (err) {
    notifyFail('读取任务列表', err as Object)
    return { code: -1, msg: '网络错误', data: { list: [] } }
  }
}

/** GET /findLogs —— 金币流水分页（id 游标） */
export async function findLogs(cursor: number, size: number): Promise<CoinResp<CoinLogPage>> {
  try {
    const res: AxiosResponse<CoinResp<CoinLogPage>> = await axios.get<CoinResp<CoinLogPage>>(
      `${COIN_PATH}/findLogs`,
      { params: { cursor: cursor, size: size }, headers: headers() }
    )
    return res.data as CoinResp<CoinLogPage>
  } catch (err) {
    notifyFail('读取金币明细', err as Object)
    return { code: -1, msg: '网络错误', data: { list: [], hasMore: false, nextCursor: 0 } }
  }
}

/** POST /checkIn —— 每日签到打卡，成功返回新余额与连续天数 */
export async function checkIn(): Promise<CoinResp<CoinBalance>> {
  try {
    const res: AxiosResponse<CoinResp<CoinBalance>> = await axios.post<CoinResp<CoinBalance>>(
      `${COIN_PATH}/checkIn`, {}, { headers: headers() }
    )
    return res.data as CoinResp<CoinBalance>
  } catch (err) {
    notifyFail('打卡', err as Object)
    return { code: -1, msg: '网络错误', data: EMPTY_BALANCE }
  }
}

/** POST /lottery —— 每日寻宝，服务端裁决奖品 */
export async function lottery(): Promise<CoinResp<LotteryResult>> {
  try {
    const res: AxiosResponse<CoinResp<LotteryResult>> = await axios.post<CoinResp<LotteryResult>>(
      `${COIN_PATH}/lottery`, {}, { headers: headers() }
    )
    return res.data as CoinResp<LotteryResult>
  } catch (err) {
    notifyFail('寻宝', err as Object)
    return { code: -1, msg: '网络错误', data: { prize: { code: '', name: '', type: 3, amount: 0, weight: 0, winIndex: 8 }, cost: 50, coinCount: 0, leftTimes: 0 } }
  }
}
