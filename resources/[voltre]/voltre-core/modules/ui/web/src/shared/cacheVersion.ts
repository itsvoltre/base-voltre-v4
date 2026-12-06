import { useState, useEffect, useSyncExternalStore } from 'react';

// ---------------------------------------------------------------------------
// Cache version store – updated via NUI message from client Lua
// ---------------------------------------------------------------------------

let _version = 0;
const _listeners = new Set<() => void>();

function subscribe(cb: () => void) {
  _listeners.add(cb);
  return () => { _listeners.delete(cb); };
}

function getSnapshot() {
  return _version;
}

function setCacheVersion(v: number) {
  if (v === _version) return;
  _version = v;
  _listeners.forEach(l => l());
}

// Listen for NUI messages from client Lua
window.addEventListener('message', (e) => {
  if (e.data?.action === 'cacheVersion' && typeof e.data.version === 'number') {
    setCacheVersion(e.data.version);
  }
});

// ---------------------------------------------------------------------------
// Public API
// ---------------------------------------------------------------------------

/**
 * Build a versioned image URL from voltre-cache.
 * Usage: cacheImg('items/bread.webp') → 'nui://voltre-cache/images/items/bread.webp?v=1711234567890'
 *
 * Absolute URLs (http(s)://, data:, blob:, nui://) are returned as-is so that
 * user-provided remote assets (e.g. a restaurant logo URL) are not mangled.
 */
export function cacheImg(path: string): string {
  if (!path) return path;
  if (/^(https?:|data:|blob:|nui:)/i.test(path)) {
    return path;
  }
  return `nui://voltre-cache/images/${path}${_version ? `?v=${_version}` : ''}`;
}

/**
 * Same as cacheImg, but points at the downscaled copy voltre-cache writes next
 * to the original (images/thumbs/<path>).
 *
 * Grids show these captures in ~90px tiles while the originals are 1080x1080:
 * the thumbnail is ~14x lighter to read and ~18x cheaper to decode, for an
 * identical result on screen. Callers should fall back to cacheImg() on error,
 * since images voltre-cache could not re-encode have no thumbnail.
 */
export function thumbImg(path: string): string {
  if (!path) return path;
  if (/^(https?:|data:|blob:|nui:)/i.test(path)) return path;
  return cacheImg(`thumbs/${path}`);
}

/**
 * React hook – triggers re-render when cache version changes.
 * Use in components that need live image refresh (e.g. ImageMaker).
 */
export function useCacheVersion(): number {
  return useSyncExternalStore(subscribe, getSnapshot);
}
