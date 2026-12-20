import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [ "timeSlot", "sleepField" ]

  connect() {
    this.toggleSleepField()
  }

  toggleSleepField() {
    const isMorning = this.timeSlotTarget.value === "morning"
    const sleepInput = this.sleepFieldTarget.querySelector("input")

    this.sleepFieldTarget.hidden = !isMorning
    sleepInput.disabled = !isMorning
    sleepInput.required = isMorning
  }
}
