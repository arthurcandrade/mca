import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["objectName", "description", "additiveTermContainer", "additiveTermSelect", "baseContractContainer"]

  connect() {
    this.toggleAdditiveTermType()
  }

  autofill(event) {
    const { dataset } = event.detail
    if (!dataset.id) return

    if (this.hasObjectNameTarget && dataset.objectName) {
      this.objectNameTarget.value = dataset.objectName
    }

    if (this.hasDescriptionTarget && dataset.description) {
      this.descriptionTarget.value = dataset.description
    }

    // Refresh toggle state after autofill if contract_type is changed
    this.toggleAdditiveTermType()
  }

  toggleAdditiveTermType() {
    if (!this.hasAdditiveTermContainerTarget || !this.hasAdditiveTermSelectTarget) return

    const select = this.element.querySelector('select[name*="contract_type"]')
    if (!select) return

    const isBase = (select.value === 'contrato_base')

    // Use 'invisible' for the small column to preserve grid space
    this.additiveTermContainerTarget.classList.toggle('invisible', isBase)
    this.additiveTermSelectTarget.disabled = isBase
    if (isBase) this.additiveTermSelectTarget.value = ''

    // Use 'hidden' for the full-width container as it takes a whole row
    if (this.hasBaseContractContainerTarget) {
      this.baseContractContainerTarget.classList.toggle('hidden', isBase)
      
      if (isBase) {
        const baseInput = this.baseContractContainerTarget.querySelector('input[type="hidden"]')
        const baseDisplay = this.baseContractContainerTarget.querySelector('input[type="text"]')
        if (baseInput) baseInput.value = ''
        if (baseDisplay) baseDisplay.value = ''
      }
    }
  }
}
