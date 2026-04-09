import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="dropdown"
export default class extends Controller {
  static targets = ["menu", "icon"]

  connect() {
    this.closeOnOutsideClick = this.closeOnOutsideClick.bind(this)
  }

  toggle(event) {
    event.preventDefault()
    event.stopPropagation()

    if (this.isOpen) {
      this.hide()
    } else {
      this.show()
    }
  }

  show() {
    // Notify other dropdowns to close
    window.dispatchEvent(new CustomEvent("dropdown:open", { detail: { controller: this } }))

    this.menuTarget.classList.remove("opacity-0", "invisible")
    this.menuTarget.classList.add("opacity-100", "visible")
    if (this.hasIconTarget) this.iconTarget.classList.add("rotate-180")
    this.isOpen = true
    document.addEventListener("click", this.closeOnOutsideClick)

    // Listen for other dropdowns opening
    this._onOtherDropdownOpen = (event) => {
      if (event.detail.controller !== this) this.hide()
    }
    window.addEventListener("dropdown:open", this._onOtherDropdownOpen)
  }

  hide() {
    this.menuTarget.classList.add("opacity-0", "invisible")
    this.menuTarget.classList.remove("opacity-100", "visible")
    if (this.hasIconTarget) this.iconTarget.classList.remove("rotate-180")
    this.isOpen = false
    document.removeEventListener("click", this.closeOnOutsideClick)
    window.removeEventListener("dropdown:open", this._onOtherDropdownOpen)
  }

  closeOnOutsideClick(event) {
    if (!this.element.contains(event.target)) {
      this.hide()
    }
  }

  disconnect() {
    document.removeEventListener("click", this.closeOnOutsideClick)
    if (this._onOtherDropdownOpen) {
      window.removeEventListener("dropdown:open", this._onOtherDropdownOpen)
    }
  }
}
