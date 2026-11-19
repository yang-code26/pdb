
export class AppColor {
  static readonly textPri: string = '#12213A';    // 主文字色：近黑深蓝
  static readonly textSec: string = '#5C6B75';    // 次级文字色：灰蓝
  static readonly textMut: string = '#9AA6AF';    // 弱化文字色：时间、占位说明
  static readonly divider: string = '#E4E9ED';    // 分隔线、进度条底槽
  static readonly pageBg: string = '#F4F6F8';     // 页面底色：极浅灰
  static readonly cardBg: string = '#FFFFFF';      // 白卡片底
  static readonly skeleton: string = '#E9EEF2';   // 骨架屏灰块
  static readonly disabledBg: string = '#E3E9EE';// 按钮禁用态底色
  static readonly disabledText: string = '#8FA0AC';// 按钮禁用态文字
  static readonly onDarkSec: string = 'rgba(255,255,255,.62)';  // 深色面上的次级文字（半透明白）
  static readonly income: string = '#2E7D5B';     // 收入绿（流水 +）
  static readonly expense: string = '#B4472E';    // 支出红（流水 -）
}

export class AppSpace {
  static readonly xs: number = 6;    // 超小间距：卡片内部微调
  static readonly sm: number = 8;    // 小间距：行内元素
  static readonly md: number = 12;   // 中间距：版面节奏主档
  static readonly lg: number = 16;   // 大间距：卡片内边距
  static readonly xl: number = 24;   // 超大间距：区块之间
}

export class AppRadius {
  static readonly card: number = 16;  // 卡片圆角
  static readonly chip: number = 13;  // 胶囊按钮圆角
  static readonly block: number = 10; // 图标块圆角
  static readonly bar: number = 3;    // 进度条圆角
}

export class AppFont {
  static readonly title: number = 13.5;  // 标题字号
  static readonly desc: number = 10.5;  // 说明文字字号
  static readonly amount: number = 12.5; // 金额字号（配合等宽数字）
  static readonly label: number = 12;   // 标签、按钮字号
}

// 尺寸档位：把图标、徽章、按钮、余额数字的尺寸也收进样式件，页面里不许写裸数字
export class AppSize {
  static readonly icon: number = 40;         // 任务图标边长
  static readonly badge: number = 56;        // 连续打卡徽章边长
  static readonly buttonH: number = 32;      // 胶囊按钮高度
  static readonly balanceFont: number = 26;  // 余额数字字号
}
