import axios, { AxiosResponse } from '@ohos/axios';
import { EMPTY_MSG, EMPTY_SUMMARY, IdBody, ListResp, MSG_TITLES, MsgItem, NoticeResp, TypeBody,
  UnreadResp } from '../model/MsgModel';
import { MsgListView } from '../views/MsgListView';
import { MsgDetailPage } from './MsgDetailPage';

const BASE_URL: string = 'http://10.0.2.2:3000';
@ComponentV2
export struct ShanXinPage {
  @Local unreads: number[] = [0, 0, 0, 0, 0, 0];
  @Local summaries: string[] = [EMPTY_SUMMARY, EMPTY_SUMMARY, EMPTY_SUMMARY, EMPTY_SUMMARY,
    EMPTY_SUMMARY, EMPTY_SUMMARY];
  @Local noticeText: string = '正在读取公告…';
  @Local noticeTime: string = '';
  @Local open: boolean = false;
  @Local homeFailed: boolean = false;

  @Local showList: boolean = false;
  @Local listTitle: string = '';
  @Local type: number = 1;
  @Local items: MsgItem[] = [];
  @Local listLoading: boolean = false;
  @Local listFailed: boolean = false;

  @Local showDetail: boolean = false;
  @Local curItem: MsgItem = EMPTY_MSG;

  icons: Resource[] = [
    $r('app.media.ic_flag_24'),
    $r('app.media.ic_like_24'),
    $r('app.media.ic_comment_24'),
    $r('app.media.nav_shanjinbi'),
    $r('app.media.ic_trophy_24'),
    $r('app.media.ic_rank_24')
  ];

  aboutToAppear(): void {
    this.loadUnread();
    this.loadSummaries();
    this.loadNotice();
  }

  loadUnread() {
    axios.get(`${BASE_URL}/message/hxy/findUnread`)
      .then((res: AxiosResponse) => {
        let obj: UnreadResp = res.data as UnreadResp;
        this.homeFailed = false;
        if (obj.code === 0) {
          this.unreads = [
            obj.data.byType['1'],
            obj.data.byType['2'],
            obj.data.byType['3'],
            obj.data.byType['4'],
            obj.data.byType['5'],
            obj.data.byType['6']
          ];
        }
      })
      .catch((err: Object) => {
        this.homeFailed = true;
        console.error('未读数请求失败，可能后端没启动');
      });
  }

  loadSummaries() {
    axios.get(`${BASE_URL}/message/hxy/findList?type=0&page=1`)
      .then((res: AxiosResponse) => {
        let obj: ListResp = res.data as ListResp;
        if (obj.code !== 0) {
          return;
        }
        let sums: string[] = [EMPTY_SUMMARY, EMPTY_SUMMARY, EMPTY_SUMMARY, EMPTY_SUMMARY,
          EMPTY_SUMMARY, EMPTY_SUMMARY];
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
        console.error('摘要请求失败，可能后端没启动');
      });
  }

  loadNotice() {
    axios.get(`${BASE_URL}/message/hxy/findNotice`)
      .then((res: AxiosResponse) => {
        let obj: NoticeResp = res.data as NoticeResp;
        if (obj.code === 0) {
          this.noticeText = obj.data.content;
          this.noticeTime = obj.data.create_time + ' · 体育教学部';
        } else {
          this.noticeText = obj.msg.length > 0 ? obj.msg : '暂无公告';
          this.noticeTime = '';
        }
      })
      .catch((err: Object) => {
        this.noticeText = '公告读取失败，请确认后端（3000 端口）已启动';
        this.noticeTime = '';
        console.error('公告请求失败');
      });
  }

  readAllDone() {
    let body: TypeBody = { type: 0 };
    axios.post(`${BASE_URL}/message/hxy/readAll`, body)
      .then((res: AxiosResponse) => {
        this.loadUnread();
        this.loadSummaries();
        if (this.showList) {
          this.loadList(false);
        }
      })
      .catch((err: Object) => {
        console.error('全部已读请求失败');
      });
  }

  openCategory(i: number) {
    this.type = i + 1;
    this.listTitle = MSG_TITLES[i];
    this.items = [];
    this.listFailed = false;
    this.listLoading = true;
    this.showList = true;
    this.showDetail = false;
    this.markReadByType();
    this.loadList(true);
  }

  markReadByType() {
    let body: TypeBody = { type: this.type };
    axios.post(`${BASE_URL}/message/hxy/readAll`, body)
      .then((res: AxiosResponse) => {
        console.info('已读提交完成');
      })
      .catch((err: Object) => {
        console.error('已读提交失败');
      });
  }

