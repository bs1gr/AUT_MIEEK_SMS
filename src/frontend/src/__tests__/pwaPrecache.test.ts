/**
 * The service worker's precache list leaves favicon.ico out (plan todo 93).
 *
 * Capacitor's local server answers /favicon.ico with an empty response on purpose, so a precache
 * list that names it fails the worker's install and the offline cache never exists inside the
 * Android app (seen on a phone and on an emulator, Capacitor 8 and 9). Workbox's glob also picks
 * up every `ico` file, so both the named assets and the ignore list matter. The Android release
 * is built with a plain `npm run build` (release-android-apk.yml, android-build.yml), so the
 * list is the same for every build: no build mode may bring the file back.
 *
 * vite.config.ts is not loaded here (it needs a Vite build), so the last test reads it to make
 * sure both lists come from the function and nothing names the file again.
 */
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { describe, expect, it } from 'vitest';
import { precacheAssets } from '../../pwaPrecache';

const viteConfig = () => readFileSync(resolve(__dirname, '../../vite.config.ts'), 'utf-8');

describe('precacheAssets', () => {
  it('names no favicon.ico and keeps the other icons', () => {
    const { includeAssets } = precacheAssets();
    expect(includeAssets).toEqual(['favicon.svg', 'apple-touch-icon.png']);
  });

  it('keeps the glob from finding favicon.ico, and keeps the old ignores', () => {
    const { globIgnores } = precacheAssets();
    expect(globIgnores).toEqual(['**/node_modules/**/*', './**/*.map', '**/favicon.ico']);
  });

  it('vite.config.ts takes both lists from it and does not name the file again', () => {
    const config = viteConfig();
    expect(config).toContain("import { precacheAssets } from './pwaPrecache'");
    expect(config).toMatch(/const \{ includeAssets, globIgnores \} = precacheAssets\(\)/);
    expect(config).toMatch(/\bincludeAssets,/);
    expect(config).toMatch(/\bglobIgnores,/);
    expect(config).not.toContain("'favicon.ico'");
  });

  it('the Android workflows build the web app with the plain build, not an Android mode', () => {
    // If one of them moves to `--mode android` or `build:android`, the base path changes too
    // (`./` instead of `/`): that needs its own check on a device, so make it a decision.
    const root = resolve(__dirname, '../../../..');
    for (const file of ['release-android-apk.yml', 'android-build.yml']) {
      const workflow = readFileSync(resolve(root, '.github/workflows', file), 'utf-8');
      expect(workflow).toMatch(/(run:\s*|^\s*)npm run build\s*$/m);
      expect(workflow).not.toMatch(/--mode android|build:android/);
    }
  });
});
