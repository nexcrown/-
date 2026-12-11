import type { Metadata } from 'next';
import './globals.css'; import { Header } from '@/components/Header'; import { Footer } from '@/components/Footer';
export const metadata:Metadata={title:'NEX CROWN — Your World. Your Entertainment.',description:'Discover dramas, movies and football in one destination.'};
export default function RootLayout({children}:{children:React.ReactNode}){return <html lang="en"><body><Header/><main className="min-h-[65vh]">{children}</main><Footer/></body></html>}
