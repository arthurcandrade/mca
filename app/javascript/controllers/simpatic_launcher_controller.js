import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { url: String }

  async launch(event) {
    event.preventDefault()

    this.element.disabled = true
    const originalText = this.element.innerHTML
    this.element.innerHTML = "Carregando..."

    try {
      const response = await fetch(this.urlValue, {
        method: "POST",
        headers: {
          "Accept": "application/json",
          "X-CSRF-Token": document.querySelector("meta[name='csrf-token']").content
        }
      })

      const data = await response.json()

      if (response.ok) {
        window.open(data.url, "_blank")
      } else {
        this.showFlashError(data.error || "Ocorreu um erro ao abrir no SIMPATIC.")
      }
    } catch (error) {
      console.error(error)
      this.showFlashError("Falha na comunicação com o servidor.")
    } finally {
      this.element.disabled = false
      this.element.innerHTML = originalText
    }
  }

  showFlashError(message) {
    const flashContainer = document.getElementById("flash-messages")
    if (!flashContainer) return

    const flashHtml = `
      <div class="bg-white border-l-4 px-4 py-3 rounded-lg shadow-lg max-w-sm transition-all duration-300 transform translate-y-0 opacity-100 border-red-500"
           data-flash-message
           data-controller="flash-message">
        <div class="flex justify-between items-center">
          <span class="text-red-700">${message}</span>
          <button class="ml-4 text-gray-400 hover:text-gray-600 transition-colors" data-action="click->flash-message#close">×</button>
        </div>
      </div>
    `
    flashContainer.insertAdjacentHTML("beforeend", flashHtml)
  }
}
