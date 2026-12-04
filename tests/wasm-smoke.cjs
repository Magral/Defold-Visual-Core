const assert = require('node:assert/strict');
const fs = require('node:fs');
const http = require('node:http');
const path = require('node:path');
const { chromium } = require('playwright');

const root = path.resolve(process.argv[2]);
const types = { '.html': 'text/html', '.js': 'application/javascript', '.wasm': 'application/wasm' };

async function main() {
    const server = http.createServer((request, response) => {
        const pathname = new URL(request.url, 'http://localhost').pathname;
        if (pathname === "/favicon.ico") {
            response.writeHead(204).end();
            return;
        }
        const file = path.resolve(root, '.' + (pathname === '/' ? '/index.html' : pathname));
        if (!file.startsWith(root + path.sep) || !fs.existsSync(file)) {
            response.writeHead(404).end();
            return;
        }
        response.setHeader('Content-Type', types[path.extname(file)] || 'application/octet-stream');
        fs.createReadStream(file).pipe(response);
    });
    await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
    let browser;
    try {
        browser = await chromium.launch({
            executablePath: process.env.CHROMIUM_PATH || undefined,
            args: ['--no-sandbox', '--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'],
        });
        const page = await browser.newPage({ viewport: { width: 960, height: 640 } });
        const errors = [];
        const modes = new Set();
        page.on('pageerror', (error) => errors.push(error.message));
        page.on('console', (message) => {
            const text = message.text();
            const match = text.match(/VCORE_MODE (\w+)/);
            if (match) modes.add(match[1]);
            if (message.type() === 'error' || /ERROR:(SCRIPT|GRAPHICS|RENDER|RESOURCE)/.test(text)) errors.push(text);
        });
        const finished = page.waitForEvent('console', {
            predicate: (message) => message.text().includes('VCORE_CATALOG_OK'),
            timeout: 30000,
        });
        finished.catch(() => {});
        await page.goto('http://127.0.0.1:' + server.address().port);
        try {
            await finished;
        } catch (error) {
            throw new Error('Catalog did not finish. Modes: ' + [...modes] + '. Errors: ' + errors, { cause: error });
        }
        assert.deepEqual([...modes], ['noise', 'water', 'tissue', 'atmosphere', 'impact', 'slash', 'lightning', 'biome_surface', 'fire', 'smoke', 'fog', 'dissolve',
            'geometry', 'particles', 'animation', 'surface_texture', 'surface_normal', 'outline', 'glow', 'magic_circle', 'cracks', 'camera', 'flora', 'crystal', 'light_mask', 'shadow', 'membrane', 'bioluminescence', 'texture_atlas', 'clouds', 'vegetation', 'caustics', 'rain', 'snow', 'sandstorm', 'spores', 'aquatic', 'aurora', 'vegetation_field', 'palette_swap', 'isometric_grid', 'decals', 'volume_form', 'volume_normal', 'volume_sphere', 'light_rays']);
        const canvas = page.locator('canvas').first();
        const bounds = await canvas.boundingBox();
        assert(bounds);
        const selected = page.waitForEvent('console', {
            predicate: (message) => message.text().includes('VCORE_SELECTED noise'),
            timeout: 5000,
        });
        selected.catch(() => {});
        await canvas.click({ position: { x: bounds.width * 0.80, y: bounds.height * (640-548)/640 }, delay: 180 });
        await selected;
        const after = await canvas.screenshot();
        const next = page.waitForEvent('console', {
            predicate: (message) => message.text().includes('VCORE_SELECTED water'),
            timeout: 5000,
        });
        next.catch(() => {});
        await page.keyboard.press('ArrowRight', { delay: 180 });
        await next;
        const water = await canvas.screenshot();
        const pageTwo=page.waitForEvent('console',{predicate:m=>m.text().includes('VCORE_SELECTED geometry'),timeout:5000});
        pageTwo.catch(()=>{});
        await canvas.click({position:{x:bounds.width*858/960,y:bounds.height*(640-104)/640},delay:180});
        await pageTwo;
        const pageThree=page.waitForEvent('console',{predicate:m=>m.text().includes('VCORE_SELECTED light_mask'),timeout:5000});
        pageThree.catch(()=>{});
        await canvas.click({position:{x:bounds.width*858/960,y:bounds.height*(640-104)/640},delay:180});
        await pageThree;
        const lightMaskPreview = await canvas.screenshot();
        const shadowSelected=page.waitForEvent('console',{predicate:m=>m.text().includes('VCORE_SELECTED shadow'),timeout:5000});
        shadowSelected.catch(()=>{});
        await canvas.click({position:{x:bounds.width*858/960,y:bounds.height*(640-513)/640},delay:180});
        await shadowSelected;
        const shadowPreview = await canvas.screenshot();
        assert(!shadowPreview.equals(lightMaskPreview), 'Shadow generator should produce its own preview');
        const aquatic=page.waitForEvent('console',{predicate:m=>m.text().includes('VCORE_SELECTED aquatic'),timeout:5000});
        aquatic.catch(()=>{});
        await canvas.click({position:{x:bounds.width*858/960,y:bounds.height*(640-104)/640},delay:180});
        await aquatic;
        const aurora=page.waitForEvent('console',{predicate:m=>m.text().includes('VCORE_SELECTED aurora'),timeout:5000});
        aurora.catch(()=>{});
        await canvas.click({position:{x:bounds.width*858/960,y:bounds.height*(640-513)/640},delay:180});
        await aurora;
        const field=page.waitForEvent('console',{predicate:m=>m.text().includes('VCORE_SELECTED vegetation_field'),timeout:5000});
        field.catch(()=>{});
        await canvas.click({position:{x:bounds.width*858/960,y:bounds.height*(640-478)/640},delay:180});
        await field;
        const palette=page.waitForEvent('console',{predicate:m=>m.text().includes('VCORE_SELECTED palette_swap'),timeout:5000});
        palette.catch(()=>{});
        await canvas.click({position:{x:bounds.width*858/960,y:bounds.height*(640-443)/640},delay:180});
        await palette;
        const palettePreview=await canvas.screenshot();
        assert(!palettePreview.equals(after), 'Palette remapping should produce a distinct sprite preview');
        await canvas.click({position:{x:bounds.width*111/960,y:bounds.height*(640-42)/640},delay:180});
        await page.waitForTimeout(200);
        const paletteVariantPreview=await canvas.screenshot();
        assert(!paletteVariantPreview.equals(palettePreview),
            'Changing the palette variant should recolor the sprite');
        const isometric=page.waitForEvent('console',{predicate:m=>m.text().includes('VCORE_SELECTED isometric_grid'),timeout:5000});
        isometric.catch(()=>{});
        await canvas.click({position:{x:bounds.width*858/960,y:bounds.height*(640-408)/640},delay:180});
        await isometric;
        const isometricPreview=await canvas.screenshot();
        assert(!isometricPreview.equals(paletteVariantPreview),
            'Isometric projection should produce a distinct tile-map preview');
        const volume=page.waitForEvent('console',{predicate:m=>m.text().includes('VCORE_SELECTED volume_form'),timeout:5000});
        volume.catch(()=>{});
        await canvas.click({position:{x:bounds.width*858/960,y:bounds.height*(640-338)/640},delay:180});
        await volume;
        const volumePreview=await canvas.screenshot();
        assert(!volumePreview.equals(isometricPreview),'Volume form should show a distinct preview');
        const volumeNormal=page.waitForEvent('console',{predicate:m=>m.text().includes('VCORE_SELECTED volume_normal'),timeout:5000});
        volumeNormal.catch(()=>{});
        await canvas.click({position:{x:bounds.width*858/960,y:bounds.height*(640-303)/640},delay:180});
        await volumeNormal;
        assert(!(await canvas.screenshot()).equals(volumePreview),'Normal map must differ from color preview');
        assert(!after.equals(water), 'Changing effects should change the rendered canvas');
        assert.deepEqual(errors, []);
        if (process.argv[3]) fs.writeFileSync(process.argv[3], after);
        console.log('Defold WASM catalog and input smoke passed');
    } finally {
        if (browser) await browser.close();
        await new Promise((resolve) => server.close(resolve));
    }
}
main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});
