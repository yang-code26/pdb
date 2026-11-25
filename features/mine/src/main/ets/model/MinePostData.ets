import { CommentVO, PostVO } from '../api/MineApi'

// 「我的」页的卡片展示模型：字段都是已经处理好的显示值（数字已缩写成 2.0w 这种）
// 数据本身来自后端 /post/my-list、/post/my-favorites、/post/my-likes，本文件只负责转换
export interface MinePostComment {
  name: string
  avatarText: string
  content: string
}

export interface MinePostData {
  id: string
  img: Resource
  title: string
  views: string
  likes: string
  // 正文，详情页直接显示
  content: string
  // 话题标签，不带 # 号，显示时补
  tag: string
  comments: MinePostComment[]
}

// 卡片封面池：mine 模块自带的跑步图，按帖子 id 取模稳定选一张。
// 同一帖子每次进来都是同一张图，不需要为每条帖子单独配素材。
const CARD_COVERS: Resource[] = [
  $r('app.media.campus_dusk'),
  $r('app.media.track_outdoor'),
  $r('app.media.stadium_night'),
  $r('app.media.post_night_run'),
  $r('app.media.post_road_run'),
  $r('app.media.post_shoes'),
  $r('app.media.post_track_start'),
  $r('app.media.campus_path')
]

export function pickCover(id: number): Resource {
  const index: number = Math.abs(id) % CARD_COVERS.length
  return CARD_COVERS[index]
}

// 浏览/点赞数缩写：12000 → 1.2w，856 → 856
export function shortCount(n: number): string {
  if (n >= 10000) {
    const v: number = Math.round(n / 1000) / 10
    return v.toString() + 'w'
  }
  if (n >= 1000) {
    const v: number = Math.round(n / 100) / 10
    return v.toString() + 'k'
  }
  return n.toString()
}

// 卡片标题：优先用帖子标题；老帖子标题为空时退化成正文前 16 字
export function cardTitle(vo: PostVO): string {
  if (vo.title.length > 0) {
    return vo.title
  }
  if (vo.content.length > 16) {
    return vo.content.substring(0, 16) + '…'
  }
  return vo.content
}

// 把后端帖子转成卡片模型
export function toMinePost(vo: PostVO): MinePostData {
  const data: MinePostData = {
    id: vo.id.toString(),
    img: pickCover(vo.id),
    title: cardTitle(vo),
    views: shortCount(vo.viewCount),
    likes: shortCount(vo.likeCount),
    content: vo.content,
    tag: vo.tag,
    comments: []
  }
  return data
}

// 把后端评论转成详情页的评论行
// 后端限 300 字，这里不再截断，靠 Text 自动换行显示完整内容
export function toMineComment(vo: CommentVO): MinePostComment {
  const data: MinePostComment = {
    name: vo.authorName,
    avatarText: vo.authorName.length > 0 ? vo.authorName.substring(0, 1) : '跑',
    content: vo.content
  }
  return data
}
