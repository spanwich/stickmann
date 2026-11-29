import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "Cozy RPG — Web Prototype",
  description: "A cozy 2D RPG prototype built in Godot, playable in the browser.",
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}