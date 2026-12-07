/* Original physical touch geometry: WebView coordinates do not include system bars. */
import assert from 'node:assert/strict';

/** Read a fresh UIAutomator snapshot, tolerating a killed dump only with complete evidence. */
export function readTouchHierarchy(shell, warn = console.warn) {
  const file = '/sdcard/engine-acceptance-window.xml';
  for (let attempt = 1; ; attempt++) {
    let killed;
    try {
      // Do not dump or read if we could not remove a previous snapshot.
      shell(`rm -f ${file} && uiautomator dump ${file}`);
    } catch (error) {
      if (error?.status !== 137) throw error;
      killed = error;
    }
    // The device may kill UIAutomator as it disconnects, after it has written the XML.
    // An absent file yields empty output; an ADB/transport error still propagates.
    const xml = shell(`if [ -s ${file} ]; then cat ${file}; fi`);
    const complete = /^<\?xml[^>]+\?>\s*<hierarchy\b[^>]*>[\s\S]*<\/hierarchy>\s*$/.test(xml);
    if (complete && (!killed || killed.stdout?.includes(`dumped to: ${file}`))) {
      if (killed) warn('UIAutomator exited 137 after writing a complete touch snapshot');
      return xml;
    }
    if (!killed) throw new Error('UIAutomator did not write a complete touch hierarchy');
    if (attempt === 3)
      throw new Error(
        'UIAutomator exited 137 without a complete touch hierarchy after 3 attempts',
        {
          cause: killed,
        },
      );
    warn(`UIAutomator exited 137 before a usable touch snapshot (attempt ${attempt}/3)`);
  }
}

export function webViewBounds(xml, app) {
  // Android exposes an accessibility WebView inside the native WebView container.
  // Use the outer physical viewport, not that virtual child's slightly taller bounds.
  const views = [];
  const stack = [];
  for (const node of xml.match(/<\/?node\b[^>]*>/g) ?? []) {
    if (node.startsWith('</')) {
      stack.pop();
      continue;
    }
    const owned =
      node.includes('class="android.webkit.WebView"') && node.includes(`package="${app}"`);
    if (owned && !stack.includes(true)) views.push(node);
    if (!node.endsWith('/>')) stack.push(owned);
  }
  assert.equal(views.length, 1, 'Expected one visible application WebView');
  const match = /bounds="\[(-?\d+),(-?\d+)\]\[(-?\d+),(-?\d+)\]"/.exec(views[0]);
  assert(match, 'Expected absolute native WebView bounds');
  const [left, top, right, bottom] = match.slice(1).map(Number);
  assert(right > left && bottom > top, 'Expected positive WebView area');
  return { left, top, right, bottom };
}

export function nativeTouchPoint(rect, ratio, bounds) {
  assert(
    rect && rect.width > 0 && rect.height > 0 && Number.isFinite(ratio) && ratio > 0,
    'Expected visible touch geometry',
  );
  const x = Math.round(bounds.left + (rect.x + Math.min(rect.width / 2, 100)) * ratio);
  const y = Math.round(bounds.top + (rect.y + Math.min(rect.height / 2, 100)) * ratio);
  assert(
    x >= bounds.left && x < bounds.right && y >= bounds.top && y < bounds.bottom,
    'Touch must stay inside the native WebView',
  );
  return { x, y };
}
