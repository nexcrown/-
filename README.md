# NEX CROWN

**YOUR WORLD. YOUR ENTERTAINMENT.**

A mobile-first Next.js + TypeScript foundation for an entertainment and football platform, using the supplied NEX CROWN logo and visual identity. It also includes standalone HTML information pages as requested.

## Requirements
- Node.js 20.9+ (use a current supported LTS release)
- npm

## Start
```bash
npm install
npm run dev
```
Open `http://localhost:3000`.

## Production check
```bash
npm run build
npm start
```

## Project map
- `app/` — Next.js pages, layouts and route handlers
- `components/` — shared UI components
- `public/html/` — standalone HTML pages
- `public/css/`, `public/js/` — static page assets
- `public/logos/` — supplied NEX CROWN logo artwork
- `lib/` — application utilities and Supabase clients
- `supabase/migrations/` — database schema and RLS policies
- `types/` — TypeScript data types
- `docs/` — setup and launch checklist

## Important status
This is a fresh, checked foundation—not a fully launched streaming service. Demo catalogue cards are placeholders. Login, payment, rewarded ads, live sports data, video playback and admin operations require provider setup, backend implementation, rights and end-to-end testing. Access-check intentionally denies premium access until secure entitlements exist.

Read `docs/BUILD_CHECKLIST.md` before launch. Do not commit `.env.local` or any secret keys.
