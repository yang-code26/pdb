import all from './all'

/**
 * 「发现」Tab 的内容容器。
 * 频道切换（全部 / 跑步日记 / 约跑搭子 / 装备 / 求助 / 其他）已下沉到 all 组件内部，
 * 这里不再套一层 Tabs —— 之前每个 TabContent 只放了一行占位文字，
 * 点进分类就是"内容加载不出来"，而且双层 Tabs 还会互相抢手势。
 */
@ComponentV2
export default struct finding {
  build() {
    Column() {
      all()
    }
    .width('100%')
    .height('100%')
  }
}
