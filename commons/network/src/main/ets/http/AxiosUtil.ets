import axios, { AxiosError, AxiosInstance, AxiosRequestConfig, AxiosResponse } from "@ohos/axios"
import { AxiosInterceptor } from "./AxiosInterceptor"
import { ResponseVO } from "./ResponseVO"

class AxiosUtil {
  baseUrl: string = 'http://10.0.2.2:8888'
  // baseUrl: string = 'http://10.138.135.150:8888'   // 原来是 http://10.0.2.2:8888

  instance: AxiosInstance = axios.create({
    // 请求的服务器 URL
    baseURL: this.baseUrl, // 相对路径自动拼前缀
    // 连接超时毫秒数，0 表示无超时，默认 60000
    connectTimeout: AxiosUtil.CONNECT_TIME_OUT, // 60s
    // 读取超时毫秒数，0 表示无超时
    readTimeout: AxiosUtil.READ_TIME_OUT,
    // 自定义请求头
    headers: { 'Content-Type': 'application/json' }
  })
  public static readonly CONNECT_TIME_OUT = 10 * 1000
  public static readonly READ_TIME_OUT = 10 * 1000

  constructor() {
    this.init()
  }

  init() {
    AxiosInterceptor.apply(this.instance)
  }

  request<T>(path: string, method: string, extraData?: Object,
    parameter?: Record<string, string | number>): Promise<ResponseVO<T>> {
    //只有当我们是GET请求或者DELETE请求的时候，才会把parameter作为url查询参数
    //post,put请求需要把extraData放到body体中进行传输
    let config: AxiosRequestConfig = {
      url: path,
      method: method,
      params: (method == 'GET' || method == 'DELETE') ? parameter : undefined,
      data: extraData
    }
    // Initiate a request
    return this.instance.request<ResponseVO<T>>(config).then((response: AxiosResponse<ResponseVO<T>>) => {
      console.log(JSON.stringify(response.data))
      return this.normalizeCode(response.data as ResponseVO<T>)
    }).catch((err: AxiosError) => {
      throw new Error(err.message)
    });
  }

  normalizeCode<T>(body: ResponseVO<T>): ResponseVO<T> {
    if (body && body.code === 0) {
      body.code = 200
    }
    return body
  }

  get<T>(path: string, parameter?: Record<string, string | number>): Promise<ResponseVO<T>> {
    return this.request<T>(path, "GET", undefined, parameter)
  }

  post<T>(path: string, extraData?: Object): Promise<ResponseVO<T>> {
    return this.request<T>(path, "POST", extraData)
  }

  put<T>(path: string, extraData?: Object): Promise<ResponseVO<T>> {
    return this.request<T>(path, "PUT", extraData)
  }

  delete<T>(path: string, parameter?: Record<string, string | number>): Promise<ResponseVO<T>> {
    return this.request<T>(path, "DELETE", undefined, parameter)
  }

}
export const axiosUtil = new AxiosUtil()            // 导出单例，全局一个实例