import Link from 'next/link';
export function Section({title,href,children}:{title:string;href?:string;children:React.ReactNode}){return <section className="mt-12"><div className="mb-4 flex items-end justify-between"><h2 className="text-xl font-bold sm:text-2xl">{title}</h2>{href&&<Link href={href} className="text-sm text-crown-300 hover:text-white">View all →</Link>}</div>{children}</section>}
