const assert = require("node:assert/strict");
const fs = require("node:fs");
const http = require("node:http");
const path = require("node:path");
const { chromium } = require("playwright");

const root = path.resolve(process.argv[2]);
const screenshotPath = process.argv[3];
const types = { ".html": "text/html", ".js": "application/javascript", ".wasm": "application/wasm" };

async function main() {
    const server = http.createServer((request, response) => {
        const pathname = new URL(request.url, "http://localhost").pathname;
        if (pathname === "/favicon.ico") { response.writeHead(204).end(); return; }
        const file = path.resolve(root, "." + (pathname === "/" ? "/index.html" : pathname));
        if (!file.startsWith(root + path.sep) || !fs.existsSync(file)) { response.writeHead(404).end(); return; }
        response.setHeader("Content-Type", types[path.extname(file)] || "application/octet-stream");
        fs.createReadStream(file).pipe(response);
    });
    await new Promise(resolve => server.listen(0, "127.0.0.1", resolve));
    let browser;
    try {
        browser = await chromium.launch({ executablePath: process.env.CHROMIUM_PATH || undefined,
            args: ["--no-sandbox", "--use-gl=angle", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"] });
        const page = await browser.newPage({ viewport: { width: 720, height: 720 } });
        const errors = [];
        page.on("pageerror", error => errors.push(error.message));
        page.on("console", message => {
            const text = message.text();
            if (message.type() === "error" || /ERROR:(SCRIPT|GRAPHICS|RENDER|RESOURCE)/.test(text)) errors.push(text);
        });
        const ready = page.waitForEvent("console", { predicate: message => message.text().includes("SURFACE_PREVIEW_READY"), timeout: 30000 });
        const orbReady = page.waitForEvent("console", { predicate: message => message.text().includes("SURFACE_ORB_READY"), timeout: 30000 });
        ready.catch(() => {});
        orbReady.catch(() => {});
        await page.goto("http://127.0.0.1:" + server.address().port);
        await Promise.all([ready, orbReady]);
        const canvas = page.locator("canvas").first();
        const bounds = await canvas.boundingBox();
        assert(bounds, "Defold canvas was not created");
        await page.mouse.move(bounds.x + 180, bounds.y + 330);
        await page.waitForTimeout(150);
        const first = await canvas.screenshot();
        await page.mouse.move(bounds.x + 540, bounds.y + 430);
        await page.waitForTimeout(250);
        const second = await canvas.screenshot();
        assert(!first.equals(second), "Moving the point light should change the surface material");
        assert.deepEqual(errors, []);
        if (screenshotPath) fs.writeFileSync(screenshotPath, second);
        console.log("Defold 2D surface material runtime smoke passed");
    } finally {
        if (browser) await browser.close();
        await new Promise(resolve => server.close(resolve));
    }
}
main().catch(error => { console.error(error); process.exitCode = 1; });
