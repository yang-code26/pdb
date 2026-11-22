@ComponentV2
export default struct all{
  @Local cardList: CardItem[] = [
    {img: $rawfile("campus_dusk.jpg"), title:"傍晚的跑道，第4道是我的", sub:"U_562836·跑步日记·2.0w",like:856,msg:132},
    {img: $rawfile("campus_walk.jpg"), title:"跑完步来图书馆，绝配", sub:"书虫·学习·1.2w",like:300,msg:1255},
    {img: $rawfile("field_aerial.jpg"), title:"早起的人已经出发了", sub:"西梓·校园日常·1.7w",like:285,msg:165},
    {img: $rawfile("field_night.jpg"), title:"夜跑团今晚8点，灯光已开", sub:"夜跑团·约跑搭子·3.1w",like:877,msg:167},
    {img: $rawfile("gear_sneakers.jpg"), title:"看台是个好地方", sub:"喜欢夏天·5.2w",like:799,msg:100},
    {img: $rawfile("hero_run_shadow.jpg"), title:"这双鞋陪我跑过整个学期", sub:"鞋控·装备·0.9w",like:211,msg:985},
  ]

  build() {
    Scroll() {
      Column(){
        WaterFlow() {
          ForEach(this.cardList, (item: CardItem) => {
            FlowItem() {
              Column() {
                Image(item.img)
                  .width('100%')
                  .objectFit(ImageFit.Cover)
                  .borderRadius(12)
                Text(item.title)
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .margin({top:8, bottom:4})
                Text(item.sub)
                  .fontSize(13)
                  .fontColor('#666666')
                Row() {
                  if(item.like) {
                    Row() {
                      Text(item.like.toString()).fontSize(12).margin({left:2})
                    }
                  }
                  if(item.msg) {
                    Row(){
                      Text(item.msg.toString()).fontSize(12).margin({left:2})
                    }.margin({left:12})
                  }
                }
                .margin({top:6})
              }
              .width('100%')
              .padding(10)
              .backgroundColor(Color.White)
              .borderRadius(16)
            }
          })
        }
        .columnsTemplate('1fr 1fr')
        .columnsGap(12)
        .rowsGap(12)
        .padding(12)
      }
    }
    .backgroundColor('#f4f4f4')
    .width('100%')
    .height('100%')
  }
}

interface CardItem {
  img: Resource;
  title:string;
  sub:string;
  like?:number;
  msg?:number;
}
