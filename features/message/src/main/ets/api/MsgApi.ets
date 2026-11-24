import axios, { AxiosResponse } from '@ohos/axios'
import { promptAction } from '@kit.ArkUI'
import { PreferencesUtil } from '@pura/harmony-utils'
import {
  NoticeData,
  NoticeResp,
  ReadAllBody,
  ReadBody,
  SimpleResp,
  ListResp,
  UnreadResp
} from '../model/MsgModel'

/**
 * 消息模块统一网络层。
 * - 模拟器：10.0.2.2 指向宿主机；真机：改成电脑局域网 IP（当前 10.160.132.150）；发布：改成正式域名。
 * - 身份：后端 hxyRouter.who() 认 query/body 的 student_id，这里统一注入。
 * - 失败：统一 Toast 提示 + 返回带 code 的响应，调用方按 code 判断即可。
 */
const BASE_URL: string = 'http://10.0.2.2:3000'
const MSG_PATH: string = `${BASE_URL}/message/hxy`
export const PAGE_SIZE: number = 10

/** 默认学生 id，与 hxy_message 演示数据保持一致 */
const DEFAULT_STUDENT_ID: number = 1

/**
 * 取当前登录学生的 id，供后端识别收件人。
 * 依次尝试：显式 student_id -> userInfo.id -> 数字 token -> 默认值。
 */
export function currentStudentId(): number {
  try {
    const explicit: number = Number(PreferencesUtil.getSync('student_id', 0))
    if (explicit > 0) {
      return explicit
    }

    const rawInfo: string = PreferencesUtil.getSync('userInfo', '') as string
    if (rawInfo.length > 0) {
      const info: Record<string, Object> = JSON.parse(rawInfo) as Record<string, Object>
      const id: number = Number(info['id'])
      if (id > 0) {
        return id
      }
    }

    const numericToken: number = Number(PreferencesUtil.getSync('token', ''))
    if (numericToken > 0) {
      return numericToken
    }
  } catch (err) {
    console.error('[MsgApi] 解析登录态失败，回退默认学生 id')
  }
  return DEFAULT_STUDENT_ID
}

function notifyFail(action: string, err: Object): void {
  console.error(`[MsgApi] ${action} 失败：${JSON.stringify(err)}`)
  promptAction.showToast({ message: `${action}失败，请检查网络或后端服务` })
}

function failResp(): UnreadResp {
  return { code: -1, msg: '网络错误', data: { unread: 0, byType: {} } }
}

/** GET /findUnread —— 未读总数与分类未读 */
export async function findUnread(): Promise<UnreadResp> {
  try {
    const res: AxiosResponse<UnreadResp> = await axios.get<UnreadResp>(
      `${MSG_PATH}/findUnread`,
      { params: { student_id: currentStudentId() } }
    )
    return res.data as UnreadResp
  } catch (err) {
    notifyFail('读取未读数', err as Object)
    return failResp()
  }
}

/** GET /findList —— type=0 全部，type=1..6 分类，page 从 1 开始 */
export async function findList(type: number, page: number): Promise<ListResp> {
  try {
    const res: AxiosResponse<ListResp> = await axios.get<ListResp>(
      `${MSG_PATH}/findList`,
      {
        params: {
          type: type,
          page: page,
          student_id: currentStudentId()
        }
      }
    )
    return res.data as ListResp
  } catch (err) {
    notifyFail('读取消息列表', err as Object)
    return { code: -1, msg: '网络错误', data: [] }
  }
}

/** GET /findNotice —— 体育部官方公告（student_id=0 广播） */
export async function findNotice(): Promise<NoticeResp> {
  try {
    const res: AxiosResponse<NoticeResp> = await axios.get<NoticeResp>(
      `${MSG_PATH}/findNotice`
    )
    return res.data as NoticeResp
  } catch (err) {
    notifyFail('读取公告', err as Object)
    return {
      code: -1,
      msg: '网络错误',
      data: { id: 0, title: '', content: '', create_time: '' } as NoticeData
    }
  }
}

/** POST /read —— 单条已读 */
export async function read(id: number): Promise<boolean> {
  try {
    const body: ReadBody = {
      id: id,
      student_id: currentStudentId()
    }
    const res: AxiosResponse<SimpleResp> = await axios.post<SimpleResp>(`${MSG_PATH}/read`, body)
    return res.data.code === 0
  } catch (err) {
    notifyFail('标记已读', err as Object)
    return false
  }
}

/** POST /readAll —— type=0 全部，1..6 仅该类 */
export async function readAll(type: number): Promise<boolean> {
  try {
    const body: ReadAllBody = {
      type: type,
      student_id: currentStudentId()
    }
    const res: AxiosResponse<SimpleResp> = await axios.post<SimpleResp>(`${MSG_PATH}/readAll`, body)
    return res.data.code === 0
  } catch (err) {
    notifyFail('标记已读', err as Object)
    return false
  }
}

/** POST /remove —— 删除一条消息 */
export async function remove(id: number): Promise<boolean> {
  try {
    const body: ReadBody = {
      id: id,
      student_id: currentStudentId()
    }
    const res: AxiosResponse<SimpleResp> = await axios.post<SimpleResp>(`${MSG_PATH}/remove`, body)
    return res.data.code === 0
  } catch (err) {
    notifyFail('删除消息', err as Object)
    return false
  }
}
