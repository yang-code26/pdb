import all from "./all"

@ComponentV2
 export default struct finding{
  @Local currentIndex: number = 0
  tabArr:string[] = ['全部','跑步日记','约跑搭子','装备','影视','校内','求助','省钱','情感']
  @Builder TabItem(title:string,index:number){
    Text(title)
      .fontSize(16)
      .backgroundColor(this.currentIndex == index ? '#16324F' : Color.White)
      .fontColor(this.currentIndex == index ? Color.White : Color.Black)
      .padding({left:15,right:15,top:5,bottom:5})
      .borderRadius(10)
      .onClick(() => {
        this.currentIndex = index
      })
  }
  build(){
    // Column(){
    //   Scroll(){
    //     Row(){
    //       ForEach(this.tabArr,(title:string,index:number) => {
    //         this.TabItem(title,index)
    //       })
    //     }
    //     .justifyContent(FlexAlign.Start)
    //     .padding({left:12,right:12,top:6})
    //   }
    //   .width('100%')
    //   .height(32)
    //   .scrollable(ScrollDirection.Horizontal)
    //   .scrollBar(BarState.Off)
    //   .layoutWeight(1)
    //
    //   Tabs({index:this.currentIndex}){
    //     TabContent(){
    //       all()
    //     }
    //     TabContent(){Text('跑步日记')}
    //     TabContent(){Text('约跑搭子')}
    //     TabContent(){Text('装备')}
    //   }
    //   .layoutWeight(1)
    //   .barOverlap(true)
    //   .padding(0)
    // }
    // .width('100%')
    // .height('100%')
    Tabs({ index: this.currentIndex }) {
      ForEach(this.tabArr, (title: string, index: number) => {
        TabContent() {
          if (index === 0) {
            all()
          } else {
            Column() {
              Text(title).fontSize(20)
            }
            .width('100%').height('100%')
            .justifyContent(FlexAlign.Center)
          }
        }.tabBar(this.TabItem(title, index))
      }, (title: string, index: number) => index.toString())
    }
    .barMode(BarMode.Scrollable)   // 标签栏可横向滚动
    .width('100%')
    .height('100%')
    .onChange((index: number) => { this.currentIndex = index })

  }
}
