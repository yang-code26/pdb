import { MsgItem } from '../model/MsgModel';

@ComponentV2
export struct MsgDetailPage {
  @Param @Require item: MsgItem = { id: 0, type: 0, title: '', content: '', ref_type: 0, ref_id: 0, is_read: 1, time: '' }
  @Param @Require kind: string = ''
  @Event onBack: () => void = () => {}
  @Event onOpenRef: (item: MsgItem) => void = (item: MsgItem) => {}
  @Event onDelete: (item: MsgItem) => void = (item: MsgItem) => {}

  build() {
    Column() {
      Stack({ alignContent: Alignment.Start }) {
        Text(this.kind)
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

      Column() {
        Text(this.item.title.charAt(0))
          .width(64)
          .height(64)
          .borderRadius(32)
          .backgroundColor('#E9EEF2')
          .fontSize(20)
          .fontColor('#16324F')
          .textAlign(TextAlign.Center)

        Text(this.item.title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#12213A')
          .textAlign(TextAlign.Center)
          .margin({ top: 12 })
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Text(this.kind)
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

        Text(this.item.content)
          .fontSize(13)
          .fontColor('#2A3B4A')
          .lineHeight(21)
          .margin({ top: 8 })

        Divider()
          .strokeWidth(1)
          .color('#E4E9ED')
          .margin({ top: 14, bottom: 10 })

        Row() {
          Text('发送时间')
            .fontSize(10)
            .fontColor('#9AA6AF')

          Blank()

          Text(this.item.time)
            .fontSize(10)
            .fontColor('#5C6B75')
        }
        .width('100%')

        Row() {
          Text('关联编号')
            .fontSize(10)
            .fontColor('#9AA6AF')

          Blank()

          Text(this.item.ref_type + ' - ' + this.item.ref_id)
            .fontSize(10)
            .fontColor('#5C6B75')
        }
        .width('100%')
        .margin({ top: 5 })

        if (this.item.ref_id > 0) {
          Text('查看关联内容 ›')
            .fontSize(12)
            .fontColor('#B4472E')
            .width('100%')
            .textAlign(TextAlign.Center)
            .padding({ top: 12, bottom: 4 })
            .onClick(() => {
              this.onOpenRef(this.item);
            })
        }
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding(14)
      .borderRadius(12)
      .backgroundColor('#FFFFFF')
      .shadow({ radius: 14, color: 'rgba(22,50,79,0.05)', offsetX: 0, offsetY: 4 })
      .margin({ top: 22 })

      Text('删除这条消息')
        .fontSize(13)
        .fontColor('#8E2F22')
        .width('60%')
        .height(36)
        .borderRadius(18)
        .backgroundColor('#FFFFFF')
        .border({ width: 1, color: '#E4E9ED' })
        .textAlign(TextAlign.Center)
        .margin({ top: 16 })
        .onClick(() => {
          this.onDelete(this.item);
        })

      Blank()
    }
    .width('100%')
    .height('100%')
    .padding({ left: 16, right: 16, top: 16 })
  }
}
