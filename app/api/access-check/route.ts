import { NextResponse } from 'next/server';
/** Placeholder endpoint intentionally does not grant premium access. Implement with a trusted DB RPC after migrations. */
export async function POST(){return NextResponse.json({error:'Playback authorization is not configured. Apply the Supabase migrations and implement the provider-backed unlock flow before enabling premium playback.'},{status:503});}
