import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { name: String, detail: Object }

  connect() {
    window.dispatchEvent(new CustomEvent(this.nameValue, { detail: this.detailValue }))
    this.element.remove()
  }
}
