// 1. 定义首页样式的数据结构
export interface HomeStyleType {
  pageBg: string
  primary: string
  title: string
  secondary: string
  muted: string
  white: string
  border: string

  red: string
  gold: string
  lightGold: string

  pagePadding: number
  cardRadius: number
  smallRadius: number

  pageTitleSize: number
  sectionTitleSize: number
  bodySize: number
  captionSize: number
}

// 2. 定义具体样式
export const HomeStyle: HomeStyleType = {
  pageBg: '#F3F5F6',
  primary: '#16324F',
  title: '#12213A',
  secondary: '#5C6B75',
  muted: '#9AA6AF',
  white: '#FFFFFF',
  border: '#E4E9ED',

  red: '#B4472E',
  gold: '#C9963F',
  lightGold: '#F5EBD8',

  pagePadding: 16,
  cardRadius: 16,
  smallRadius: 12,

  pageTitleSize: 22,
  sectionTitleSize: 17,
  bodySize: 13,
  captionSize: 10
}