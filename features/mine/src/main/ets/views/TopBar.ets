import { HMRouterMgr } from "@hadss/hmrouter"

@ComponentV2
export struct TopBar {
  @Param title:string = ''
  build() {
    Row(){
      SymbolGlyph($r('sys.symbol.chevron_left'))
        .fontSize(30)
        .fontWeight(FontWeight.Bold)
        .fontColor(['#333333'])
        .onClick(() => {
          HMRouterMgr.pop()
        })
      Text(this.title)
        .fontWeight(FontWeight.Bold)
        .fontSize(20)
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
    }.padding({left:20,right:40,top:20,bottom:10})
    .backgroundColor(Color.White)
    .margin({top:15})
  }
}