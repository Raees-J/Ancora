import type { Metadata } from 'next'
import './globals.css'

export const metadata: Metadata = {
  title: 'Ancora POS Dashboard',
  description: 'Management dashboard for Ancora POS system',
}

export default function RootLayout({
  children,
}: {
  children: React.ReactNode
}) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  )
}
