import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["form"]
  static values = { modelName: String }

  updateAction(event) {
    const recordId = event.target.value
    if (!recordId) return

    const endpoint = `/${this.modelNameValue}s/${recordId}/reactivate`
    this.formTarget.action = endpoint
  }
}
