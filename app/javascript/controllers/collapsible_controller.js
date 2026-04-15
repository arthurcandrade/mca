import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="collapsible"
export default class extends Controller {
  static targets = ["content", "button", "icon"]
  static values = { expanded: { type: Boolean, default: false } }

  connect() {
    this.updateState()
  }

  toggle(event) {
    if (event) {
      event.preventDefault()
      event.stopPropagation()
    }
    this.expandedValue = !this.expandedValue
    this.updateState()
  }

  stopPropagation(event) {
    event.stopPropagation()
  }

  updateState() {
    if (this.expandedValue) {
      this.expand()
    } else {
      this.collapse()
    }
  }

  expand() {
    this.contentTarget.classList.remove("grid-rows-[0fr]", "opacity-0")
    this.contentTarget.classList.add("grid-rows-[1fr]", "opacity-100", "pb-4")

    if (this.hasButtonTarget) {
      this.buttonTargets.forEach(btn => btn.classList.remove("hidden"))
    }

    if (this.hasIconTarget) {
      this.iconTarget.classList.add("rotate-180")
    }
  }

  collapse() {
    this.contentTarget.classList.add("grid-rows-[0fr]", "opacity-0")
    this.contentTarget.classList.remove("grid-rows-[1fr]", "opacity-100", "pb-4")

    if (this.hasButtonTarget) {
      this.buttonTargets.forEach(btn => btn.classList.add("hidden"))
    }

    if (this.hasIconTarget) {
      this.iconTarget.classList.remove("rotate-180")
    }
  }
}
