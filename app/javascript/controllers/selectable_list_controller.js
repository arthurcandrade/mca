import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "display", "dropdown"]

  connect() {
    this.updateDisplay()
  }

  showDropdown() {
    this.dropdownTarget.classList.remove("hidden")
  }

  hideDropdown() {
    // Delay hiding to allow click event on list items to register
    setTimeout(() => {
      this.dropdownTarget.classList.add("hidden")
    }, 200)
  }

  select(event) {
    const { id, label } = event.currentTarget.dataset

    this.inputTarget.value = id
    this.displayTarget.value = label

    this.dropdownTarget.classList.add("hidden")

    // Dispatch a custom event to notify other controllers (e.g. for autofill)
    this.element.dispatchEvent(new CustomEvent("selectable-list:selected", {
      detail: { dataset: event.currentTarget.dataset },
      bubbles: true
    }))
  }

  updateDisplay() {
    // Could fetch initial label if needed, but assuming empty or pre-filled from server on edit
  }
}
