import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="modal"
export default class extends Controller {
  static targets = ["container", "message", "form"]

  connect() {
    console.log("Modal controller connected to:", this.element.id)
    if (this.hasContainerTarget) {
      this.isOpen = this.containerTarget.style.visibility === "visible"
    }

    this.boundHandleGlobalShow = this.handleGlobalEvent.bind(this, "show")
    this.boundHandleGlobalHide = this.handleGlobalEvent.bind(this, "hide")
    this.boundHandleGlobalHideAll = this.hide.bind(this)

    window.addEventListener("modal:show", this.boundHandleGlobalShow)
    window.addEventListener("modal:hide", this.boundHandleGlobalHide)
    window.addEventListener("modal:hide-all", this.boundHandleGlobalHideAll)
  }

  handleGlobalEvent(action, event) {
    console.log("Global event received:", action, event.detail?.id)
    const id = event.detail?.id
    if (id && id !== this.element.id) return

    if (action === "show") {
      this.show(event)
    } else {
      this.hide(event)
    }
  }

  show(event) {
    // 1. Try to get ID from event.detail (CustomEvent)
    // 2. Try to get ID from event.params (Stimulus Action Params)
    // 3. Try to get ID from data-modal-id-param on event.target or its parent

    let id = event?.detail?.id || event?.params?.id

    if (!id && event?.target && typeof event.target.closest === "function") {
      const target = event.target.closest('[data-modal-id-param]')
      if (target) id = target.dataset.modalIdParam
    }

    console.log("Show called for ID:", id, "Current element ID:", this.element.id)

    // If an ID was provided AND it doesn't match this modal, ignore it
    if (id && id !== this.element.id) return

    if (event && typeof event.preventDefault === "function") event.preventDefault()

    // Similarly for url and message
    let url = event?.detail?.url || event?.params?.url
    let message = event?.detail?.message || event?.params?.message

    if (!url && event?.target && typeof event.target.closest === "function") {
      const target = event.target.closest('[data-modal-url-param]')
      if (target) url = target.dataset.modalUrlParam
    }

    if (!message && event?.target && typeof event.target.closest === "function") {
      const target = event.target.closest('[data-modal-message-param]')
      if (target) message = target.dataset.modalMessageParam
    }

    if (this.hasMessageTarget && message) {
      this.messageTarget.textContent = message
    }

    if (this.hasFormTarget && url) {
      this.formTarget.action = url
    }

    this.containerTarget.style.visibility = "visible"
    this.containerTarget.removeAttribute("inert")
    this.containerTarget.removeAttribute("aria-hidden")

    this.containerTarget.classList.remove("opacity-0")
    this.containerTarget.classList.add("opacity-100")
  }

  hide(event) {
    let id = event?.detail?.id || event?.params?.id

    if (!id && event?.target && typeof event.target.closest === "function") {
      const target = event.target.closest('[data-modal-id-param]')
      if (target) id = target.dataset.modalIdParam
    }

    // If an ID was provided AND it doesn't match this modal, ignore it
    if (id && id !== this.element.id) return

    if (event && typeof event.preventDefault === "function") event.preventDefault()

    this.containerTarget.style.visibility = "hidden"
    this.containerTarget.setAttribute("inert", "")
    this.containerTarget.setAttribute("aria-hidden", "true")

    this.containerTarget.classList.add("opacity-0")
    this.containerTarget.classList.remove("opacity-100")
  }

  disconnect() {
    window.removeEventListener("modal:show", this.boundHandleGlobalShow)
    window.removeEventListener("modal:hide", this.boundHandleGlobalHide)
    window.removeEventListener("modal:hide-all", this.boundHandleGlobalHideAll)
  }

  // To support legacy showModal(id) style calls if necessary,
  // but better to use Stimulus actions everywhere.

  closeBackground(event) {
    if (event.target === event.currentTarget) {
      this.hide()
    }
  }
}
