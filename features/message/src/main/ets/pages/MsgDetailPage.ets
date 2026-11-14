@Component
export struct MsgDetailPage {
  type: number = 0;
  title: string = '消息';
  back: () => void = () => {};

  gNames: string[] = ['体育教学部', '赛事组'];
  gTexts: string[] = ['你的阳光跑成绩已发布', '5km 测试记录已归档'];
  gTimes: string[] = ['今天 11:20', '昨天 16:40'];

  names: string[] = ['书虫', '夜跑阿怪', '小雨'];
  texts: string[] = ['赞了你的帖子', '赞了你的跑步日记', '赞了你的打卡'];
  times: string[] = ['10:24', '09:50', '08:12'];

  cNames: string[] = ['小林', '阿哲', 'Momo'];
  cTexts: string[] = ['回复了你：今天跑得不错', '回复了你：这段配速很稳', '回复了你：明天一起跑'];
  cTimes: string[] = ['09:41', '08:20', '昨天 21:05'];

  jNames: string[] = ['阳光跑奖励', '签到奖励'];
  jTexts: string[] = ['+20 金币已到账', '+5 金币已到账'];
  jTimes: string[] = ['今天 08:00', '昨天 07:30'];

  qNames: string[] = [];
  qTexts: string[] = [];
  qTimes: string[] = [];

  rNames: string[] = ['本院系榜', '全校榜'];
  rTexts: string[] = ['你升至第 8 名', '你进入前 100 名'];
  rTimes: string[] = ['今天 09:00', '前天 20:15'];

  dashes: number[] = [1, 2, 3, 4, 5, 6, 7];

  @State showUser: boolean = false;
  @State uName: string = '';
  @State uText: string = '';
  @State uTime: string = '';
  @State uKind: string = '';

  build() {
    Column() {

      if (this.showUser) {
        Column() {

          Stack({ alignContent: Alignment.Start }) {
            Text(this.uKind)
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
                this.showUser = false;
              })
          }
          .width('100%')
          .height(44)

          Column() {
            Text(this.uName.charAt(0))
              .width(64)
              .height(64)
              .borderRadius(32)
              .backgroundColor('#E9EEF2')
              .fontSize(20)
              .fontColor('#16324F')
              .textAlign(TextAlign.Center)

            Text(this.uName)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor('#12213A')
              .margin({ top: 12 })

            Text(this.uKind)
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

            Text(this.uText)
              .fontSize(13)
              .fontColor('#2A3B4A')
              .lineHeight(21)
              .margin({ top: 8 })

            Text(this.uTime)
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
        .backgroundColor('#F2F4F6')
        .padding({ left: 16, right: 16, top: 16 })
      }

      else {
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
                this.back();
              })
          }
          .width('100%')
          .height(44)

