import { HMRouter, HMRouterMgr } from "@hadss/hmrouter";
import { IBestButton } from "@ibestservices/ibest-ui";
import lottie, { AnimationItem } from "@ohos/lottie";


@HMRouter({
  pageUrl:'XunbaoPage'
})
@ComponentV2
export struct XunbaoPage {


  // 构建渲染上下文
  private renderingSettings: RenderingContextSettings = new RenderingContextSettings(true);
  private canvasRenderingContext: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.renderingSettings);
  private animateItem: AnimationItem | null = null;
  private animateName: string = 'xunbao_animation';

  // 页面销毁时释放动画资源
  aboutToDisappear(): void {
    console.info('aboutToDisappear');
    lottie.destroy(this.animateName);
  }
  loadAnimation() {
    this.animateItem = lottie.loadAnimation({
      container: this.canvasRenderingContext,
      renderer: 'canvas', // canvas 渲染模式
      loop: true,
      autoplay: true,
      name: this.animateName,
      contentMode: 'Contain',
      path: 'common/gift.json',
    })
    // 因为动画是异步加载，所以对 animateItem 的操作需要放在动画加载完成回调里操作
    this.animateItem.addEventListener('DOMLoaded', (args: Object): void => {
      // this.animateItem?.changeColor([225, 25, 100, 1]);
      this.animateItem?.play();
    });
  }
  destroy() {
    this.animateItem?.removeEventListener('DOMLoaded');
    lottie.destroy(this.animateName);
    this.animateItem = null;
  }


  build() {
    Column(){
      //顶部返回按键
      Row(){
        IBestButton({
          round:true,
          text:'<',
          color:'#ffded3f5',
          fontColor:'#ff0e0d0d',
          // fontWeight:FontWeight.Bold,
          btnFontSize:20,
          onBtnClick:()=>{
            HMRouterMgr.pop()
          }
        })

        Text('每日寻宝')
          .margin({left:20})
      }
      .width('100%')
      .margin({
        top:40
      })
      // 关联画布
      Canvas(this.canvasRenderingContext)
        .width(220)
        .height(220)
        .backgroundColor(Color.Transparent)
        .onReady(() => {
          // 加载动画
          if (this.animateItem != null) {
            // 可在此生命回调周期中加载动画，可以保证动画尺寸正确
            this.animateItem?.resize();
          } else {
            // 抗锯齿的设置
            this.canvasRenderingContext.imageSmoothingEnabled = true;
            this.canvasRenderingContext.imageSmoothingQuality = 'medium';
            this.loadAnimation();
          }
        })
    }
  }
}