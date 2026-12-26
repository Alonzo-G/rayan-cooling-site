import { defineCollection, z } from 'astro:content';

// Content model per dev doc v2.0 §762-780.
// Status state machine: draft → evidence_review → approved → published → retired.
const productEntry = z.object({
    title: z.string(),
    description: z.string(),
    slug: z.enum(['cooling-vests', 'cooling-neck-wraps', 'cooling-seat-cushions', 'pet-cooling', 'cold-chain-packs']),
    status: z.enum(['draft', 'evidence_review', 'approved', 'published', 'retired']),
    cta: z.string(),
    reviewFields: z.array(z.string()),
    audiences: z.array(z.string()),
    faqs: z.array(z.object({ q: z.string(), a: z.string() })),
    evidenceIds: z.array(z.string()).default([]),
    markets: z.array(z.string()).default(['US']),
    lastReviewed: z.string(),
    owner: z.string(),
    draft: z.boolean().default(false),
    // optional page-copy fields used by [slug].astro
    heroSub: z.string().optional(),
    secondaryCta: z.object({ label: z.string(), href: z.string() }).optional(),
    modules: z.array(z.object({ h: z.string(), p: z.string() })).optional(),
  });

// products.json is a map keyed by slug; validate each value with productEntry.
const products = defineCollection({
  type: 'data',
  schema: z.record(z.string(), productEntry),
});

// Legal pages are plain .astro routes with inline draft metadata for now;
// this collection is reserved for future markdown-based legal documents.
const legal = defineCollection({
  type: 'content',
  schema: z.object({
    title: z.string(),
    description: z.string(),
    version: z.string(),
    effectiveAt: z.string(),
    reviewer: z.string(),
    approved: z.boolean().default(false),
    changeSummary: z.string(),
  }),
});

export const collections = { products, legal };
