import { defineConfig } from 'astro/config';
import sitemap from '@astrojs/sitemap';

export default defineConfig({
  site: 'https://domain-to-verify.invalid', // [TO VERIFY] replace with final domain
  trailingSlash: 'always',
  format: 'directory',
  integrations: [sitemap()],
});
