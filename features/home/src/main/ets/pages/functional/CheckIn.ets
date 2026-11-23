@ComponentV2
export struct CheckIn {
  build() {
    Column({ space: 16 }) {
      Text('连续打卡')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor('#12213A')

      Text('记录每日运动，坚持养成运动习惯')
        .fontSize(14)
        .fontColor('#5C6B75')
    }
    .width('100%')
    .height('100%')
    .padding(20)
    .backgroundColor('#F4F7F9')

  }
}
