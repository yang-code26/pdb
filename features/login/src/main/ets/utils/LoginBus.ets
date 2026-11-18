export class LoginBus {
  static onLoginSuccess: (() => void) | null = null

  static notifyLoginSuccess(): void {
    if (LoginBus.onLoginSuccess !== null) {
      LoginBus.onLoginSuccess()
    }
  }
}
