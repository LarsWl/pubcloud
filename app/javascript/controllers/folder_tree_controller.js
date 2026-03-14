import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  hoverOn(event) {
    event.currentTarget.classList.add("is-hovered")
  }

  hoverOff(event) {
    event.currentTarget.classList.remove("is-hovered")
  }

  // Keyboard nav foundation — to be filled in a future iteration
  handleKeydown(_event) {}
}
