import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "cnpjInfo", "loader", "errorFlash", "errorMessage",
    "name", "trade", "postalCode", "streetAddress",
    "district", "city", "state", "complement"
  ]

  connect() {
    this.hideLoader()
    this.hideError()
  }

  SearchCnpj(event) {
    const rawValue = event.target.value
    const numericValue = rawValue.replace(/\D/g, "")

    if (numericValue.length !== 14) return

    this.showLoader()
    this.hideError()
    this.disableFields()

    fetch(`/search_cnpj?q=${numericValue}`)
      .then(response => {
        if (!response.ok) {
          throw response
        }
        return response.json()
      })
      .then(data => {
        if (data.success) {
          this.populateFields(data)
        }
      })
      .catch(async (errorResponse) => {
        let errorMsg = "CNPJ não encontrado."
        if (errorResponse.json) {
          try {
            const errorData = await errorResponse.json()
            if (errorData.error) errorMsg = errorData.error
          } catch (e) { }
        }

        this.showError(errorMsg)
      })
      .finally(() => {
        this.hideLoader()
        this.enableFields()
      })
  }

  populateFields(data) {
    if (this.hasNameTarget) this.nameTarget.value = data.supplier.name || ""
    if (this.hasTradeTarget) this.tradeTarget.value = data.supplier.trade || ""

    if (this.hasPostalCodeTarget) this.postalCodeTarget.value = data.address.postal_code || ""
    if (this.hasStreetAddressTarget) this.streetAddressTarget.value = data.address.street_address || ""
    if (this.hasDistrictTarget) this.districtTarget.value = data.address.district || ""
    if (this.hasCityTarget) this.cityTarget.value = data.address.city || ""
    if (this.hasStateTarget) this.stateTarget.value = data.address.state || ""
    if (this.hasComplementTarget) this.complementTarget.value = data.address.complement || ""

    // Dispatch input events to trigger validations/masks if other JS relies on them
    this.hasNameTarget && this.nameTarget.dispatchEvent(new Event('input', { bubbles: true }))
    this.hasPostalCodeTarget && this.postalCodeTarget.dispatchEvent(new Event('input', { bubbles: true }))
  }

  showLoader() {
    if (this.hasLoaderTarget) this.loaderTarget.classList.remove("hidden")
    if (this.hasCnpjInfoTarget) this.cnpjInfoTarget.classList.add("hidden")
  }

  hideLoader() {
    if (this.hasLoaderTarget) this.loaderTarget.classList.add("hidden")
    if (this.hasCnpjInfoTarget) this.cnpjInfoTarget.classList.remove("hidden")
  }

  showError(message) {
    if (this.hasErrorMessageTarget) Object.assign(this.errorMessageTarget, { textContent: message })
    if (this.hasErrorFlashTarget) {
      this.errorFlashTarget.classList.remove("hidden")
      // Auto-hide after 5 seconds
      setTimeout(() => {
        this.hideError()
      }, 5000)
    }
  }

  hideError() {
    if (this.hasErrorFlashTarget) this.errorFlashTarget.classList.add("hidden")
  }

  disableFields() {
    const fields = [
      this.hasNameTarget ? this.nameTarget : null,
      this.hasTradeTarget ? this.tradeTarget : null,
      this.hasPostalCodeTarget ? this.postalCodeTarget : null,
      this.hasStreetAddressTarget ? this.streetAddressTarget : null,
      this.hasDistrictTarget ? this.districtTarget : null,
      this.hasCityTarget ? this.cityTarget : null,
      this.hasStateTarget ? this.stateTarget : null,
      this.hasComplementTarget ? this.complementTarget : null
    ].filter(Boolean)

    fields.forEach(f => {
      f.setAttribute("readonly", true)
      f.classList.add("bg-gray-100")
    })
  }

  enableFields() {
    const fields = [
      this.hasNameTarget ? this.nameTarget : null,
      this.hasTradeTarget ? this.tradeTarget : null,
      this.hasPostalCodeTarget ? this.postalCodeTarget : null,
      this.hasStreetAddressTarget ? this.streetAddressTarget : null,
      this.hasDistrictTarget ? this.districtTarget : null,
      this.hasCityTarget ? this.cityTarget : null,
      this.hasStateTarget ? this.stateTarget : null,
      this.hasComplementTarget ? this.complementTarget : null
    ].filter(Boolean)

    fields.forEach(f => {
      f.removeAttribute("readonly")
      f.classList.remove("bg-gray-100")
    })
  }
}
