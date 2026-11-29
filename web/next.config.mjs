/** @type {import('next').NextConfig} */

// Godot's web build needs a cross-origin-isolated document (SharedArrayBuffer).
// COOP/COEP are scoped to the game asset paths ONLY, so the rest of the site
// can embed third-party content without CORP requirements.
// These headers apply to `next dev` / `next start`; Vercel reads vercel.json
// for production — keep both in sync.
const ISOLATION_HEADERS = [
  { key: "Cross-Origin-Opener-Policy", value: "same-origin" },
  { key: "Cross-Origin-Embedder-Policy", value: "require-corp" },
];

const nextConfig = {
  reactStrictMode: true,
  // The exported engine glue is a plain script; never let anything optimize it.
  images: { unoptimized: true },
  async headers() {
    return [
      {
        // Everything under the game folders (html shell, js, wasm, pck)
        source: "/game/:path*",
        headers: ISOLATION_HEADERS,
      },
      {
        source: "/game-fallback/:path*",
        headers: ISOLATION_HEADERS,
      },
      {
        // The page route hosting the component must be isolated too,
        // or crossOriginIsolated will be false in the document context.
        source: "/play",
        headers: ISOLATION_HEADERS,
      },
    ];
  },
};

export default nextConfig;