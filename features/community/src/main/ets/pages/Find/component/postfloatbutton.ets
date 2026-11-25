import { HMRouterMgr } from '@hadss/hmrouter';

@ComponentV2
export default struct PostFloatButton {
  build() {
    Row({ space: 10 }) {
      Stack() {
        Circle()
          .fill('#C1502E')
          .width(26)
          .height(26)
        Text('+')
          .fontColor(Color.White)
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
      }
      Text('发帖')
        .fontColor(Color.White)
        .fontSize(17)
        .fontWeight(FontWeight.Bold)
    }
    .padding({ left: 14, right: 22, top: 9, bottom: 9 })
    .backgroundColor('#12213A')
    .borderRadius(100)
    .shadow({ radius: 20, color: '#44000000', offsetX: 0, offsetY: 9 })
    .onClick(() => {
      HMRouterMgr.push({ navigationId: 'mainNavId', pageUrl: 'PostPage' })
    })
  }
}
