import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this.mask()
  }

  mask() {
    this.element.addEventListener('input', (e) => {
      let value = e.target.value.replace(/\D/g, '')

      if (value.length > 8) {
        value = value.slice(0, 8)
      }

      if (value.length > 5) {
        value = value.replace(/^(\d{5})(\d{1,3}).*/, '$1-$2')
      }

      e.target.value = value
    })
  }

  // To allow other controllers (like cnpj_search) to trigger mask update
  updateMask() {
    const event = new Event('input')
    this.element.dispatchEvent(event)
  }
}
