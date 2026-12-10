# NEX CROWN — platform starter

A mobile-first Next.js + TypeScript foundation for the NEX CROWN drama, movie and football platform. It includes a public-site shell, route placeholders, an admin preview, Supabase client helpers, an initial PostgreSQL schema and security-function examples.

## What is included

- Public routes: `/`, `/dramas`, `/movies`, `/football`, `/scores`, `/fixtures`, `/highlights`, `/search`, `/account`, `/subscription`, `/about`, `/contact`, `/help`, `/privacy`, `/terms`, `/copyright`.
- Admin preview: `/admin` (not production-secured yet).
- API health route: `/api/health`.
- Supabase schema migrations in `supabase/migrations/`.
- Advertising rules reflected in the data model:
  - Premium unlock is a single-view entitlement.
  - Active ad-free membership grants unlimited eligible premium access and removes player banner ads.
  - Silent moving banners are supported for drama, movie and eligible football placements.
- `.env.example` lists integration settings. Never commit `.env.local` or service-role/payment secrets.

## Run locally

1. Install Node.js 20.9+.
2. Extract this folder and open a terminal in it.
3. Run `npm install`.
4. Copy `.env.example` to `.env.local`.
5. Create a Supabase project and set `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_ANON_KEY`.
6. In Supabase SQL Editor, apply migrations in numeric order: `001_initial_schema.sql`, then `002_security_functions.sql`.
7. Run `npm run dev` and open `http://localhost:3000`.

The public preview can be browsed before database credentials are configured. Supabase-dependent features will require credentials.

## Required integrations before launch

| Area | Required work |
|---|---|
| Authentication | Complete sign-up/sign-in, email verification, password reset, MFA for staff, session refresh and account deletion workflows. |
| Database | Review migrations, add public-safe catalogue views/RPCs, complete admin-only RLS policies, test all roles and run security review. |
| Video | Select Mux, Cloudflare Stream or another provider; implement upload, transcoding, webhook verification, signed playback URLs, captions and CDN. |
| Ad unlock | Integrate a rewarded-ad provider with signed server-side completion callbacks. Never trust a browser callback. Complete one-view session, resume, expiry and fraud rules. |
| Ad-free membership | Connect Paystack/Flutterwave (and other supported gateways), verify webhook signatures and transaction status server-side, then synchronise entitlements. |
| Football | Contract a football-data provider; confirm permitted display, caching and redistribution rights. |
| Live football video | Obtain competition/territory/platform rights and connect an authorised broadcast provider. A data API does not grant video rights. |
| Advertising | Integrate an ad server or direct-sales workflow; implement consent, targeting rules, frequency caps, impression verification and reporting. |
| Operations | Configure CDN/WAF, monitoring, error reporting, backups, restore drills, incident response and privacy/legal documents. |

## Important limitations

This is a starter codebase, not a finished commercial streaming service. Sample catalogue cards and empty football states are intentional; no fake live scores, videos, payment confirmations or ad completions are generated. The admin route is a design preview and must be protected before deployment. The access-check API deliberately returns HTTP 503 until trusted playback authorization and provider callbacks are implemented.

The SQL migration is a starting schema and must be reviewed by an experienced Supabase/PostgreSQL engineer. Some tables are intentionally not exposed through client-side RLS. Add explicit policies or server-only access patterns only after threat modelling. A database row alone must never be treated as proof of payment, ad completion or broadcast rights.

## Brand and legal

Brand: **NEX CROWN**. Tagline: **Your World. Your Entertainment.** Trademark, business-name and domain availability have not been verified. Complete legal review for copyright, music, sports broadcast rights, privacy/data protection, tax, consumer terms and advertising before launch.
