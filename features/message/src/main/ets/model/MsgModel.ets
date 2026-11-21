
export interface MsgItem {
  id: number;
  type: number;
  title: string;
  content: string;
  ref_type: number;
  ref_id: number;
  is_read: number;
  time: string;
}

export interface NoticeData {
  id: number;
  title: string;
  content: string;
  create_time: string;
}

export interface UnreadByType {
  unread: number;
  byType: Record<string, number>;
}

export interface UnreadResp {
  code: number;
  msg: string;
  data: UnreadByType;
}

export interface ListResp {
  code: number;
  msg: string;
  data: MsgItem[];
}

export interface NoticeResp {
  code: number;
  msg: string;
  data: NoticeData;
}

/** 带身份的已读请求体 */
export interface ReadBody {
  id: number;
  student_id: number;
}

/** 带身份的分类已读请求体 */
export interface ReadAllBody {
  type: number;
  student_id: number;
}

/** 后端通用返回（只用到 code） */
export interface SimpleResp {
  code: number;
}

export interface TypeBody {
  type: number;
}

export interface IdBody {
  id: number;
}

export const MSG_TITLES: string[] = ['成绩通知', '收到的赞', '评论', '金币变动', '寻宝结果', '榜单动态'];

export const EMPTY_MSG: MsgItem = {
  id: 0,
  type: 0,
  title: '',
  content: '',
  ref_type: 0,
  ref_id: 0,
  is_read: 1,
  time: ''
};

export const EMPTY_SUMMARY: string = '暂无消息';
