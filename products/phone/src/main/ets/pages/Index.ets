import { HMNavigation } from '@hadss/hmrouter'
import { Coin } from '@pdb/coin'
import { Community } from '@pdb/community'
import { Home } from '@pdb/home'
import { Message } from '@pdb/message'
import { Mine } from '@pdb/mine'
import { Run } from '@pdb/run'
@Entry
@ComponentV2
struct Index {
  build() {
    Column(){
      // Home()
      // Community()
      // Coin()
      // Message()
      // Mine()
      // Run()
      // Text('我这是26.11.14 11:03测试的一条Git命令是否好用')
      // Text('测试')
        HMNavigation({
          navigationId:'mainNavigation',
          homePageUrl:'PrivacyPage'
        })
    }
    .width('100%')
    .height('100%')
  }
}