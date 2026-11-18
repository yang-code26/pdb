import { HMRouterMgr } from "@hadss/hmrouter"
import { AxiosError, AxiosInstance, AxiosResponse, InternalAxiosRequestConfig } from "@ohos/axios"
import { PreferencesUtil, ToastUtil } from "@pura/harmony-utils"
import { ResponseVO } from "./ResponseVO"
import { emitter } from "@kit.BasicServicesKit"

export class AxiosInterceptor {
  /**
   * 向axios实例注册请求/响应拦截器
   */
  static apply(instance: AxiosInstance) {
    //请求拦截器：获取token，发送request携带header，加入token
    instance.interceptors.request.use((config: InternalAxiosRequestConfig) => {
      let token = PreferencesUtil.getSync("token","")
      if (token) {
        config.headers['authorization'] = token
      }
      return config
    })
    //响应拦截器：统一处理响应头或者响应数据
    //调用接口后端会返回对应的状态码，400，无效参数，404接口不存在，500服务器异常，401认证失败，未登录
    instance.interceptors.response.use(
      (response: AxiosResponse) => {
        let data = response.data as ResponseVO<Object>
        //取决于后端，如果后端是通过data的code返回对应状态码，我们就要判断data里面的值
        if (data && data.code == 401) {
          PreferencesUtil.delete("token")
          PreferencesUtil.delete("userInfo")
          emitter.emit({
            eventId: 1
          })
          //双向引入问题，hsp包双向互相引用则会报错，出现问题，hsp包无法双向互相引用
          HMRouterMgr.push({ pageUrl: "LoginPage", navigationId: "mainNavigation" })
          throw new Error("请重新登录")
        }
        return response
      },
      (err: AxiosError) => {
        //axios默认非2xx的http状态码会走到这里（400，404，500）
        let status = err.response ? err.response.status : 0
        //404常见于demo后端未实现的接口（如广告位），不再弹Toast打扰
        if (status == 400 || status == 500) {
          ToastUtil.showToast("服务器错误：" + status)
        }
        throw new Error(err.message)
      }
    )
  }
}
