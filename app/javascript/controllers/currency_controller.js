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

    if (value === "" || value === "0") {
      this.hiddenTarget.value = "0.00"
      event.target.value = ""
      return
    }

    // Convert to decimal (e.g. 1234 -> 12.34)
    let amount = parseFloat(value) / 100
    let decimalValue = amount.toFixed(2)

    // Update hidden field for form submission with comma as decimal separator
    this.hiddenTarget.value = decimalValue.replace(".", ",")

    // Format display value
    this.inputTarget.value = this.formatCurrency(decimalValue)
  }

  formatCurrency(value) {
    if (!value) return ""

    // Normalize string: convert pt-BR comma to decimal point for JS parsing
    let normalizedValue = value.toString().replace(",", ".")
    if (isNaN(normalizedValue)) return ""

    return new Intl.NumberFormat("pt-BR", {
      minimumFractionDigits: 2,
      maximumFractionDigits: 2
    }).format(normalizedValue)
  }
}
