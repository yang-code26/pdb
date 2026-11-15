import axios, { AxiosResponse } from '@ohos/axios';
import { MsgDetailView, MsgItem } from './MsgDetailPage';

// 下面每个请求里都写着完整地址，一共 7 处。
// 用 DevEco「预览器」跑：保留 localhost 不动；
// 用「模拟器」跑：把 7 处 localhost 全部改成 10.0.2.2；
// 用「真机」跑：把 7 处 localhost 全部改成 192.168.0.125（手机和电脑连同一个 WiFi）。
// 改法：Ctrl+H 全部替换。

interface ByTypeData {
  unread: number;
  byType: Record<string, number>;
}

interface UnreadResp {
  code: number;
  msg: string;
  data: ByTypeData;
}

interface ListResp {
  code: number;
  msg: string;
  data: MsgItem[];
}

interface NoticeData {
  id: number;
  title: string;
  content: string;
  create_time: string;
}

interface NoticeResp {
  code: number;
  msg: string;
  data: NoticeData;
}

interface TypeBody {
  type: number;
}

interface IdBody {
  id: number;
}
@Entry
@ComponentV2
export struct ShenXinPage {
  // ---------- 闪信首页 ----------
  @Local unreads: number[] = [0, 0, 0, 0, 0, 0];
  @Local summaries: string[] = [
    '你的阳光跑成绩已发布',
    '「傍晚的跑道」收到 12 个新赞',
    '有人回复了你的跑步日记',
    '阳光跑奖励 +20 已到账',
    '恭喜获得：金币翻倍卡',
    '你升至本院系第 8 名'
  ];
  @Local noticeText: string = '本周日（11/16）校运会 5km 环校跑报名截止，完成可计 2 次阳光跑。请携带校园卡于 6:30 前到南门集合点签到，路线途经图书馆—东操—北门，全程设 3 个打卡点，未完成签到者不计入成绩。';
  @Local noticeTime: string = '昨天 17:42 · 体育教学部';
  @Local open: boolean = false;

  // ---------- 分类消息列表 ----------
  @Local showList: boolean = false;
  @Local type: number = 0;
  @Local title: string = '';
  @Local items: MsgItem[] = [];
  dashes: number[] = [1, 2, 3, 4, 5, 6, 7];

  // ---------- 单条消息详情 ----------
  @Local showUser: boolean = false;
  @Local uName: string = '';
  @Local uText: string = '';
  @Local uTime: string = '';
  @Local uKind: string = '';

  icons: Resource[] = [
    $r('app.media.ic_flag_24'),
    $r('app.media.ic_like_24'),
    $r('app.media.ic_comment_24'),
    $r('app.media.nav_shanjinbi'),
    $r('app.media.ic_trophy_24'),
    $r('app.media.ic_rank_24')
  ];
  titles: string[] = ['成绩通知', '收到的赞', '评论', '金币变动', '寻宝结果', '榜单动态'];

  aboutToAppear() {
    this.loadUnread();
    this.loadLatest();
    this.loadNotice();
  }

  // 六类红点：页面第 i 格 -> 后端 type = i + 1
  loadUnread() {
    axios.get('http://localhost:3000/message/hxy/findUnread')
      .then((res: AxiosResponse) => {
        let obj: UnreadResp = res.data as UnreadResp;
        this.unreads = [
          obj.data.byType['1'],
          obj.data.byType['2'],
          obj.data.byType['3'],
          obj.data.byType['4'],
          obj.data.byType['5'],
          obj.data.byType['6']
        ];
      })
      .catch((err: Object) => {
        console.error('未读数请求失败');
      });
  }

  // 每类最新一条，替换列表下面那行灰色摘要
  loadLatest() {
    axios.get('http://localhost:3000/message/hxy/findList?type=0&page=1')
      .then((res: AxiosResponse) => {
        let obj: ListResp = res.data as ListResp;
        let sums: string[] = this.summaries;
        let seen: boolean[] = [false, false, false, false, false, false];
        obj.data.forEach((it: MsgItem) => {
          let idx: number = it.type - 1;
          if (idx >= 0 && idx < 6 && !seen[idx]) {
            seen[idx] = true;
            sums[idx] = it.content;
          }
        });
        this.summaries = sums;
      })
      .catch((err: Object) => {
        console.error('消息列表请求失败');
      });
  }

  // 公告卡正文与时间
  loadNotice() {
    axios.get('http://localhost:3000/message/hxy/findNotice')
      .then((res: AxiosResponse) => {
        let obj: NoticeResp = res.data as NoticeResp;
        if (obj.code === 0) {
          this.noticeText = obj.data.content;
          this.noticeTime = obj.data.create_time + ' · 体育教学部';
        }
      })
      .catch((err: Object) => {
        console.error('公告请求失败');
      });
  }

  // 全部已读
  readAllDone() {
    let body: TypeBody = { type: 0 };
    axios.post('http://localhost:3000/message/hxy/readAll', body)
      .then((res: AxiosResponse) => {
        this.unreads = [0, 0, 0, 0, 0, 0];
        this.loadUnread();
      })
      .catch((err: Object) => {
        console.error('全部已读请求失败');
      });
  }

  // 点某一类：清该类红点 + 拉该类消息
  openCategory(i: number) {
    this.type = i;
    this.title = this.titles[i];
    this.items = [];
    this.showList = true;
    this.showUser = false;
    this.readAllOfType();
    this.loadList();
  }

