import type { Metadata } from "next";
import "./globals.css";
export const metadata: Metadata = { title: "مداد | علمٌ يُبنى ومستقبلٌ يُصنع", description: "منصة مداد التعليمية" };
export default function RootLayout({children}:{children:React.ReactNode}) { return <html lang="ar" dir="rtl"><body>{children}</body></html>; }
