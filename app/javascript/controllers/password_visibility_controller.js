import { Controller } from "@hotwired/stimulus";

// Label tombol tetap; status dibacakan lewat aria-pressed.
export default class extends Controller {
  static targets = ["input"];

  toggle(event) {
    const show = this.inputTarget.type === "password";
    this.inputTarget.type = show ? "text" : "password";
    event.currentTarget.setAttribute("aria-pressed", show);
    event.currentTarget.classList.toggle("bg-fawz-soft", show);
  }
}
