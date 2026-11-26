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

const BASE_URL: string = 'http://10.0.2.2:8888'
const MSG_PATH: string = `${BASE_URL}/message/hxy`
export const PAGE_SIZE: number = 10

const DEFAULT_STUDENT_ID: number = 1

const LOGIN_BASE_URL: string = 'http://10.0.2.2:8888'

interface UserInfoData {
  id: number
  xuehao: string
  phoneNumber: string
  avatar: string
  nickName: string
  college: string
  status: number
}

interface UserInfoResp {
  code: number
  msg: string
  data: UserInfoData
}

export async function ensureStudentId(): Promise<number> {
  try {
    const token: string = String(PreferencesUtil.getSync('token', ''))
    const saved: number = Number(PreferencesUtil.getSync('student_id', 0))
    const savedToken: string = String(PreferencesUtil.getSync('auth_student_token', ''))

    if (saved > 0 && (token.length === 0 || savedToken === token)) {
      return saved
    }

    const rawInfo: string = PreferencesUtil.getSync('userInfo', '') as string
    if (rawInfo.length > 0) {
      const info: Record<string, Object> = JSON.parse(rawInfo) as Record<string, Object>
      const id: number = Number(info['id'])
      if (id > 0) {
        PreferencesUtil.putSync('student_id', id)
        PreferencesUtil.putSync('auth_student_token', token)
        return id
      }
    }

    if (token.length === 0) {
      return DEFAULT_STUDENT_ID
    }

    const res: AxiosResponse<UserInfoResp> = await axios.get<UserInfoResp>(
      `${LOGIN_BASE_URL}/users/user-info`,
      { headers: { authorization: `Bearer ${token}` }, connectTimeout: 5000, readTimeout: 5000 }
    )
    if (res.data.code === 0 && res.data.data && Number(res.data.data.id) > 0) {
      const id: number = Number(res.data.data.id)
      PreferencesUtil.putSync('student_id', id)
      PreferencesUtil.putSync('auth_student_token', token)
      return id
    }
  } catch (err) {
    console.error('[MsgApi] 查询当前学生 id 失败，回退默认值')
  }
  return DEFAULT_STUDENT_ID
}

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

export async function findSummary(): Promise<ListResp> {
  try {
    const res: AxiosResponse<ListResp> = await axios.get<ListResp>(
      `${MSG_PATH}/findSummary`,
      { params: { student_id: currentStudentId() } }
    )
    return res.data as ListResp
  } catch (err) {
    console.error(`[MsgApi] 读取消息摘要失败：${JSON.stringify(err)}`)
    return { code: -1, msg: '网络错误', data: [] }
  }
}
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

export async function refreshUnreadBadge(): Promise<number> {
  try {
    await ensureStudentId()
    const res: AxiosResponse<UnreadResp> = await axios.get<UnreadResp>(
      `${MSG_PATH}/findUnread`,
      {
        params: { student_id: currentStudentId() },
        connectTimeout: 5000,
        readTimeout: 5000
      }
    )
    if (res.data.code === 0 && res.data.data) {
      const total: number = Number(res.data.data.unread) || 0
      AppStorage.setOrCreate<number>('msgUnreadTotal', total)
      return total
    }
  } catch (err) {
    console.error('[MsgApi] 角标刷新失败，保留上一次数值')
  }
  return -1
}
