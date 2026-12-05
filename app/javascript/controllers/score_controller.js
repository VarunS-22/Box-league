import { Controller } from "@hotwired/stimulus"

// Live status for the squash score form: says whether the match is over, which game is needed next,
// or what is wrong with a game, and turns off inputs and Submit that do not apply yet.
// The server's Match#squash_score validation is the authority; this only helps while typing.
export default class extends Controller {
  static targets = ["input", "status", "statusTitle", "submit"]
  static values = { bestOf: Number, playerOne: String, playerTwo: String, messages: Object }

  connect() {
    this.update()
    this.element.addEventListener("input", this.update)
  }

  disconnect() {
    this.element.removeEventListener("input", this.update)
  }

  update = () => {
    const games = this.games()
    const toWin = Math.floor(this.bestOfValue / 2) + 1
    const won = { one: 0, two: 0 }
    let problem = null
    let over = false
    let nextGame = null

    games.forEach(({ game, one, two }) => {
      const blank = one === null && two === null
      if (blank) {
        if (nextGame === null && !over && problem === null) nextGame = game
        return
      }
      if (problem) return
      if (over) problem = this.format("after_win", { game })
      else if (nextGame !== null) problem = this.format("gap", { game })
      else if (one === null || two === null) problem = this.format("both_scores", { game })
      else if (!this.finished(one, two)) problem = this.format("unfinished", { game, one, two })
      else {
        won[one > two ? "one" : "two"] += 1
        if (Math.max(won.one, won.two) === toWin) over = true
      }
    })

    let title
    if (problem) title = problem
    else if (over) {
      const winner = won.one > won.two ? this.playerOneValue : this.playerTwoValue
      title = this.format("over", { winner, score: `${Math.max(won.one, won.two)}–${Math.min(won.one, won.two)}` })
    } else title = this.format("next_game", { game: nextGame ?? 1 })

    this.statusTitleTarget.textContent = title
    if (problem) this.statusTarget.dataset.variant = "destructive"
    else delete this.statusTarget.dataset.variant
    if (this.hasSubmitTarget) this.submitTarget.disabled = !over || Boolean(problem)

    // Turn off blank games that are not needed: after the match is over, or beyond the next game.
    games.forEach(({ game, one, two, inputs }) => {
      const blank = one === null && two === null
      const needed = !over && (nextGame === null || game <= nextGame)
      inputs.forEach((input) => {
        input.disabled = blank && !needed
      })
    })
  }

  games() {
    const byGame = new Map()
    this.inputTargets.forEach((input) => {
      const game = Number(input.dataset.game)
      if (!byGame.has(game)) byGame.set(game, { game, one: null, two: null, inputs: [] })
      const entry = byGame.get(game)
      entry[input.dataset.side] = input.value === "" ? null : Number(input.value)
      entry.inputs.push(input)
    })
    return [...byGame.values()].sort((a, b) => a.game - b.game)
  }

  finished(one, two) {
    const high = Math.max(one, two)
    const low = Math.min(one, two)
    return high >= 11 && high - low >= 2 && (high === 11 || high - low === 2)
  }

  format(key, values) {
    return Object.entries(values).reduce(
      (text, [name, value]) => text.replaceAll(`%{${name}}`, value),
      this.messagesValue[key] ?? key,
    )
  }
}
