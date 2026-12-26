#!/usr/bin/env node
/**
 * Generates real Google Play Store icon (512x512) & feature graphic (1024x500)
 * from Keepers of the Kingdom's authentic icon artwork into `store_assets/`.
 * Phone screenshots (01..04) are captured directly from Flutter widgets via
 * `flutter test test/capture_store_screenshots_test.dart`.
 */

import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';

const require = createRequire(import.meta.url);
const root = process.cwd();
const outDir = path.resolve(root, 'store_assets');
fs.mkdirSync(outDir, { recursive: true });

const pwCandidates = [
  path.resolve(root, 'node_modules/playwright'),
  path.resolve(root, '../../alive-ng-app/node_modules/playwright'),
  path.resolve(root, '../alive-ng-app/node_modules/playwright'),
];
const pwPath = pwCandidates.find((p) => fs.existsSync(p));
if (!pwPath) {
  throw new Error('Playwright not found in node_modules or alive-ng-app/node_modules.');
}
const { chromium } = require(pwPath);

const browserExe = [
  'C:/Program Files/Google/Chrome/Application/chrome.exe',
  'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe',
  '/usr/bin/chromium',
  '/usr/bin/google-chrome',
].find((p) => fs.existsSync(p));

const iconPngPath = path.resolve(root, 'assets/brand/app_icon_1024.png');
const iconDataUri = `data:image/png;base64,${fs.readFileSync(iconPngPath).toString('base64')}`;

async function run() {
  const browser = await chromium.launch({
    executablePath: browserExe,
    headless: true,
    args: ['--no-sandbox', '--disable-gpu-sandbox'],
  });
  try {
    const iconPage = await browser.newPage({ viewport: { width: 512, height: 512 }, deviceScaleFactor: 1 });
    await iconPage.setContent(`<html><body style="margin:0;padding:0;background:#070D1D;"><img src="${iconDataUri}" width="512" height="512" style="display:block;"/></body></html>`);
    await iconPage.screenshot({ path: path.join(outDir, 'app_icon_512.png') });
    await iconPage.close();

    const fgPage = await browser.newPage({ viewport: { width: 1024, height: 500 }, deviceScaleFactor: 1 });
    await fgPage.setContent(`
      <html><body style="margin:0;width:1024px;height:500px;background:linear-gradient(135deg,#070D1D 0%,#0E1B3A 60%,#162447 100%);display:flex;align-items:center;justify-content:center;font-family:system-ui,-apple-system,sans-serif;color:#F8FAFC;">
        <div style="display:flex;align-items:center;gap:42px;padding:0 64px;">
          <img src="${iconDataUri}" width="220" height="220" style="border-radius:44px;box-shadow:0 18px 40px rgba(0,0,0,0.45);" />
          <div>
            <div style="font-size:16px;letter-spacing:3px;font-weight:700;color:#FACC15;text-transform:uppercase;margin-bottom:10px;">ALIVE-NG Ministry</div>
            <div style="font-size:48px;font-weight:900;line-height:1.1;margin-bottom:14px;">Keepers of the Kingdom</div>
            <div style="font-size:22px;color:#CBD5E1;font-weight:500;">Standing Strong in Today's Battle for Truth</div>
          </div>
        </div>
      </body></html>
    `);
    await fgPage.screenshot({ path: path.join(outDir, 'feature_graphic_1024x500.png') });
    await fgPage.close();
  } finally {
    await browser.close();
  }
  console.log('Generated app_icon_512.png & feature_graphic_1024x500.png cleanly.');
}

run().catch((err) => {
  console.error(err);
  process.exit(1);
});
