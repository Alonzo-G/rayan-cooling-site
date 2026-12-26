import { defineConfig } from 'astro/config';
import sitemap from '@astrojs/sitemap';

export default defineConfig({
  site: 'https://www.rayanglb.com',
  trailingSlash: 'always',
  format: 'directory',
  integrations: [
    sitemap({
      lastmod: new Date(),
    }),
  ],
});
