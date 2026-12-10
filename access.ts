/** Access policy reference. Actual grants are decided by trusted server/database functions. */
export type VideoAccess = 'free' | 'premium';
export type AccessDecision = { allowed: boolean; reason: 'free' | 'active_ad_free_membership' | 'one_view_unlock_required' | 'not_published' };
/** Never use this client-side helper as an authorization boundary. */
export function describeAccess(isPublished: boolean, access: VideoAccess, hasActiveMembership: boolean): AccessDecision {
  if (!isPublished) return { allowed: false, reason: 'not_published' };
  if (access === 'free') return { allowed: true, reason: 'free' };
  if (hasActiveMembership) return { allowed: true, reason: 'active_ad_free_membership' };
  return { allowed: false, reason: 'one_view_unlock_required' };
}
