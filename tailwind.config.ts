import type { Config } from 'tailwindcss';
export default { content: ['./app/**/*.{ts,tsx}', './components/**/*.{ts,tsx}'], theme: { extend: { colors: { crown: { 950:'#08050f', 900:'#10091d', 800:'#1b1030', 600:'#7028d9', 500:'#8b3dff', 300:'#c7a4ff' } }, boxShadow: { glow:'0 0 35px rgba(139,61,255,.22)' } } }, plugins: [] } satisfies Config;
