import type { MediaItem, Match } from "@/types/content";
export const media: MediaItem[] = [
 {id:"midnight-city",title:"Midnight City",kind:"movie",genre:"Thriller",year:"2026",duration:"1h 48m",description:"A gripping original-style catalogue preview about ambition, secrets and a city that never sleeps.",image:"https://images.unsplash.com/photo-1519608487953-e999c86e7455?w=900&q=85",badge:"FEATURED"},
 {id:"the-last-orbit",title:"The Last Orbit",kind:"movie",genre:"Sci-Fi",year:"2025",duration:"2h 04m",description:"A cinematic journey beyond the edge of the known world.",image:"https://images.unsplash.com/photo-1446776811953-b23d57bd21aa?w=900&q=85",badge:"TRENDING"},
 {id:"city-of-dreams",title:"City of Dreams",kind:"series",genre:"Drama",year:"2026",duration:"2 Seasons",description:"A family drama about loyalty, opportunity and the price of success.",image:"https://images.unsplash.com/photo-1511818966892-d7d671e672a2?w=900&q=85"},
 {id:"wild-frontier",title:"Wild Frontier",kind:"series",genre:"Adventure",year:"2025",duration:"8 Episodes",description:"A journey through breathtaking landscapes and difficult choices.",image:"https://images.unsplash.com/photo-1470770841072-f978cf4d019e?w=900&q=85"},
 {id:"golden-hour",title:"Golden Hour",kind:"movie",genre:"Romance",year:"2024",duration:"1h 36m",description:"A heartfelt story of unexpected connection.",image:"https://images.unsplash.com/photo-1470252649378-9c29740c9fa8?w=900&q=85"},
 {id:"deep-blue",title:"Deep Blue",kind:"movie",genre:"Documentary",year:"2025",duration:"1h 21m",description:"Discover the beauty and fragility of our oceans.",image:"https://images.unsplash.com/photo-1518837695005-2083093ee35b?w=900&q=85"}
];
export const matches: Match[] = [
 {id:"match-1",home:"North London",away:"Manchester",competition:"Premier League · Demo fixture",kickoff:"Schedule pending provider connection",status:"UPCOMING"},
 {id:"match-2",home:"Madrid",away:"Catalonia",competition:"Continental Cup · Demo fixture",kickoff:"Schedule pending provider connection",status:"UPCOMING"},
 {id:"match-3",home:"Milan",away:"Turin",competition:"Italian League · Demo fixture",kickoff:"Schedule pending provider connection",status:"UPCOMING"}
];
