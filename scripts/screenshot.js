// Opens the app in a real browser with no window, logs in, and saves a picture
// of each page at two widths. Run through bin/screenshot, which starts the app.
//
// It logs in as the first user scripts/create_data.rb makes, so pages only a
// member can see are photographed as a member sees them.
const { chromium } = require("playwright")

const address = "http://localhost:3000"
const folder = process.argv[2]
const pages = process.argv.slice(3)
const widths = { wide: { width: 1280, height: 800 }, phone: { width: 390, height: 844 } }

async function main() {
  const browser = await chromium.launch()
  for (const [name, size] of Object.entries(widths)) {
    const context = await browser.newContext({ viewport: size })
    const page = await context.newPage()

    await page.goto(address + "/login")
    await page.fill("input[name=email]", process.env.SCREENSHOT_EMAIL || "ben@example.com")
    await page.fill("input[name=password]", process.env.SCREENSHOT_PASSWORD || "tacos123")
    await page.click("form button")
    await page.waitForLoadState("networkidle")

    for (const path of pages) {
      await page.goto(address + path, { waitUntil: "networkidle" })
      const file = folder + "/" + (path.replace(/[^a-z0-9]+/gi, "-").replace(/^-|-$/g, "") || "home") + "-" + name + ".png"
      await page.screenshot({ path: file, fullPage: true })
      console.log("  " + file)
    }
    await context.close()
  }
  await browser.close()
}

main().catch(function (error) {
  console.error("Screenshots failed: " + error.message)
  process.exit(1)
})
