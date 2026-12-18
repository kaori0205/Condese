import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [ "code", "latitude", "longitude", "status", "requestButton" ]

  request() {
    if (!window.isSecureContext || !navigator.geolocation) {
      this.statusTarget.textContent = "このブラウザーまたは接続では位置情報を利用できません。HTTPS接続をご確認ください。"
      return
    }

    this.requestButtonTarget.disabled = true
    this.statusTarget.textContent = "位置情報を取得しています..."
    navigator.geolocation.getCurrentPosition(
      ({ coords }) => this.saveCoordinates(coords),
      (error) => this.showLocationError(error),
      { enableHighAccuracy: false, maximumAge: 300000, timeout: 15000 }
    )
  }

  clear() {
    this.codeTarget.value = ""
    this.latitudeTarget.value = ""
    this.longitudeTarget.value = ""
    this.statusTarget.textContent = "地域設定を解除しました。変更を保存すると反映されます。"
  }

  saveCoordinates(coords) {
    const latitude = Number(coords.latitude.toFixed(3))
    const longitude = Number(coords.longitude.toFixed(3))

    this.latitudeTarget.value = latitude
    this.longitudeTarget.value = longitude
    this.codeTarget.value = "browser-location"
    this.statusTarget.textContent = "現在地を取得しました。変更を保存すると天気情報に反映されます。"
    this.requestButtonTarget.disabled = false
  }

  showLocationError(error) {
    const messages = {
      1: "位置情報の利用が許可されませんでした。ブラウザーの設定をご確認ください。",
      2: "現在地を特定できませんでした。場所を変えてもう一度お試しください。",
      3: "位置情報の取得がタイムアウトしました。もう一度お試しください。"
    }

    this.statusTarget.textContent = messages[error.code] || "位置情報を取得できませんでした。"
    this.requestButtonTarget.disabled = false
  }
}
