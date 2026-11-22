@ComponentV2
export struct CampusRun {
  build() {
    Column({ space: 16 }) {
      Text('校园跑')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor('#12213A')

      Text('查看校园跑步路线和运动记录')
        .fontSize(14)
        .fontColor('#5C6B75')
    }
    .width('100%')
    .height('100%')
    .padding(20)
    .backgroundColor('#F4F7F9')
  }
}
