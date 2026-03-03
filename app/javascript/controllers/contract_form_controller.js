import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["objectName", "description"]

  autofill(event) {
    const { dataset } = event.detail

    if (this.hasObjectNameTarget && dataset.objectName) {
      this.objectNameTarget.value = dataset.objectName
    }

    if (this.hasDescriptionTarget && dataset.description) {
      this.descriptionTarget.value = dataset.description
    }
  }
}
