// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"

// Global helpers for legacy compatibility and easy dispatching
window.showModal = (id, options = {}) => {
  window.dispatchEvent(new CustomEvent("modal:show", { detail: { id, ...options } }))
}

window.hideModal = (id) => {
  window.dispatchEvent(new CustomEvent("modal:hide", { detail: { id } }))
}

window.hideAllModals = () => {
  window.dispatchEvent(new CustomEvent("modal:hide-all"))
}

window.showDeleteModal = (url, message) => {
  window.showModal("deleteModal", { url, message: `Tem certeza que deseja excluir ${message}?` })
}
