import { HMNavigation } from '@hadss/hmrouter'
import { Coin } from '@pdb/coin'
import { Community } from '@pdb/community'
import { Home } from '@pdb/home'
import { ShanXinPage } from '@pdb/message'
import { Mine } from '@pdb/mine'
import { TabBarData, TabsInfo, Type } from '../model/TabBarModel'

@Entry
@ComponentV2
struct MainPage {
  @Local currentIndex: number = 0

  @Builder
  tabBarBuilder(tabInfo: TabBarData) {
    Column({ space: 5 }) {
      Image(this.currentIndex == tabInfo.id ? tabInfo.activeIcon : tabInfo.defaultIcon)
        .width(24)
      Text(tabInfo.title)
        .fontColor(this.currentIndex == tabInfo.id ? Color.Red : "#7d7d7d")
        .fontSize(10)
    }
  }

  build() {
    Column() {
      HMNavigation({
        navigationId:'mainNavId'
      }){
        Tabs({ index: this.currentIndex }) {
          ForEach(TabsInfo, (tabInfo: TabBarData, index: number) => {
            TabContent() {

              if (index == Type.Home) {
                Home()
              }
              else if (index == Type.Community) {
                Community()
              }
              else if (index == Type.Coin) {
                Coin()
              }
              else if (index == Type.Message) {
                ShanXinPage()
              }
              else if (index == Type.Mine) {
                Mine()
              }
            }
            .tabBar(this.tabBarBuilder(tabInfo))
          }, (tabInfo: TabBarData) => tabInfo.id.toString())
        }
        .onChange((index: number) => {
          this.currentIndex = index
          console.log(index + '')
        })
        .barMode(BarMode.Fixed)
        .barPosition(BarPosition.End)
        .animationDuration(0)
      }

    }
  }
}

