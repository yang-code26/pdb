import { MsgItem } from '../model/MsgModel';

@ComponentV2
export struct MsgListView {
  @Param @Require title: string = ''
  @Param @Require items: MsgItem[] = []
  @Param @Require loading: boolean = false
  @Param @Require failed: boolean = false
  @Param refreshing: boolean = false
  @Param loadingMore: boolean = false
  @Param hasMore: boolean = false
  @Local refreshState: boolean = false
  @Event onBack: () => void = () => {}
  @Event onItemClick: (item: MsgItem) => void = (item: MsgItem) => {}
  @Event onRetry: () => void = () => {}
  @Event onRefresh: () => void = () => {}
  @Event onLoadMore: () => void = () => {}

  @Monitor('refreshing')
  onRefreshingChange(monitorValue: IMonitor): void {
    this.refreshState = this.refreshing;
  }

  @Builder
  refreshBuilder() {
    Row() {
      LoadingProgress()
        .width(20)
        .height(20)
        .color('#9AA6AF')
      Text('下拉刷新消息')
        .fontSize(11)
        .fontColor('#9AA6AF')
        .margin({ left: 8 })
    }
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Column() {
      Stack({ alignContent: Alignment.Start }) {
        Text(this.title)
          .fontSize(14.5)
          .fontWeight(FontWeight.Medium)
          .fontColor('#12213A')
          .width('100%')
          .textAlign(TextAlign.Center)

        Text('‹')
          .fontSize(24)
          .fontColor('#12213A')
          .width(44)
          .height(44)
          .textAlign(TextAlign.Center)
          .onClick(() => {
            this.onBack();
          })
      }
      .width('100%')
      .height(44)

      Text(this.loading ? '正在读取数据库…' : '共 ' + this.items.length + ' 条消息' +
        (this.hasMore ? '（可继续上拉）' : ''))
        .fontSize(10)
        .fontColor('#9AA6AF')
        .width('100%')
        .padding({ left: 18 })
        .margin({ bottom: 8 })

      if (this.loading) {
        Column() {
          LoadingProgress()
            .width(32)
            .height(32)
            .color('#5B6672')

          Text('正在读取数据库…')
            .fontSize(12)
            .fontColor('#7A8790')
            .margin({ top: 12 })
        }
        .width('100%')
        .height(180)
        .justifyContent(FlexAlign.Center)
      } else if (this.items.length === 0) {
        Column() {
          Text(this.failed ? '没连上后端' : '这个分类还没有消息')
            .fontSize(13)
            .fontColor('#4B5865')

          Text(this.failed ? '请确认 D:\\pdb-server 已运行 npm run dev（3000 端口）' : '数据库 hxy_message 表里这一类的记录是空的')
            .fontSize(10.5)
            .fontColor('#9AA6AF')
            .textAlign(TextAlign.Center)
            .margin({ top: 8 })
            .padding({ left: 20, right: 20 })

          Text('重试')
            .fontSize(13)
            .fontColor('#FFFFFF')
            .width(120)
            .height(36)
            .borderRadius(18)
            .backgroundColor('#5B6672')
            .textAlign(TextAlign.Center)
            .margin({ top: 20 })
            .onClick(() => {
              this.onRetry();
            })
        }
        .width('94%')
        .height(200)
        .justifyContent(FlexAlign.Center)
        .borderRadius(16)
        .backgroundColor('#FFFFFF')
        .shadow({ radius: 14, color: 'rgba(22,50,79,0.05)', offsetX: 0, offsetY: 4 })
        .margin({ top: 40 })
      } else {
        Refresh({ refreshing: $$this.refreshState, builder: this.refreshBuilder() }) {
          List({ space: 8 }) {
            ForEach(this.items, (item: MsgItem) => {
              ListItem() {
                Row() {
                  Text(item.title.charAt(0))
                    .width(44)
                    .height(44)
                    .borderRadius(13)
                    .backgroundColor('#E9EEF2')
                    .fontSize(15.5)
                    .fontColor('#16324F')
                    .textAlign(TextAlign.Center)

                  Column() {
                    Row() {
                      if (item.is_read === 0) {
                        Text()
                          .width(7)
                          .height(7)
                          .borderRadius(3.5)
                          .backgroundColor('#B4472E')
                          .margin({ right: 6, top: 1 })
                      }

                      Text(item.title)
                        .fontSize(14.5)
                        .fontWeight(FontWeight.Medium)
                        .fontColor('#12213A')
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                        .layoutWeight(1)
                    }
                    .width('100%')

                    Text(item.content)
                      .fontSize(12)
                      .fontColor('#7A8790')
                      .lineHeight(17)
                      .maxLines(2)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .margin({ top: 4 })

                    Text(item.time)
                      .fontSize(10.5)
                      .fontColor('#A6B0B8')
                      .margin({ top: 6 })
                  }
                  .layoutWeight(1)
                  .alignItems(HorizontalAlign.Start)
                  .margin({ left: 12 })

                  Text('›')
                    .fontSize(16)
                    .fontColor('#B9C2C8')
                    .margin({ left: 8 })
                }
                .width('100%')
                .padding({ left: 16, right: 16, top: 16, bottom: 16 })
                .borderRadius(12)
                .backgroundColor('#FFFFFF')
              }
              .onClick(() => {
                this.onItemClick(item);
              })
            }, (item: MsgItem) => item.id.toString())

            ListItem() {
              Row() {
                if (this.loadingMore) {
                  LoadingProgress()
                    .width(18)
                    .height(18)
                    .color('#9AA6AF')
                  Text('正在加载更多…')
                    .fontSize(11)
                    .fontColor('#9AA6AF')
                    .margin({ left: 8 })
                } else if (this.hasMore) {
                  Text('上拉加载更多')
                    .fontSize(11)
                    .fontColor('#A6B0B8')
                } else {
                  Text('— 没有更多消息了 —')
                    .fontSize(11)
                    .fontColor('#B9C2C8')
                }
              }
              .width('100%')
              .height(44)
              .justifyContent(FlexAlign.Center)
            }
          }
          .width('100%')
          .layoutWeight(1)
          .padding({ left: 16, right: 16 })
          .scrollBar(BarState.Off)
          .onReachEnd(() => {
            this.onLoadMore();
          })
        }
        .width('100%')
        .layoutWeight(1)
        .onRefreshing(() => {
          this.onRefresh();
        })
      }

      Blank()
    }
    .width('100%')
    .height('100%')
  }
}
