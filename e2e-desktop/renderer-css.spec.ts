import { test, expect, _electron as electron } from '@playwright/test';
import fs from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import { nativeTestEnv } from './native-env';

test('renderer plugins can set and clear CSS properties on HTML and SVG elements', async () => {
  const work = await fs.mkdtemp(path.join(os.tmpdir(), 'engine-renderer-css-'));
  const root = path.join(work, 'vault');
  const profile = path.join(work, 'profile');
  try {
    const plugin = path.join(root, '.crafactory/plugins/css-probe');
    await fs.mkdir(plugin, { recursive: true });
    await fs.writeFile(path.join(root, 'Test.md'), '# Test');
    await fs.writeFile(
      path.join(plugin, 'manifest.json'),
      JSON.stringify({ id: 'css-probe', name: 'CSS probe', version: '1.0.0' }),
    );
    await fs.writeFile(
      path.join(plugin, 'main.js'),
      `const { Plugin } = require('obsidian');
       module.exports = class extends Plugin {
         onload() {
           const html = document.createElement('div');
           const svg = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
           html.setCssProps({ '--fixture-height': '40px', 'min-width': '20px' });
           const original = html.style.getPropertyValue('--fixture-height');
           svg.setCssProps({ '--fixture-height': '24px' });
           html.setCssProps({ '--fixture-height': '' });
           window.__cssProbe = [
             original, html.style.getPropertyValue('--fixture-height'),
             html.style.minWidth, svg.style.getPropertyValue('--fixture-height')
           ];
         }
       };`,
    );
    const executablePath = process.env.E2E_EXECUTABLE_PATH;
    const app = await electron.launch({
      executablePath,
      args: [
        '--no-sandbox',
        ...(executablePath ? [] : [path.resolve('electron/main.cjs')]),
        '--vault',
        root,
        '--user-data-dir=' + profile,
      ],
      env: nativeTestEnv(work),
    });
    try {
      const page = await app.firstWindow();
      await page.getByRole('button', { name: 'Settings', exact: true }).click();
      await page.getByRole('button', { name: 'Community plugins', exact: true }).click();
      await page.getByLabel('Runtime for CSS probe', { exact: true }).selectOption('renderer');
      await page.getByRole('switch', { name: 'Enable CSS probe', exact: true }).click();
      await page.getByTestId('dialog-submit').click();
      await expect
        .poll(() => page.evaluate(() => (window as Window & { __cssProbe?: string[] }).__cssProbe))
        .toEqual(['40px', '', '20px', '24px']);
    } finally {
      await app.close();
    }
  } finally {
    await fs.rm(work, { recursive: true, force: true });
  }
});
