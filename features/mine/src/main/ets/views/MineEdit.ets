import { HMRouter, HMRouterMgr } from '@hadss/hmrouter'
import { promptAction } from '@kit.ArkUI'
import { MineApi, ProfileVO } from '../api/MineApi'
import { TopBar } from './TopBar'

interface ProfileItem {
  label: string
  value: string
  // hasArrow?: boolean
}

// 六款默认头像，顺序与 Mine.ets 的 DEFAULT_AVATARS 保持一致（都按 user_id 哈希分配）
const DEFAULT_AVATARS: Resource[] = [
  $r('app.media.avatar_01'),
  $r('app.media.avatar_02'),
  $r('app.media.avatar_03'),
  $r('app.media.avatar_04'),
  $r('app.media.avatar_05'),
  $r('app.media.avatar_06')
]

// @Entry
@HMRouter({ pageUrl: 'MineEditPage' })
@ComponentV2
export struct MineEdit {
  @Local isEditing: boolean = false
  @Local PROFILE: ProfileItem[] = [
  { label: '用户名', value: '未填写' },
  { label: '简介', value: '未填写' },
  { label: '性别', value: '未填写' },
  { label: '生日', value: '未填写' },
  { label: '星座', value: '未填写' },
  { label: '人格类型', value: '未填写' },
  { label: '位置', value: '未填写' }
]
  // 后端返回的完整资料，保存时把没编辑的字段原样带回，避免被空值覆盖
  @Local currentProfile: ProfileVO = {
    id: 0, phoneNumber: '', avatar: '', nickName: '', status: 1,
    intro: '', gender: '', birthday: '', constellation: '', personality: '', location: ''
  }
  // 默认头像：与"我的"页同一套算法，按 user_id 稳定分配，本页显示的和"我的"页永远是同一张
  @Local currentAvatar: Resource = $r('app.media.avatar_06')

  aboutToAppear(): void {
    this.loadProfile()
  }

  async loadProfile(): Promise<void> {
    try {
      const result = await MineApi.getProfile()
      if (result.code === 200 && result.data) {
        this.currentProfile = result.data
        // 头像与"我的"页同一套规则：用 user_id 做哈希再对 6 取模，两个页面显示的必定是同一张
        if (result.data.user_id !== undefined && result.data.user_id.length > 0) {
          let h: number = 0
          for (let i = 0; i < result.data.user_id.length; i++) {
            h = (h * 31 + result.data.user_id.charCodeAt(i)) % 1000000
          }
          this.currentAvatar = DEFAULT_AVATARS[h % DEFAULT_AVATARS.length]
        }
        // 按 PROFILE 的顺序回填：用户名/简介/性别/生日/星座/人格类型/位置
        // 整体替换数组，@Local 才能观测到变化并刷新界面
        const values: string[] = [
          result.data.nickName, result.data.intro, result.data.gender,
          result.data.birthday, result.data.constellation,
          result.data.personality, result.data.location
        ]
        const next: ProfileItem[] = []
        for (let i = 0; i < this.PROFILE.length; i++) {
          const filled: string = i < values.length && values[i] !== undefined && values[i].length > 0
            ? values[i] : this.PROFILE[i].value
          next.push({ label: this.PROFILE[i].label, value: filled })
        }
        this.PROFILE = next
      }
    } catch (err) {
      console.error('[MineEdit] 加载资料失败，保留默认值：' + JSON.stringify(err))
    }
  }

  async saveProfile(): Promise<void> {
    const p: ProfileVO = this.currentProfile
    // 把界面上的值写回提交对象
    p.nickName = this.PROFILE[0].value
    p.intro = this.PROFILE[1].value
    p.gender = this.PROFILE[2].value
    p.birthday = this.PROFILE[3].value
    p.constellation = this.PROFILE[4].value
    p.personality = this.PROFILE[5].value
    p.location = this.PROFILE[6].value
    try {
      const result = await MineApi.updateProfile(p)
      if (result.code === 200) {
        promptAction.showToast({ message: '保存成功' })
      } else {
        promptAction.showToast({ message: '保存失败：' + result.msg })
      }
    } catch (err) {
      console.error('[MineEdit] 保存资料失败：' + JSON.stringify(err))
      promptAction.showToast({ message: '保存失败，请检查网络' })
    }
  }

  build() {
    Column() {
      TopBar({ title: '个人资料' })
      Stack() {
        Column() {
        Stack() {
          Column() {
            Stack() {
              Image(this.currentAvatar)
                .width(88)
                .height(88)
                .borderRadius(44)
                .objectFit(ImageFit.Cover)
                .border({ width: 2, color: Color.White })
              Circle()
                .width(18)
                .height(18)
                .fill('#32C5E6')
                .stroke(Color.White)
                .strokeWidth(1.5)
                .position({ x: 60, y: 60 })
              SymbolGlyph($r('sys.symbol.lock'))
                .fontSize(11)
                .fontColor([Color.White])
                .position({ x: 64, y: 64 })
            }
            .width(70)
            .height(70)
            .margin({ top: 20 })
          }
          .width('100%')
          .alignItems(HorizontalAlign.Center)

          Text('更换背景')
            .fontSize(12)
            .fontColor('#FFFFFF')
            .backgroundColor('rgba(120,120,140,0.55)')
            .borderRadius(14)
            .padding({ left: 14, right: 14, top: 6, bottom: 6 })
            .position({ right: 13, bottom: 13 })
            .onClick(() => {
              promptAction.showToast({ message: '背景已更换' })
            })
        }
        .width('100%')
        .height(180)
        .backgroundColor('#929aa8d2')

        Column() {
          Text('基本资料')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#222222')
            .width('100%')
            .padding({ top: 18, bottom: 14,left:5 })

          ForEach(this.PROFILE, (item: ProfileItem) => {
            Row() {
              Text(item.label)
                .fontSize(14)
                .fontColor('#333333')
                .width(80)
              if (this.isEditing) {
                TextInput({text:item.value})
                  .fontSize(14)
                  .fontColor('#333333')
                  .backgroundColor('#F5F5F8')
                  .borderRadius(6)
                  .height(32)
                  .layoutWeight(1)
                  .onChange((v: string) => {
                    item.value = v
                  })
              }else {
                Text(item.value)
                  .fontSize(14)
                  .fontColor('#9A9AA5')
                  .layoutWeight(1)
                  .textAlign(TextAlign.End)
                Text('>')
                  .fontSize(16)
                  .fontColor('#C5C5CC')
                  .margin({ left: 10 })
              }
            }
            .width('calc(100% - 48px)')
            .padding({ top: 16, bottom: 16 })
            .border({ width: { bottom: 0.5 }, color: '#EEEEEE' })
          })
        }
        .width('100%')
        .layoutWeight(1)
        .backgroundColor(Color.White)
        .borderRadius({ topLeft: 24, topRight: 24 })
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F5F5F8')

        Column() {
          Blank()
          Button(this.isEditing?'保存':'编辑资料')
            .width('calc(100% - 48px)')
            .height(45)
            .backgroundColor('#6A0ADB')
            .fontColor(Color.White)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .borderRadius(24)
            .margin({ bottom: 15 })
            .onClick(async () => {
              if (this.isEditing) {
                await this.saveProfile()
              }
              this.isEditing=!this.isEditing
            })
        }
        .width('100%')
        .height('100%')
        .hitTestBehavior(HitTestMode.Transparent)
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
  }
}
