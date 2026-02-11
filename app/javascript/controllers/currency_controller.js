import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "hidden"]

  connect() {
    this.formatInitialValue()
  }

  formatInitialValue() {
    if (this.hiddenTarget.value) {
      this.inputTarget.value = this.formatCurrency(this.hiddenTarget.value)
    }
  }

  input(event) {
    let value = event.target.value.replace(/\D/g, "")

    // Convert to decimal (e.g. 1234 -> 12.34)
    let decimalValue = (parseFloat(value) / 100).toFixed(2)

    // Update hidden field for form submission
    this.hiddenTarget.value = decimalValue

    // Format display value
    event.target.value = this.formatCurrency(decimalValue)
  }

  formatCurrency(value) {
    if (!value || isNaN(value)) return ""

    return new Intl.NumberFormat("pt-BR", {
      minimumFractionDigits: 2,
      maximumFractionDigits: 2
    }).format(value)
  }
}
