import { MsgDetailPage } from './MsgDetailPage';
@Component
export struct ShenXinPage {
  @State show: boolean = false;
  @State type: number = 0;
  @State title: string = '';
  icons: Resource[] = [
    $r('app.media.ic_flag_24'),
    $r('app.media.ic_like_24'),
    $r('app.media.ic_comment_24'),
    $r('app.media.nav_shanjinbi'),
    $r('app.media.ic_trophy_24'),
    $r('app.media.ic_rank_24')
  ];
  titles: string[] = ['成绩通知', '收到的赞', '评论', '金币变动', '寻宝结果', '榜单动态'];
  summaries: string[] = [
    '你的阳光跑成绩已发布',
    '「傍晚的跑道」收到 12 个新赞',
    '有人回复了你的跑步日记',
    '阳光跑奖励 +20 已到账',
    '恭喜获得：金币翻倍卡',
    '你升至本院系第 8 名'
  ];
  @State unreads: number[] = [3, 12, 1, 0, 0, 0];

  @State open: boolean = false;

  build() {
    Column() {
      if (this.show) {
        MsgDetailPage({
          type: this.type,
          title: this.title,
          back: () => {
            this.show = false;
            this.open = false;
          }
        })
      }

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
                this.unreads = [0, 0, 0, 0, 0, 0];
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
                this.type = i;
                this.title = this.titles[i];
                this.show = true;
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

          // ---------- 3. 官方公告卡 ----------
          Column() {
            Text('体育部 · 官方公告')
              .fontSize(12)
              .fontColor('#A9803A')
              .padding({ left: 10, right: 10, top: 4, bottom: 4 })
              .border({ width: 1, color: '#C9A24A' })
              .borderRadius(14)

            Text('本周日（11/16）校运会 5km 环校跑报名截止，完成可计 2 次阳光跑。请携带校园卡于 6:30 前到南门集合点签到，路线途经图书馆—东操—北门，全程设 3 个打卡点，未完成签到者不计入成绩。')
              .fontSize(11)
              .fontColor('#5C6B75')
              .lineHeight(16)
              .maxLines(this.open ? 100 : 2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .margin({ top: 8 })

            Text('昨天 17:42 · 体育教学部')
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
            this.open = !this.open;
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
