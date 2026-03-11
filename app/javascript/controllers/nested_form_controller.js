import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["template", "target"]

  add(e) {
    e.preventDefault()

    const content = this.templateTarget.innerHTML.replace(
      new RegExp(this.targetTarget.dataset.blueprintId, "g"),
      new Date().getTime()
    )

    this.targetTarget.insertAdjacentHTML("beforeend", content)
  }

  remove(e) {
    e.preventDefault()

    const wrapper = e.target.closest(".nested-form-wrapper")

    if (wrapper.dataset.newRecord === "true") {
      wrapper.remove()
    } else {
      wrapper.style.display = "none"
      const hiddenDestroyInput = wrapper.querySelector("input[name*='_destroy']")
      if (hiddenDestroyInput) {
        hiddenDestroyInput.value = "1"
      }
    }
  }
}
