export type MediaKind = "movie" | "series" | "episode" | "highlight";
export type MediaItem = { id:string; title:string; kind:MediaKind; genre:string; year:string; duration?:string; description:string; image:string; badge?:string; };
export type Match = { id:string; home:string; away:string; competition:string; kickoff:string; status:"LIVE"|"UPCOMING"|"FT"; score?:string; };
