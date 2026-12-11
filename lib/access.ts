export type AccessDecision={allowed:boolean;reason:"not_configured"|"unauthenticated"|"not_entitled"|"allowed"};
// Fail closed. Implement server-verified user, subscription and content-rights checks before enabling playback.
export async function checkPremiumAccess():Promise<AccessDecision>{return {allowed:false,reason:"not_configured"}}
