# NEX CROWN implementation and acceptance checklist

## Foundation
- [ ] Node.js 20.9+ installed; `npm install` completes.
- [ ] `npm run typecheck` and `npm run build` pass in the target deployment environment.
- [ ] Supabase project URL and public key configured; no secret key exposed in browser bundle.
- [ ] Both SQL migrations applied to a staging project and reviewed.
- [ ] Automated backup and restore test completed.

## Public pages
- [ ] Homepage, dramas, movies, football, scores, fixtures, highlights, search, account, subscription and legal pages reviewed on mobile/tablet/desktop.
- [ ] Catalogue pages read only published records from safe database views.
- [ ] Search covers content, people, teams, players and matches.
- [ ] Watchlist and watch history are private to each account.
- [ ] Accessibility: keyboard navigation, focus states, contrast, captions and screen-reader labels.

## Playback and ads
- [ ] Video assets are transcoded and delivered by a video CDN.
- [ ] Playback uses signed, expiring provider tokens.
- [ ] Free/premium entitlement is checked server-side on every playback session.
- [ ] A verified completed rewarded ad creates exactly one pending one-view grant.
- [ ] Unlock claim is atomic; duplicate claims and replay attempts fail.
- [ ] Interrupted viewing has a defined, tested resume policy.
- [ ] Active membership provides unlimited eligible premium access.
- [ ] Active membership suppresses all applicable unlock ads and silent banners.
- [ ] Non-members see silent, muted banner placements above all eligible drama/movie/football players.
- [ ] Banner does not obscure video, controls, captions or accessibility features.
- [ ] Ad frequency caps, consent, country rules and invalid-traffic controls tested.

## Football and rights
- [ ] Data provider contract and permitted uses confirmed.
- [ ] Fixture, score, event and standings sync jobs monitored.
- [ ] Rights records checked by country, competition, platform and time before showing a live stream.
- [ ] Live video only comes from an authorised provider with valid rights.
- [ ] Highlights/replays have documented distribution permission.

## Payments and administration
- [ ] Payment webhooks signature-verified and idempotent.
- [ ] Client-side success redirects never activate membership by themselves.
- [ ] Refund, cancellation, failed-renewal and chargeback paths tested.
- [ ] Admin login protected by MFA and server-side role checks.
- [ ] Role/permission matrix tested; content staff cannot access finance by default.
- [ ] Every sensitive admin action is audit logged.
- [ ] Upload validation, malware scanning and content moderation implemented.

## Production readiness
- [ ] Privacy, terms, copyright/takedown, cookies and support policies reviewed by counsel.
- [ ] Load, security, penetration and payment failure testing completed.
- [ ] Error monitoring, uptime alerts, support workflow and incident response ready.
- [ ] Disaster recovery and data export tested.
