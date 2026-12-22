/**
 * What the service worker precaches (plan todo 93).
 *
 * Capacitor's local server (WebViewLocalServer) answers /favicon.ico with an empty response on
 * purpose, although the file is in the APK. A precache list that names it makes the worker's
 * install fail ("bad-precaching-response"), so inside the Android app the offline cache was never
 * installed. favicon.ico is therefore left out of the list in every build, both from the assets
 * named one by one and from the `ico` files the glob finds. The Android release is built with a
 * plain `npm run build`, the same as the web, so no build mode could tell the two apart. The
 * browser still fetches the file for its tab icon; favicon.svg stays in the list.
 */
export const FAVICON_ICO = 'favicon.ico';

export function precacheAssets() {
  return {
    includeAssets: ['favicon.svg', 'apple-touch-icon.png'],
    globIgnores: ['**/node_modules/**/*', './**/*.map', `**/${FAVICON_ICO}`],
  };
}