  loadList(showLoading: boolean) {
    if (showLoading) {
      this.listLoading = true;
    }
    axios.get(`${BASE_URL}/message/hxy/findList?type=${this.type}&page=1`)
      .then((res: AxiosResponse) => {
        let obj: ListResp = res.data as ListResp;
        this.listLoading = false;
        if (obj.code === 0) {
          this.items = obj.data;
          this.listFailed = false;
        } else {
          this.listFailed = true;
        }
      })
      .catch((err: Object) => {
        this.listLoading = false;
        this.listFailed = true;
        console.error('消息列表请求失败，可能后端没启动');
      });
  }

  openItem(item: MsgItem) {
    this.curItem = item;
    this.showDetail = true;

    let body: IdBody = { id: item.id };
    axios.post(`${BASE_URL}/message/hxy/read`, body)
      .then((res: AxiosResponse) => {
        this.loadUnread();
        this.loadList(false);
      })
      .catch((err: Object) => {
        console.error('已读请求失败');
      });
  }

  build() {
    Column() {

      if (this.showList) {
        Column() {
          if (this.showDetail) {
            MsgDetailPage({
              item: this.curItem,
              kind: this.listTitle,
              onBack: () => {
                this.showDetail = false;
              }
            })
          } else {
            MsgListView({
              title: this.listTitle,
              items: this.items,
              loading: this.listLoading,
              failed: this.listFailed,
              onBack: () => {
                this.showList = false;
                this.showDetail = false;
                this.loadUnread();
                this.loadSummaries();
              },
              onItemClick: (item: MsgItem) => {
                this.openItem(item);
              },
              onRetry: () => {
                this.loadList(true);
              }
            })
          }
        }
        .width('100%')
        .height('100%')
        .backgroundColor('#F2F4F6')
      }

      else {
        Column() {
          Row() {
            Text('闪信')
              .fontSize(27)
              .fontWeight(FontWeight.Bold)
              .fontColor('#12213A')
              .fontFamily('serif')

            Blank()

            Text('全部已读')
              .fontSize(13.5)
              .fontColor('#B4472E')
              .onClick(() => {
                this.readAllDone();
              })
          }
          .width('100%')
          .margin({ top: 12 })

          if (this.homeFailed) {
            Text('没连上后端（3000 端口），先在 D:\\pdb-server 跑 npm run dev')
              .fontSize(10.5)
              .fontColor('#B4472E')
              .width('100%')
              .padding({ left: 2, top: 6 })
          }

          Column() {
            ForEach(MSG_TITLES, (title: string, i: number) => {
              Row() {
                Row() {
                  Image(this.icons[i])
                    .width(26)
                    .height(26)
                }
                .width(44)
                .height(44)
                .borderRadius(13)
                .backgroundColor('#E9EEF2')
                .justifyContent(FlexAlign.Center)
                .alignItems(VerticalAlign.Center)
                .shadow({ radius: 6, color: 'rgba(22,50,79,0.08)', offsetX: 0, offsetY: 2 })
                .margin({ right: 14 })

                Column() {
                  Text(title)
                    .fontSize(15.5)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#12213A')
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })

                  Text(this.summaries[i])
                    .fontSize(12)
                    .fontColor('#9AA6AA')
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .margin({ top: 4 })
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)

                if (this.unreads[i] > 0) {
                  Text(this.unreads[i].toString())
                    .width(21)
                    .height(21)
                    .borderRadius(10.5)
                    .backgroundColor('#8E2F22')
                    .fontSize(10.5)
                    .fontColor('#FFFFFF')
                    .textAlign(TextAlign.Center)
                    .margin({ left: 6 })
                }
              }
              .width('100%')
              .height(66)
              .padding({ left: 16, right: 16 })
              .onClick(() => {
                this.openCategory(i);
              })

              if (i < MSG_TITLES.length - 1) {
                Divider()
                  .strokeWidth(1)
                  .color('#E4E9ED')
                  .margin({ left: 74 })
              }
            }, (title: string, i: number) => i.toString())
          }
          .width('100%')
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .shadow({ radius: 20, color: 'rgba(22,50,79,0.06)', offsetX: 0, offsetY: 6 })
          .margin({ top: 12 })

          Column() {
            Text('体育部 · 官方公告')
              .fontSize(13.5)
              .fontWeight(FontWeight.Medium)
              .fontColor('#12213A')
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })

            Text(this.noticeText)
              .fontSize(12.5)
              .fontColor('#5C6B75')
              .lineHeight(18)
              .maxLines(this.open ? 100 : 2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .margin({ top: 8 })

            Text(this.noticeTime)
              .fontSize(11)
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
        .padding({ left: 16, right: 16, top: 24 })
      }
    }
    .width('100%')
    .height('100%')
  }
}