  readAllOfType() {
    let body: TypeBody = { type: 0 };
    axios.post('http://localhost:3000/message/hxy/readAll', body)
      .then((res: AxiosResponse) => {
        console.info('已读提交完成');
      })
      .catch((err: Object) => {
        console.error('已读提交失败');
      });
  }

  // 六类各写一条完整地址，用 if / else 选
  loadList() {
    let url: string = '';
    if (this.type === 0) {
      url = 'http://localhost:3000/message/hxy/findList?type=1&page=1';
    } else if (this.type === 1) {
      url = 'http://localhost:3000/message/hxy/findList?type=2&page=1';
    } else if (this.type === 2) {
      url = 'http://localhost:3000/message/hxy/findList?type=3&page=1';
    } else if (this.type === 3) {
      url = 'http://localhost:3000/message/hxy/findList?type=4&page=1';
    } else if (this.type === 4) {
      url = 'http://localhost:3000/message/hxy/findList?type=5&page=1';
    } else {
      url = 'http://localhost:3000/message/hxy/findList?type=6&page=1';
    }

    axios.get(url)
      .then((res: AxiosResponse) => {
        let obj: ListResp = res.data as ListResp;
        this.items = obj.data;
      })
      .catch((err: Object) => {
        console.error('消息列表请求失败');
      });
  }

  // 点某一条：标已读 + 显示详情
  openItem(item: MsgItem) {
    let body: IdBody = { id: item.id };
    axios.post('http://localhost:3000/message/hxy/read', body)
      .then((res: AxiosResponse) => {
        this.uName = item.title;
        this.uText = item.content;
        this.uTime = item.time;
        this.uKind = this.title;
        this.showUser = true;
      })
      .catch((err: Object) => {
        console.error('已读请求失败');
      });
  }

  build() {
    Column() {

      // ================= 一、分类消息列表 / 单条详情（在 MsgDetailPage.ets 里画）=================
      if (this.showList) {
        Column() {
          MsgDetailView({
            title: this.title,
            items: this.items,
            showUser: this.showUser,
            uName: this.uName,
            uText: this.uText,
            uTime: this.uTime,
            uKind: this.uKind,
            dashes: this.dashes,
            onBack: () => {
              this.showList = false;
              this.loadUnread();
            },
            onItemClick: (item: MsgItem) => {
              this.openItem(item);
            },
            onRetry: () => {
              this.loadList();
            },
            onCloseDetail: () => {
              this.showUser = false;
            }
          })
        }
        .width('100%')
        .height('100%')
        .backgroundColor('#F2F4F6')
      }

      // ================= 二、闪信首页 =================
      else {
        Column() {
          Row() {
            Text('闪信')
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#12213A')
              .fontFamily('serif')

            Blank()

            Text('全部已读')
              .fontSize(12)
              .fontColor('#B4472E')
              .onClick(() => {
                this.readAllDone();
              })
          }
          .width('100%')

          Column() {
            ForEach(this.titles, (title: string, i: number) => {
              Row() {
                Row() {
                  Image(this.icons[i])
                    .width(20)
                    .height(20)
                }
                .width(34)
                .height(34)
                .borderRadius(10)
                .backgroundColor('#E9EEF2')
                .justifyContent(FlexAlign.Center)
                .alignItems(VerticalAlign.Center)
                .shadow({ radius: 6, color: 'rgba(22,50,79,0.08)', offsetX: 0, offsetY: 2 })
                .margin({ right: 12 })

                Column() {
                  Text(title)
                    .fontSize(13.5)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#12213A')
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })

                  Text(this.summaries[i])
                    .fontSize(10.5)
                    .fontColor('#9AA6AA')
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .margin({ top: 3 })
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)

                if (this.unreads[i] > 0) {
                  Text()
                    .width(8)
                    .height(8)
                    .borderRadius(4)
                    .backgroundColor('#8E2F22')
                }
              }
              .width('100%')
              .height(56)
              .padding({ left: 16, right: 14 })
              .onClick(() => {
                this.openCategory(i);
              })

              if (i < this.titles.length - 1) {
                Divider()
                  .strokeWidth(1)
                  .color('#E4E9ED')
                  .margin({ left: 62 })
              }
            }, (title: string, i: number) => i.toString())
          }
          .width('100%')
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .shadow({ radius: 20, color: 'rgba(22,50,79,0.06)', offsetX: 0, offsetY: 6 })
          .margin({ top: 12 })

          // ---------- 官方公告卡 ----------
          Column() {
            Text('体育部 · 官方公告')
              .fontSize(12)
              .fontColor('#A9803A')
              .padding({ left: 10, right: 10, top: 4, bottom: 4 })
              .border({ width: 1, color: '#C9A24A' })
              .borderRadius(14)

            Text(this.noticeText)
              .fontSize(11)
              .fontColor('#5C6B75')
              .lineHeight(16)
              .maxLines(this.open ? 100 : 2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .margin({ top: 8 })

            Text(this.noticeTime)
              .fontSize(10)
              .fontColor('#9AA6AF')
              .margin({ top: 8 })
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding(14)
          .borderRadius(16)
          .backgroundColor('#FFFFFF')
          .shadow({ radius: 20, color: 'rgba(22,50,79,0.06)', offsetX: 0, offsetY: 6 })
          .margin({ top: 10 })
          .onClick(() => {
            if (this.open) {
              this.open = false;
            } else {
              this.open = true;
            }
          })
        }
        .width('100%')
        .height('100%')
        .backgroundColor('#EEF1F4')
        .padding({ left: 16, right: 16, top: 16 })
      }
    }
    .width('100%')
    .height('100%')
  }
}
