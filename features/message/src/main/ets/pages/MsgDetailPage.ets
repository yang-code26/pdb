// 消息详情：全局 @Builder 函数写法，不涉及 @Param / @Event
// 注意：@Builder 的普通参数是「按值传递」，数据变了界面不会刷新；
//       必须传「一个对象」（按引用传递）才能跟着数据刷新，所以这里只收一个 data 参数。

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

export interface DetailData {
  title: string;
  items: MsgItem[];
  showUser: boolean;
  uName: string;
  uText: string;
  uTime: string;
  uKind: string;
  dashes: number[];
  onBack: () => void;
  onItemClick: (item: MsgItem) => void;
  onRetry: () => void;
  onCloseDetail: () => void;
}

@Builder
export function MsgDetailView(data: DetailData) {
  Column() {

    // ---------- 一、单条消息详情 ----------
    if (data.showUser) {
      Column() {
        Stack({ alignContent: Alignment.Start }) {
          Text(data.uKind)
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
              data.onCloseDetail();
            })
        }
        .width('100%')
        .height(44)

        Column() {
          Text(data.uName.charAt(0))
            .width(64)
            .height(64)
            .borderRadius(32)
            .backgroundColor('#E9EEF2')
            .fontSize(20)
            .fontColor('#16324F')
            .textAlign(TextAlign.Center)

          Text(data.uName)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#12213A')
            .margin({ top: 12 })
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          Text(data.uKind)
            .fontSize(10)
            .fontColor('#B4472E')
            .padding({ left: 9, right: 9, top: 3, bottom: 3 })
            .borderRadius(10)
            .backgroundColor('rgba(180,71,46,0.10)')
            .margin({ top: 8 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .margin({ top: 26 })

        Column() {
          Text('内容')
            .fontSize(11)
            .fontColor('#9AA6AF')

          Text(data.uText)
            .fontSize(13)
            .fontColor('#2A3B4A')
            .lineHeight(21)
            .margin({ top: 8 })

          Text(data.uTime)
            .fontSize(10)
            .fontColor('#9AA6AF')
            .margin({ top: 12 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding(14)
        .borderRadius(12)
        .backgroundColor('#FFFFFF')
        .shadow({ radius: 14, color: 'rgba(22,50,79,0.05)', offsetX: 0, offsetY: 4 })
        .margin({ top: 22 })

        Blank()
      }
      .width('100%')
      .height('100%')
      .padding({ left: 16, right: 16, top: 16 })
    }

    // ---------- 二、该分类的消息列表 ----------
    else {
      Column() {
        Stack({ alignContent: Alignment.Start }) {
          Text(data.title)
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
              data.onBack();
            })
        }
        .width('100%')
        .height(44)

        Column() {
          if (data.items.length === 0) {
            Column() {
              Text('空空如也')
                .width(62)
                .height(62)
                .borderRadius(31)
                .backgroundColor('#EDEFF1')
                .fontSize(12)
                .fontColor('#5C6B75')
                .fontFamily('serif')
                .textAlign(TextAlign.Center)

              Row({ space: 9 }) {
                ForEach(data.dashes, (n: number) => {
                  Text()
                    .width(14)
                    .height(3)
                    .borderRadius(2)
                    .backgroundColor('#5C6B75')
                }, (n: number) => n.toString())
              }
              .margin({ top: 22 })

              Text('去操场跑一圈，记录就从这里开始')
                .fontSize(13)
                .fontColor('#4B5865')
                .margin({ top: 16 })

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
                  data.onRetry();
                })
            }
            .width('94%')
            .height(218)
            .justifyContent(FlexAlign.Center)
            .borderRadius(16)
            .backgroundColor('#FFFFFF')
            .border({ width: 1, color: '#E4E9ED' })
            .shadow({ radius: 14, color: 'rgba(22,50,79,0.05)', offsetX: 0, offsetY: 4 })
            .margin({ top: 56 })
          } else {
            ForEach(data.items, (item: MsgItem, i: number) => {
              Row() {
                Text(item.title.charAt(0))
                  .width(32)
                  .height(32)
                  .borderRadius(16)
                  .backgroundColor('#F0F2F4')
                  .fontSize(12)
                  .fontColor('#5C6B75')
                  .textAlign(TextAlign.Center)

                Column() {
                  Row() {
                    Text(item.title)
                      .fontSize(12)
                      .fontWeight(FontWeight.Medium)
                      .fontColor('#12213A')
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                    Text(item.content)
                      .fontSize(12)
                      .fontColor('#5C6B75')
                      .margin({ left: 6 })
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .layoutWeight(1)
                  }
                  .width('100%')

                  Text(item.time)
                    .fontSize(10)
                    .fontColor('#9AA6AF')
                    .margin({ top: 2 })
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)
                .margin({ left: 10 })

                Text('查看 ›')
                  .fontSize(10)
                  .fontColor('#B4472E')
              }
              .width('100%')
              .height(56)
              .padding({ left: 12, right: 14 })
              .borderRadius(12)
              .backgroundColor('#FFFFFF')
              .margin({ bottom: 8 })
              .onClick(() => {
                data.onItemClick(item);
              })
            }, (item: MsgItem) => item.id.toString())
          }
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 16 })

        Blank()
      }
      .width('100%')
      .height('100%')
    }
  }
  .width('100%')
  .height('100%')
}
