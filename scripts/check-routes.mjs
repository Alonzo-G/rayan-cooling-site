#!/usr/bin/env node
// P0 route guard: built output must contain exactly the 17 whitelisted pages.
import { readdirSync, existsSync } from 'node:fs';
import { join } from 'node:path';

const WHITELIST = new Set([
  'index.html',
  '404.html',
  'cooling-vests/index.html',
  'cooling-neck-wraps/index.html',
  'cooling-seat-cushions/index.html',
  'pet-cooling/index.html',
  'cold-chain-packs/index.html',
  'custom-oem/index.html',
  'factory/index.html',
  'compliance/index.html',
  'faq/index.html',
  'insights/index.html',
  'contact/index.html',
  'privacy-policy/index.html',
  'cookie-policy/index.html',
  'terms/index.html',
  'refund-and-sample-policy/index.html',
]);

const dist = 'dist';
if (!existsSync(dist)) {
  console.error('dist/ not found — run `pnpm build` first.');
  process.exit(1);
}

const found = new Set();
const walk = (dir, prefix = '') => {
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    const rel = prefix ? `${prefix}/${entry.name}` : entry.name;
    if (entry.isDirectory()) walk(join(dir, entry.name), rel);
    else if (entry.name.endsWith('.html')) found.add(rel);
  }
};
walk(dist);

const missing = [...WHITELIST].filter((p) => !found.has(p));
const extra = [...found].filter((p) => !WHITELIST.has(p));

if (missing.length) console.error('MISSING pages:\n  ' + missing.join('\n  '));
if (extra.length) console.error('EXTRA pages (not whitelisted):\n  ' + extra.join('\n  '));
if (missing.length || extra.length) process.exit(1);
console.log(`OK: ${found.size} pages, exactly matching the 17-page whitelist.`);
