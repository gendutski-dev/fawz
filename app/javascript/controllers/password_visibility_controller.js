import { Controller } from "@hotwired/stimulus";

// Label tombol tetap; status dibacakan lewat aria-pressed.
export default class extends Controller {
  static targets = ["input", "toggle", "icon"];

  toggle() {
    const show = this.inputTarget.type === "password";
    this.inputTarget.type = show ? "text" : "password";
    this.toggleTarget.setAttribute("aria-pressed", show);
    this.toggleTarget.setAttribute("aria-label", show ? this.toggleTarget.dataset.hideLabel : this.toggleTarget.dataset.showLabel);
    this.iconTarget.classList.toggle("fa-eye", !show);
    this.iconTarget.classList.toggle("fa-eye-slash", show);
  }
}
