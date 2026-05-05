import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="sidebar-toggle"
export default class extends Controller {
  static targets = ["sidebar", "overlay"]
  static values = { collapsed: Boolean }

  open() {
    this.sidebarTarget.classList.remove("-translate-x-full")
    this.overlayTarget.classList.remove("hidden")
    document.body.classList.add("overflow-hidden", "md:overflow-auto")
  }

  close() {
    this.sidebarTarget.classList.add("-translate-x-full")
    this.overlayTarget.classList.add("hidden")
    document.body.classList.remove("overflow-hidden", "md:overflow-auto")
  }

  toggleDesktop() {
    this.collapsedValue = !this.collapsedValue
  }

  collapsedValueChanged() {
    if (this.collapsedValue) {
      document.body.setAttribute("data-sidebar-collapsed", "true")
      document.cookie = "sidebarCollapsed=true; path=/; max-age=31536000"
    } else {
      document.body.removeAttribute("data-sidebar-collapsed")
      document.cookie = "sidebarCollapsed=false; path=/; max-age=31536000"
    }
  }
}
