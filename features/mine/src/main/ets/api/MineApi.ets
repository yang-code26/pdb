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

// 后端 /post/* 系列接口返回的帖子结构（字段与 UserRouter.js 的 mapPost 一一对应）
export interface PostVO {
  id: number
  studentId: number
  authorName: string
  avatar: string
  title: string
  channel: number
  tag: string
  content: string
  coverUrl: string
  likeCount: number
  commentCount: number
  viewCount: number
  createTime: string
}

// 评论结构，对应 /post/comments
export interface CommentVO {
  id: number
  postId: number
  studentId: number
  authorName: string
  avatar: string
  content: string
  parentId: number
  createTime: string
}

// /post/interaction 返回：当前用户是否点过赞/收藏，以及两个计数
export interface InteractionVO {
  liked: boolean
  favorited: boolean
  likeCount: number
  favoriteCount: number
}

// /post/like、/post/favorite 返回操作后的最新状态
export interface InteractionResultVO {
  active: boolean
  count: number
}

// 「我的」页统计：顶部四个累计数字 + 本周运动周报
export interface RunStatsVO {
  totalKm: number
  validCount: number
  postCount: number
  likeCount: number
  // 本周（周一起）有效里程、有记录的天数、连续打卡天数
  weekKm: number
  weekDays: number
  streakDays: number
  // 本周里程在本班里的位置，0~99
  beatPercent: number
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

// 点赞 / 收藏的请求体
interface InteractionParam {
  postId: number
  liked?: boolean
  favorited?: boolean
}

// 发评论的请求体
interface CommentParam {
  postId: number
  content: string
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

  // ==================== 「我的」三个 Tab ====================
  // 顶部四个统计数字：累计里程 / 有效打卡 / 帖子数 / 获赞总数
  static getRunStats(): Promise<ResponseVO<RunStatsVO>> {
    return axiosUtil.get<RunStatsVO>('/user/run-stats')
  }

  // 我发布的帖子
  static getMyPosts(): Promise<ResponseVO<PostVO[]>> {
    return axiosUtil.get<PostVO[]>('/post/my-list')
  }

  // 我收藏的帖子
  static getMyFavorites(): Promise<ResponseVO<PostVO[]>> {
    return axiosUtil.get<PostVO[]>('/post/my-favorites')
  }

  // 我点赞过的帖子
  static getMyLikes(): Promise<ResponseVO<PostVO[]>> {
    return axiosUtil.get<PostVO[]>('/post/my-likes')
  }

  // ==================== 帖子详情页 ====================
  // 帖子详情（后端会顺带 +1 浏览量）
  static getPostDetail(id: string): Promise<ResponseVO<PostVO>> {
    return axiosUtil.get<PostVO>('/post/detail?id=' + id)
  }

  // 某帖子的评论列表
  static getComments(postId: string): Promise<ResponseVO<CommentVO[]>> {
    return axiosUtil.get<CommentVO[]>('/post/comments?postId=' + postId)
  }

  // 发表评论，返回新建的那条（带作者昵称），可直接插进列表
  static addComment(postId: string, content: string): Promise<ResponseVO<CommentVO>> {
    const param: CommentParam = { postId: Number(postId), content: content }
    return axiosUtil.post<CommentVO>('/post/comment', param)
  }

  // 当前用户对该帖的互动状态，进详情页回显
  static getInteraction(postId: string): Promise<ResponseVO<InteractionVO>> {
    return axiosUtil.get<InteractionVO>('/post/interaction?postId=' + postId)
  }

  // 点赞 / 取消点赞
  static toggleLike(postId: string, liked: boolean): Promise<ResponseVO<InteractionResultVO>> {
    const param: InteractionParam = { postId: Number(postId), liked: liked }
    return axiosUtil.post<InteractionResultVO>('/post/like', param)
  }

  // 收藏 / 取消收藏
  static toggleFavorite(postId: string, favorited: boolean): Promise<ResponseVO<InteractionResultVO>> {
    const param: InteractionParam = { postId: Number(postId), favorited: favorited }
    return axiosUtil.post<InteractionResultVO>('/post/favorite', param)
  }
}
