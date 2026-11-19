export interface TabBarData {
  id: number;
  title: string;
  activeIcon: ResourceStr;
  defaultIcon: ResourceStr;
}

export const TabsInfo: TabBarData[] = [
  {
    id: 0,
    title: "首页",
    activeIcon: $r('app.media.nav_shouye_on'),
    defaultIcon: $r('app.media.nav_shouye_muted')
  },
  {
    id: 1,
    title: "本校",
    activeIcon: $r('app.media.nav_benxiao_on'),
    defaultIcon: $r('app.media.nav_benxiao_muted')
  },
  {
    id: 2,
    title: "闪金币",
    activeIcon: $r('app.media.nav_shanjinbi_on'),
    defaultIcon: $r('app.media.nav_shanjinbi_muted')
  },
  {
    id: 3,
    title: "闪信",
    activeIcon: $r('app.media.nav_shanxin_on'),
    defaultIcon: $r('app.media.nav_shanxin_muted')
  },
  {
    id: 4,
    title: "我的",
    activeIcon: $r('app.media.nav_wode_on'),
    defaultIcon: $r('app.media.nav_wode_muted')
  }
]

export enum Type{
  Home = 0,
  Community = 1,
  Coin = 2,
  Message = 3,
  Mine = 4

}