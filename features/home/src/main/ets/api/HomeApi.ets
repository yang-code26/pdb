import { axiosUtil, ResponseVO } from '@pdb/network'

// 首页 Banner 数据结构
export interface BannerVO {
  id: number
  title: string
  subtitle: string
  image_url: string
  link_type: string
}

// 商品数据结构
export interface GoodsVO {
  id: number
  title: string
  price: string
  cover_url: string
  tag: string
  view_count: number
}

// // 校园动态数据结构
// export interface NewsVO {
//   id: number
//   title: string
//   description: string
//   author: string
//   cover_url: string
// }


// 任务领奖返回（后端 /coin/agl/doTask 的 data，code 经拦截器归一为 200）
export interface TaskRewardVO {
  reward: number
  coinCount: number
  taskId: number
  taskRecordId: number
}

// 领奖请求体
export interface TaskRewardBody {
  taskCode: string
}

// 首页接口管理
export class HomeApi {

  // 1. 获取首页 Banner 轮播图
  static findBanner(): Promise<ResponseVO<BannerVO[]>> {
    return axiosUtil.get<BannerVO[]>('/goods/xfy/findBanner')
  }

  // 2. 获取首页商品列表

  static findGoodsList(): Promise<ResponseVO<GoodsVO[]>> {
    return axiosUtil.get<GoodsVO[]>('/goods/xfy/findList')
  }

  // 3. 根据商品 ID 获取商品详情
  static findGoodsById(id: number): Promise<ResponseVO<GoodsVO>> {
    return axiosUtil.get<GoodsVO>(
      '/goods/xfy/findById?id=' + id
    )
  }

  // 4. 领取「深度浏览3个商品」任务金币（当天仅一次，后端防重）
  static claimBrowseReward(): Promise<ResponseVO<TaskRewardVO>> {
    const body: TaskRewardBody = { taskCode: 'browse_goods' }
    return axiosUtil.post<TaskRewardVO>('/coin/agl/doTask', body)
  }
  // // 4. 获取校园动态列表
  // static findNewsList(): Promise<ResponseVO<NewsVO[]>> {
  //   return axiosUtil.get<NewsVO[]>('/news/xfy/findList')
  // }
}