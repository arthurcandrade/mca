import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["objectName", "description", "additiveTermContainer", "additiveTermSelect", "baseContractContainer"]

  connect() {
    this.toggleAdditiveTermType()
  }

  autofill(event) {
    const { dataset } = event.detail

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

    if (isBase) {
      this.additiveTermContainerTarget.style.display = 'none'
      this.additiveTermSelectTarget.value = ''
      this.additiveTermSelectTarget.disabled = true
      
      if (this.hasBaseContractContainerTarget) {
        this.baseContractContainerTarget.style.display = 'none'
        const baseInput = this.baseContractContainerTarget.querySelector('input[type="hidden"]')
        const baseDisplay = this.baseContractContainerTarget.querySelector('input[type="text"]')
        if (baseInput) baseInput.value = ''
        if (baseDisplay) baseDisplay.value = ''
      }
    } else {
      this.additiveTermContainerTarget.style.display = 'block'
      this.additiveTermSelectTarget.disabled = false
      
      if (this.hasBaseContractContainerTarget) {
        this.baseContractContainerTarget.style.display = 'block'
      }
    }
  }
}
