import { ContentCard } from '@/components/ContentCard';
export function PlaceholderGrid({items,kind,href}:{items:string[];kind:string;href?:string}){return <div className="grid grid-cols-2 gap-3 sm:grid-cols-3 lg:grid-cols-5">{items.map(x=><ContentCard key={x} title={x} kind={kind} href={href} label="Demo item — replace with published catalogue"/>)}</div>}
