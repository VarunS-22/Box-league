require "rails_helper"

RSpec.describe "UI theme", type: :system do
  it "follows a change in the system preference despite a saved browser theme" do
    page.driver.browser.execute_cdp("Emulation.setEmulatedMedia", features: [{name: "prefers-color-scheme", value: "light"}])
    visit "/privacy"
    page.execute_script("localStorage.setItem('theme', 'dark')")
    page.refresh
    expect(page).to have_selector("html:not(.dark)[data-theme=light]", visible: :all)

    page.driver.browser.execute_cdp("Emulation.setEmulatedMedia", features: [{name: "prefers-color-scheme", value: "dark"}])
    expect(page).to have_selector("html.dark[data-theme=dark]", visible: :all)
  ensure
    page.driver.browser.execute_cdp("Emulation.setEmulatedMedia", features: [])
  end
end
