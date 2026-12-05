const preference = window.matchMedia("(prefers-color-scheme: dark)")

function applyTheme() {
  const root = document.documentElement
  if (root.dataset.themeMode !== "auto") return

  const theme = preference.matches ? "dark" : "light"
  root.classList.toggle("dark", theme === "dark")
  root.dataset.theme = theme
}

preference.addEventListener("change", applyTheme)
document.addEventListener("turbo:before-render", applyTheme)
document.addEventListener("turbo:load", applyTheme)
applyTheme()
