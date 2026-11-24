import axios, { AxiosResponse } from '@ohos/axios'
import { promptAction } from '@kit.ArkUI'
import { PreferencesUtil } from '@pura/harmony-utils'

/**
 * 阳光跑领奖网络层。
 * - 只提交本次跑步的客观成绩（里程/时长），isValid 由后端独立复核，端侧说了不算。
 * - 身份与闪金币模块一致：登录时写入 PreferencesUtil 的 token（纯数字学生 id）。
 * - 地址 8888 与 Pdb_server/index.js 一致；真机联调时改成电脑局域网 IP。
 */
const BASE_URL: string = 'http://10.0.2.2:8888'

/** POST /coin/agl/doRunTask 成功时的 data */
export interface RunRewardResult {
  reward: number;
  coinCount: number;
  runRecordId: number;
  taskRecordId: number;
  distanceKm: number;
  paceSec: number;
}

/** 统一响应体 */
export interface RunResp {
  code: number;
  msg: string;
  data: RunRewardResult;
}

const EMPTY_RESULT: RunRewardResult = {
  reward: 0, coinCount: 0, runRecordId: 0, taskRecordId: 0, distanceKm: 0, paceSec: 0
}

function currentStudentId(): string {
  try {
    const token: string = PreferencesUtil.getSync('token', '') as string
    const id: number = Number(token)
    if (Number.isInteger(id) && id > 0) {
      return token
    }
  } catch (err) {
    console.error('[RunApi] 读取登录态失败，回退默认学生')
  }
  return '1'
}

/**
 * 提交有效跑步成绩领取金币。
 * 后端校验不通过时返回 code!==0（1001 里程不足 / 1002 配速越界 / 1005 今日已领），
 * 网络异常时返回 code=-1，调用方按 code 分支处理。
 */
export async function claimRunReward(distanceKm: number, durationSec: number): Promise<RunResp> {
  try {
    const res: AxiosResponse<RunResp> = await axios.post<RunResp>(
      `${BASE_URL}/coin/agl/doRunTask`,
      { distanceKm: distanceKm, durationSec: durationSec },
      {
        headers: {
          'authorization': currentStudentId(),
          'Content-Type': 'application/json'
        }
      }
    )
    return res.data as RunResp
  } catch (err) {
    console.error(`[RunApi] 领奖失败：${JSON.stringify(err)}`)
    promptAction.showToast({ message: '领奖失败，请检查网络或稍后重试' })
    return { code: -1, msg: '网络错误', data: EMPTY_RESULT }
  }
}
