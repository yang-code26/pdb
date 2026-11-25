import { HMRouterMgr } from '@hadss/hmrouter';
import { promptAction } from '@kit.ArkUI';
import { EMPTY_MSG, EMPTY_SUMMARY, MSG_TITLES, MsgItem, NoticeResp } from '../model/MsgModel';
import { findList, findNotice, findSummary, findUnread, PAGE_SIZE, read, readAll, remove, ensureStudentId } from '../api/MsgApi';
import { MsgListView } from '../views/MsgListView';
import { MsgDetailPage } from './MsgDetailPage';
import { NotReadyPage } from './NotReadyPage';

const UNREAD_TOTAL_KEY: string = 'msgUnreadTotal';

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
  @Local page: number = 1;
  @Local hasMore: boolean = true;
  @Local refreshing: boolean = false;
  @Local loadingMore: boolean = false;

  @Local showDetail: boolean = false;
  @Local curItem: MsgItem = EMPTY_MSG;
  // 功能暂未开发的分类（成绩通知、榜单动态）：点进去只显示占位页
  @Local showNotReady: boolean = false;
  @Local notReadyDesc: string = '';

  // 30 秒拉一次未读，别人点赞/评论后角标能自己更新
  private timerId: number = -1;

  icons: Resource[] = [
    $r('app.media.ic_flag_24'),
    $r('app.media.ic_like_24'),
    $r('app.media.ic_comment_24'),
    $r('app.media.nav_shanjinbi'),
    $r('app.media.ic_trophy_24'),
    $r('app.media.ic_rank_24')
  ];

  aboutToAppear(): void {
    this.initPage();
    this.startAutoRefresh();
  }

  aboutToDisappear(): void {
    if (this.timerId !== -1) {
      clearInterval(this.timerId);
      this.timerId = -1;
    }
  }

  async initPage(): Promise<void> {
    // 先用登录 token 换到真实 student_id，再拉消息
    await ensureStudentId();
    await this.loadUnread();
    await this.loadSummaries();
    await this.loadNotice();
  }

  startAutoRefresh(): void {
    if (this.timerId !== -1) {
      return;
    }
    this.timerId = setInterval(() => {
      this.loadUnread();
      this.loadSummaries();
    }, 30000);
  }

  async loadUnread(): Promise<void> {
    const obj = await findUnread();
    if (obj.code === 0) {
      this.homeFailed = false;
      this.unreads = [
        Number(obj.data.byType['1'] || 0),
        Number(obj.data.byType['2'] || 0),
        Number(obj.data.byType['3'] || 0),
        Number(obj.data.byType['4'] || 0),
        Number(obj.data.byType['5'] || 0),
        Number(obj.data.byType['6'] || 0)
      ];
      AppStorage.setOrCreate<number>(UNREAD_TOTAL_KEY, obj.data.unread);
    } else {
      this.homeFailed = true;
    }
  }

  async loadSummaries(): Promise<void> {
    // 每个分类单独取最新一条：不受「全部消息只取前 10 条」的影响
    const obj = await findSummary();
    if (obj.code === 0 && obj.data.length > 0) {
      const sums: string[] = [EMPTY_SUMMARY, EMPTY_SUMMARY, EMPTY_SUMMARY, EMPTY_SUMMARY,
        EMPTY_SUMMARY, EMPTY_SUMMARY];
      obj.data.forEach((it: MsgItem) => {
        const idx: number = it.type - 1;
        if (idx >= 0 && idx < 6) {
          sums[idx] = it.content;
        }
      });
      this.summaries = sums;
      return;
    }

    // 接口不可用时回退旧做法，保证首页不至于整块空掉
    const fallback = await findList(0, 1);
    if (fallback.code !== 0) {
      return;
    }
    const sums: string[] = [EMPTY_SUMMARY, EMPTY_SUMMARY, EMPTY_SUMMARY, EMPTY_SUMMARY,
      EMPTY_SUMMARY, EMPTY_SUMMARY];
    const seen: boolean[] = [false, false, false, false, false, false];
    fallback.data.forEach((it: MsgItem) => {
      const idx: number = it.type - 1;
      if (idx >= 0 && idx < 6 && !seen[idx]) {
        seen[idx] = true;
        sums[idx] = it.content;
      }
    });
    this.summaries = sums;
  }

  async loadNotice(): Promise<void> {
    const obj: NoticeResp = await findNotice();
    if (obj.code === 0) {
      this.noticeText = obj.data.content;
      this.noticeTime = obj.data.create_time + ' · 体育教学部';
    } else {
      this.noticeText = obj.msg.length > 0 ? obj.msg : '暂无公告';
      this.noticeTime = '';
    }
  }

  async readAllDone(): Promise<void> {
    const ok: boolean = await readAll(0);
    if (!ok) {
      return;
    }
    await this.loadUnread();
    await this.loadSummaries();
    if (this.showList && !this.showDetail) {
      await this.loadList(false, false);
    }
  }

  openCategory(i: number): void {
    this.type = i + 1;
    this.listTitle = MSG_TITLES[i];
    this.page = 1;
    this.items = [];
    this.hasMore = true;
    this.listFailed = false;
    this.listLoading = true;
    this.showList = true;
    this.showDetail = false;

    // 成绩通知（i=0）、榜单动态（i=5）：功能暂未开发，直接进占位页
    if (i === 0 || i === 5) {
      this.notReadyDesc = i === 0
        ? '成绩通知功能还在开发中，先去看看你的跑步记录吧'
        : '榜单动态功能还在开发中，先去看看你的跑步成绩吧';
      this.showNotReady = true;
      return;
    }

    this.showNotReady = false;
    this.loadList(true, false);
    // 不再进分类就整类标已读：改成点开某一条时才标已读，角标随真实阅读进度减少
  }


  async loadList(showLoading: boolean, append: boolean): Promise<void> {
    if (showLoading) {
      this.listLoading = true;
    }
    const obj = await findList(this.type, this.page);
    this.listLoading = false;
    this.refreshing = false;
    this.loadingMore = false;
    if (obj.code === 0) {
      this.listFailed = false;
      if (append) {
        this.items = this.items.concat(obj.data);
      } else {
        this.items = obj.data;
      }
      this.hasMore = obj.data.length >= PAGE_SIZE;
    } else {
      this.listFailed = true;
    }
  }

  refreshList(): void {
    this.page = 1;
    this.hasMore = true;
    this.refreshing = true;
    // 先不清空 items，等接口成功后再替换，避免下拉时列表闪空
    this.loadList(false, false);
  }

  loadMore(): void {
    if (!this.hasMore || this.loadingMore || this.listLoading) {
      return;
    }
    this.loadingMore = true;
    this.page = this.page + 1;
    this.loadList(false, true);
  }

  async openItem(item: MsgItem): Promise<void> {
    this.curItem = item;
    this.showDetail = true;
    const ok: boolean = await read(item.id);
    if (ok) {
      await this.loadUnread();
      await this.loadList(false, false);
    }
  }

  /** 按 ref_type 跳到对应业务页：1=动态/社区，2=金币/寻宝，3=成绩/跑团 */
  openRef(item: MsgItem): void {
    let pageUrl: string = '';
    if (item.ref_type === 1) {
      pageUrl = 'FindPage';
    } else if (item.ref_type === 2) {
      pageUrl = 'coinPage';
    } else if (item.ref_type === 3) {
      pageUrl = 'runPage';
    }
    if (pageUrl.length === 0) {
      promptAction.showToast({ message: '该消息暂无关联页面' });
      return;
    }
    HMRouterMgr.push({ navigationId: 'mainNavId', pageUrl: pageUrl });
  }

  /** 删除消息：成功后回到列表并刷新未读数 */
  async deleteItem(item: MsgItem): Promise<void> {
    const ok: boolean = await remove(item.id);
    if (!ok) {
      return;
    }
    promptAction.showToast({ message: '已删除' });
    this.showDetail = false;
    await this.loadUnread();
    await this.loadSummaries();
    await this.loadList(false, false);
  }

  build() {
    Column() {

      if (this.showList) {
        Column() {
          if (this.showNotReady) {
            NotReadyPage({
              title: this.listTitle,
              desc: this.notReadyDesc,
              onBack: () => {
                this.showNotReady = false;
                this.showList = false;
                this.showDetail = false;
                this.loadUnread();
                this.loadSummaries();
              }
            })
          } else if (this.showDetail) {
            MsgDetailPage({
              item: this.curItem,
              kind: this.listTitle,
              onBack: () => {
                this.showDetail = false;
              },
              onOpenRef: (item: MsgItem) => {
                this.openRef(item);
              },
              onDelete: (item: MsgItem) => {
                this.deleteItem(item);
              }
            })
          } else {
            MsgListView({
              title: this.listTitle,
              items: this.items,
              loading: this.listLoading,
              failed: this.listFailed,
              refreshing: this.refreshing,
              loadingMore: this.loadingMore,
              hasMore: this.hasMore,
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
                this.loadList(true, false);
              },
              onRefresh: () => {
                this.refreshList();
              },
              onLoadMore: () => {
                this.loadMore();
              }
            })
          }
        }
        .width('100%')
        .height('100%')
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
            Text('没连上后端，请确认校园跑服务已启动（8888 端口）')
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
            this.open = !this.open;
          })
        }
        .width('100%')
        .height('100%')
        .padding({ left: 16, right: 16 })
      }
    }
    .width('100%')
    .height('100%')
    // 背景色放到最外层，整屏统一，不留分界线
    .backgroundColor('#EEF1F4')
    // 全屏沉浸式下内容会顶到状态栏，整体下移避开时间那一条
    .padding({ top: 40 })
  }
}
