import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["content"]

  show() {
    this.contentTarget.classList.remove("invisible", "opacity-0", "scale-95")
    this.contentTarget.classList.add("opacity-100", "scale-100")
  }

  hide() {
    this.contentTarget.classList.add("invisible", "opacity-0", "scale-95")
    this.contentTarget.classList.remove("opacity-100", "scale-100")
  }
}
