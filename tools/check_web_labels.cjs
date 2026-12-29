// Local Godot Web test. Use a fresh Chromium context and retain every error,
// including errors before the Godot loading panel disappears.
const {chromium} = require("playwright");
const fs = require("node:fs");
const path = require("node:path");

async function run() {
  const url = new URL(process.argv[2]);
  const dir = process.env.CAST_OUTPUT;
  if (url.protocol !== "http:" || !["127.0.0.1", "localhost"].includes(url.hostname) || !dir) {
    throw new Error("Expected a local Web export and CAST_OUTPUT");
  }
  fs.mkdirSync(dir, {recursive: true});
  if (fs.readdirSync(dir).length) throw new Error("Use an empty output directory");
  const errors = [];
  let phase = "load";
  const browser = await chromium.launch({
    executablePath: process.env.CHROMIUM,
    args: ["--no-first-run", "--use-gl=angle", "--use-angle=swiftshader",
      "--enable-unsafe-swiftshader", "--disable-dev-shm-usage", "--disable-background-networking"]
  });
  try {
    const page = await browser.newPage({viewport: {width: 704, height: 396}});
    page.on("console", m => {
      if (m.type() === "error") errors.push({phase, text: m.text()});
    });
    page.on("pageerror", e => errors.push({phase, text: String(e)}));
    page.on("crash", () => errors.push({phase, text: "crash"}));
    const frames = count => page.evaluate(n => new Promise(resolve => {
      function tick() {
        if (n-- > 0) requestAnimationFrame(tick);
        else resolve();
      }
      requestAnimationFrame(tick);
    }), count);
    const shot = async name => {
      await page.screenshot({path: path.join(dir, name + ".jpg"), quality: 96, timeout: 120000});
      console.log(name, errors.length);
    };
    await page.goto(url.href, {waitUntil: "domcontentloaded", timeout: 40000});
    await page.waitForSelector("#load", {state: "detached", timeout: 150000});
    await frames(6);
    await shot("menu");
    phase = "selection";
    await page.keyboard.press("ArrowRight");
    await frames(5);
    await shot("selection");
    phase = "M01";
    await page.keyboard.press("Enter");
    await frames(6);
    await page.keyboard.press("Escape");
    await frames(5);
    await shot("street");
    await page.keyboard.down("w");
    await frames(20);
    await page.keyboard.up("w");
    await shot("move");
    if (errors.length) throw new Error(errors.length + " browser errors");
    console.log("WEB CONSOLE PASS");
  } finally {
    fs.writeFileSync(path.join(dir, "console.json"), JSON.stringify(errors, null, 2));
    await browser.close();
  }
}
run().catch(error => { console.error(error); process.exitCode = 1; });
