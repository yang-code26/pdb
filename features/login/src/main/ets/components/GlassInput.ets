
@ComponentV2
export struct  GlassInput{
  @Param placeholder:string=''
  @Local focused:boolean=false
  @Param isPassWord : boolean = false
  @Event onValueChange : (value:string) => void = () => {}
  @Param value: string = ''
  build() {
    TextInput({placeholder:this.placeholder,text:this.value})
      .type(this.isPassWord?InputType.Password:InputType.Normal)
      .fontColor(Color.White)
      .backgroundColor('rgba(255,255,255,0.12)')
      .placeholderColor('#f3909b94')
      .placeholderFont({size:14})
      .borderRadius(12)
      .showPasswordIcon(this.isPassWord)
      .onFocus(() => { this.focused = true })
      .onBlur(() => { this.focused = false })
      .border({
        width:this.focused ? 1.5 : 1,
        color:this.focused ? 'rgba(132, 195, 90, 1.00)' : 'rgba(255,255,255,0.18)'
      })
      .onChange((value:string) => {
        this.onValueChange(value)
      })
  }
}