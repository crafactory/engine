import { describe, expect, it, vi } from 'vitest';
import { webViewBounds, nativeTouchPoint, readTouchHierarchy } from '../scripts/android-touch.mjs';

const node = (app = 'com.crafactory.engine', bounds = '[0,126][1080,2328]') =>
  `<node class="android.webkit.WebView" package="${app}" bounds="${bounds}" />`;

const dumpPath = '/sdcard/engine-acceptance-window.xml';
const hierarchy = `<?xml version="1.0" encoding="UTF-8" standalone="yes" ?><hierarchy rotation="0">${node()}</hierarchy>`;
const killed = Object.assign(new Error('Killed'), {
  status: 137,
  stdout: `UI hierchary dumped to: ${dumpPath}\n`,
});

describe('fresh Android touch hierarchies', () => {
  it('uses the completed snapshot when UIAutomator dies during shutdown', () => {
    const shell = vi
      .fn()
      .mockImplementationOnce(() => {
        throw killed;
      })
      .mockReturnValueOnce(hierarchy);
    const warn = vi.fn();
    expect(readTouchHierarchy(shell, warn)).toBe(hierarchy);
    expect(shell).toHaveBeenNthCalledWith(1, `rm -f ${dumpPath} && uiautomator dump ${dumpPath}`);
    expect(warn).toHaveBeenCalledWith(expect.stringContaining('complete touch snapshot'));
  });
  it('retries a killed partial dump and reads only the next fresh snapshot', () => {
    const shell = vi
      .fn()
      .mockImplementationOnce(() => {
        throw killed;
      })
      .mockReturnValueOnce(hierarchy.replace('</hierarchy>', ''))
      .mockReturnValueOnce('')
      .mockReturnValueOnce(hierarchy);
    expect(readTouchHierarchy(shell, vi.fn())).toBe(hierarchy);
    expect(shell.mock.calls[2]).toEqual(shell.mock.calls[0]);
  });
  it('fails closed after three kills with no snapshot', () => {
    const shell = vi.fn((command) => {
      if (command.includes('uiautomator')) throw killed;
      return '';
    });
    expect(() => readTouchHierarchy(shell, vi.fn())).toThrow('after 3 attempts');
    expect(shell).toHaveBeenCalledTimes(6);
  });
  it('does not recover other shell failures or an incomplete successful dump', () => {
    const offline = Object.assign(new Error('device offline'), { status: 1 });
    const shell = vi.fn(() => {
      throw offline;
    });
    expect(() => readTouchHierarchy(shell, vi.fn())).toThrow(offline);
    expect(shell).toHaveBeenCalledTimes(1);
    expect(() => readTouchHierarchy(() => '', vi.fn())).toThrow('complete touch hierarchy');
  });
});

describe('physical Android WebView touch coordinates', () => {
  it('includes the native system-bar offset for short property fields', () => {
    const bounds = webViewBounds(node(), 'com.crafactory.engine');
    expect(bounds).toEqual({ left: 0, top: 126, right: 1080, bottom: 2328 });
    expect(nativeTouchPoint({ x: 60, y: 300, width: 200, height: 44 }, 2.625, bounds)).toEqual({
      x: 420,
      y: 971,
    });
  });
  it('supports an offset application window without borrowing another app WebView', () => {
    const bounds = webViewBounds(
      node('other.app') + node('com.crafactory.engine', '[80,126][1080,2328]'),
      'com.crafactory.engine',
    );
    expect(nativeTouchPoint({ x: 0, y: 0, width: 44, height: 44 }, 2, bounds)).toEqual({
      x: 124,
      y: 170,
    });
  });
  it('rejects absent application WebViews', () => {
    expect(() => webViewBounds(node('other.app'), 'com.crafactory.engine')).toThrow('one visible');
  });
  it('rejects ambiguous WebViews', () => {
    expect(() => webViewBounds(node() + node(), 'com.crafactory.engine')).toThrow('one visible');
  });
  it('uses the physical container rather than its nested accessibility WebView', () => {
    const outer = node('com.crafactory.engine', '[0,128][1080,1928]').replace(' />', '>');
    const xml =
      outer +
      '<node class="android.view.View">' +
      node('com.crafactory.engine', '[0,128][1080,1930]') +
      '</node></node>';
    expect(webViewBounds(xml, 'com.crafactory.engine')).toEqual({
      left: 0,
      top: 128,
      right: 1080,
      bottom: 1928,
    });
  });
  it('still rejects independent containers with nested accessibility WebViews', () => {
    const container = node().replace(' />', '>') + node() + '</node>';
    expect(() => webViewBounds(container + container, 'com.crafactory.engine')).toThrow(
      'one visible',
    );
  });
  it('rejects empty native view geometry', () => {
    expect(() =>
      webViewBounds(node('com.crafactory.engine', '[0,0][0,0]'), 'com.crafactory.engine'),
    ).toThrow('positive');
  });
  it('rejects offscreen touch targets instead of tapping unrelated system UI', () => {
    expect(() =>
      nativeTouchPoint(
        { x: 0, y: 1000, width: 44, height: 44 },
        3,
        webViewBounds(node(), 'com.crafactory.engine'),
      ),
    ).toThrow('inside');
  });
});