          Column() {

            if (this.type === 0) {
              ForEach(this.gTimes, (time: string, i: number) => {
                Row() {
                  Text(this.gNames[i].charAt(0))
                    .width(32)
                    .height(32)
                    .borderRadius(16)
                    .backgroundColor('#F0F2F4')
                    .fontSize(12)
                    .fontColor('#5C6B75')
                    .textAlign(TextAlign.Center)

                  Column() {
                    Row() {
                      Text(this.gNames[i])
                        .fontSize(12)
                        .fontWeight(FontWeight.Medium)
                        .fontColor('#12213A')
                      Text(this.gTexts[i])
                        .fontSize(12)
                        .fontColor('#5C6B75')
                        .margin({ left: 6 })
                    }

                    Text(time)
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
                  this.uName = this.gNames[i];
                  this.uText = this.gTexts[i];
                  this.uTime = time;
                  this.uKind = this.title;
                  this.showUser = true;
                })
              }, (time: string, i: number) => 'g' + i.toString())
            }

            else if (this.type === 1) {
              ForEach(this.times, (time: string, i: number) => {
                Row() {
                  Text(this.names[i].charAt(0))
                    .width(32)
                    .height(32)
                    .borderRadius(16)
                    .backgroundColor('#F0F2F4')
                    .fontSize(12)
                    .fontColor('#5C6B75')
                    .textAlign(TextAlign.Center)

                  Column() {
                    Row() {
                      Text(this.names[i])
                        .fontSize(12)
                        .fontWeight(FontWeight.Medium)
                        .fontColor('#12213A')
                      Text(this.texts[i])
                        .fontSize(12)
                        .fontColor('#5C6B75')
                        .margin({ left: 6 })
                    }

                    Text(time)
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
                  this.uName = this.names[i];
                  this.uText = this.texts[i];
                  this.uTime = time;
                  this.uKind = this.title;
                  this.showUser = true;
                })
              }, (time: string, i: number) => 'like' + i.toString())
            }

            else if (this.type === 2) {
              ForEach(this.cTimes, (time: string, i: number) => {
                Row() {
                  Text(this.cNames[i].charAt(0))
                    .width(32)
                    .height(32)
                    .borderRadius(16)
                    .backgroundColor('#F0F2F4')
                    .fontSize(12)
                    .fontColor('#5C6B75')
                    .textAlign(TextAlign.Center)

                  Column() {
                    Row() {
                      Text(this.cNames[i])
                        .fontSize(12)
                        .fontWeight(FontWeight.Medium)
                        .fontColor('#12213A')
                      Text(this.cTexts[i])
                        .fontSize(12)
                        .fontColor('#5C6B75')
                        .margin({ left: 6 })
                    }

                    Text(time)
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
                  this.uName = this.cNames[i];
                  this.uText = this.cTexts[i];
                  this.uTime = time;
                  this.uKind = this.title;
                  this.showUser = true;
                })
              }, (time: string, i: number) => 'comment' + i.toString())
            }

            else if (this.type === 3) {
              ForEach(this.jTimes, (time: string, i: number) => {
                Row() {
                  Text(this.jNames[i].charAt(0))
                    .width(32)
                    .height(32)
                    .borderRadius(16)
                    .backgroundColor('#F0F2F4')
                    .fontSize(12)
                    .fontColor('#5C6B75')
                    .textAlign(TextAlign.Center)

                  Column() {
                    Row() {
                      Text(this.jNames[i])
                        .fontSize(12)
                        .fontWeight(FontWeight.Medium)
                        .fontColor('#12213A')
                      Text(this.jTexts[i])
                        .fontSize(12)
                        .fontColor('#5C6B75')
                        .margin({ left: 6 })
                    }

                    Text(time)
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
                  this.uName = this.jNames[i];
                  this.uText = this.jTexts[i];
                  this.uTime = time;
                  this.uKind = this.title;
                  this.showUser = true;
                })
              }, (time: string, i: number) => 'coin' + i.toString())
            }

            else if (this.type === 4) {
              if (this.qTimes.length === 0) {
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
                    ForEach(this.dashes, (n: number) => {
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
                ForEach(this.qTimes, (time: string, i: number) => {
                  Row() {
                    Text(this.qNames[i].charAt(0))
                      .width(32)
                      .height(32)
                      .borderRadius(16)
                      .backgroundColor('#F0F2F4')
                      .fontSize(12)
                      .fontColor('#5C6B75')
                      .textAlign(TextAlign.Center)

                    Column() {
                      Row() {
                        Text(this.qNames[i])
                          .fontSize(12)
                          .fontWeight(FontWeight.Medium)
                          .fontColor('#12213A')
                        Text(this.qTexts[i])
                          .fontSize(12)
                          .fontColor('#5C6B75')
                          .margin({ left: 6 })
                      }

                      Text(time)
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
                    this.uName = this.qNames[i];
                    this.uText = this.qTexts[i];
                    this.uTime = time;
                    this.uKind = this.title;
                    this.showUser = true;
                  })
                }, (time: string, i: number) => 'treasure' + i.toString())
              }
            }

            else {
              ForEach(this.rTimes, (time: string, i: number) => {
                Row() {
                  Text(this.rNames[i].charAt(0))
                    .width(32)
                    .height(32)
                    .borderRadius(16)
                    .backgroundColor('#F0F2F4')
                    .fontSize(12)
                    .fontColor('#5C6B75')
                    .textAlign(TextAlign.Center)

                  Column() {
                    Row() {
                      Text(this.rNames[i])
                        .fontSize(12)
                        .fontWeight(FontWeight.Medium)
                        .fontColor('#12213A')
                      Text(this.rTexts[i])
                        .fontSize(12)
                        .fontColor('#5C6B75')
                        .margin({ left: 6 })
                    }

                    Text(time)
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
                  this.uName = this.rNames[i];
                  this.uText = this.rTexts[i];
                  this.uTime = time;
                  this.uKind = this.title;
                  this.showUser = true;
                })
              }, (time: string, i: number) => 'rank' + i.toString())
            }
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 16 })

          Blank()
        }
        .width('100%')
        .height('100%')
        .backgroundColor('#F2F4F6')
      }
    }
    .width('100%')
    .height('100%')
  }
}
