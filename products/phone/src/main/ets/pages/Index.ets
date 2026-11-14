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
      Home()
      Community()
      Coin()
      Message()
      Mine()
      Run()
    }
  }
}