import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["select", "season"]

  connect() {
    this.filter()
  }

  filter() {
    const selectedYear = this.selectTarget.value.trim()

    this.seasonTargets.forEach((el) => {
      const seasonYear = (el.dataset.year || "").trim()
      el.classList.toggle("hidden", seasonYear !== selectedYear)
    })
  }
}