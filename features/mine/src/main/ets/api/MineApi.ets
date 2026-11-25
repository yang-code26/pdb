import { axiosUtil, ResponseVO } from '@pdb/network'

export interface ProfileVO {
  id: number
  user_id?: string
  phoneNumber: string
  avatar: string
  nickName: string
  status: number
  intro: string
  gender: string
  birthday: string
  constellation: string
  personality: string
  location: string
}

// 发送验证码的请求参数，ArkTS 不允许裸对象字面量，必须对应显式声明的 interface
interface SmsParam {
  phoneNumber: string
}

// 修改密码的请求参数
interface ChangePasswordParam {
  code: string
  newPassword: string
}

export class MineApi {
  static getProfile(): Promise<ResponseVO<ProfileVO>> {
    return axiosUtil.get<ProfileVO>('/users/user-info')
  }

  // 保存资料，只传用户可编辑的那几项
  static updateProfile(p: ProfileVO): Promise<ResponseVO<string>> {
    return axiosUtil.put<string>('/users', p)
  }

  // 发送验证码（演示项目固定返回 123456）
  static sendCode(phoneNumber: string): Promise<ResponseVO<string>> {
    const param: SmsParam = { phoneNumber: phoneNumber }
    return axiosUtil.post<string>('/sms', param)
  }

  // 修改密码，靠请求头 token 确认身份
  static changePassword(code: string, newPassword: string): Promise<ResponseVO<string>> {
    const param: ChangePasswordParam = { code: code, newPassword: newPassword }
    return axiosUtil.post<string>('/users/change-password', param)
  }
}
