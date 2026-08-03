import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { auto: Boolean }

  connect() {
    if (!this.autoValue || this.constructor.printed) return

    this.constructor.printed = true

    if (document.readyState === "complete") {
      requestAnimationFrame(() => this.now())
    } else {
      window.addEventListener("load", () => this.now(), { once: true })
    }
  }

  now() {
    window.print()
  }
}
