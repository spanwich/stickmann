"use client";

import { useCallback, useEffect, useRef, useState } from "react";

/**
 * Wraps the Godot 4 web export as a React client component (Option B).
 *
 * The Godot export lives in /public/game/ (and optionally /public/game-fallback/
 * for browsers without SharedArrayBuffer). Each folder contains:
 *   index.html  (original shell; we read its GODOT_CONFIG constants from it)
 *   index.js    (engine glue; defines global `Engine`)
 *   index.wasm / index.pck
 *
 * Godot 4.7 API surface (verified against the generated shell):
 *   - `Engine.getMissingFeatures({ threads })` -> string[] of missing features
 *   - `new Engine(GODOT_CONFIG)`               -> engine instance
 *   - `engine.startGame({ onProgress })`       -> Promise resolved when running
 * Asset URLs are resolved by the glue relative to the URL that index.js was
 * served from (document.currentScript), so loading it from another route works.
 */

type Phase = "idle" | "loading" | "running" | "error";

declare global {
  interface Window {
    Engine?: any;
  }
}

const GAME_BASE = "/game";
const FALLBACK_BASE = "/game-fallback";

async function fetchText(url: string): Promise<string | null> {
  try {
    const res = await fetch(url);
    return res.ok ? await res.text() : null;
  } catch {
    return null;
  }
}

/** Pull the inline `const GODOT_CONFIG = {...}` / `GODOT_THREADS_ENABLED`
 *  out of the exported html so we boot with exactly the settings the editor
 *  produced (fileSizes, canvasResizePolicy, focusCanvas, ...). */
function parseShellConstants(html: string): { config: any; threads: boolean } | null {
  const cfgMatch = html.match(/const GODOT_CONFIG\s*=\s*(\{.*?\});/s);
  const thrMatch = html.match(/const GODOT_THREADS_ENABLED\s*=\s*(true|false);/);
  if (!cfgMatch) return null;
  try {
    return {
      config: JSON.parse(cfgMatch[1]),
      threads: thrMatch ? thrMatch[1] === "true" : true,
    };
  } catch {
    return null;
  }
}

export default function GodotGame({ className }: { className?: string }) {
  const canvasRef = useRef<HTMLCanvasElement>(null);
  const [phase, setPhase] = useState<Phase>("idle");
  const [bytesWasm, setBytesWasm] = useState(0);
  const [bytesPck, setBytesPck] = useState(0);
  const [useFallback, setUseFallback] = useState(false);

  // --- start requested by the user ----------------------------------------
  const start = useCallback(() => setPhase("loading"), []);

  // --- download accounting (fetch + XHR wrapped while loading) -------------
  useEffect(() => {
    if (phase !== "loading") return;
    const w = window as any;
    const origFetch = w.fetch?.bind(w);
    const OrigXHR = w.XMLHttpRequest;

    const track = (url: string) =>
      url.includes(".wasm") ? "wasm" : url.includes(".pck") || url.includes(".scz") ? "pck" : null;

    if (origFetch) {
      w.fetch = async (input: RequestInfo | URL, init?: RequestInit) => {
        const kind = track(String(typeof input === "string" ? input : (input as any)?.url ?? ""));
        const res = await origFetch(input as any, init);
        if (kind && res.ok) {
          const len = Number(res.headers.get("content-length") || 0);
          if (len) (kind === "wasm" ? setBytesWasm : setBytesPck)((b: number) => b + len);
        }
        return res;
      };
    }

    function PatchedXHR(this: any) {
      const xhr: any = new OrigXHR();
      let kind: string | null = null;
      const origOpen = xhr.open.bind(xhr);
      xhr.open = (m: string, url: string, ...rest: any[]) => {
        kind = track(url || "");
        return origOpen(m, url, ...(rest as [boolean]));
      };
      xhr.addEventListener("load", () => {
        try {
          if (xhr.status === 200 && kind) {
            const size = xhr.getResponseHeader("content-length");
            const len = size ? Number(size) : String(xhr.response ?? "").length;
            if (len) (kind === "wasm" ? setBytesWasm : setBytesPck)((b: number) => b + Math.round(len));
          }
        } catch {
          /* ignore */
        }
      });
      return xhr;
    }
    w.XMLHttpRequest = PatchedXHR;

    return () => {
      if (origFetch) w.fetch = origFetch;
      w.XMLHttpRequest = OrigXHR;
    };
  }, [phase]);

  // --- boot the engine ------------------------------------------------------
  useEffect(() => {
    if (phase !== "loading") return;
    let cancelled = false;

    (async () => {
      // Pick threads vs no-threads build based on cross-origin isolation.
      let base = GAME_BASE;
      let threads = true;
      let shellHtml: string | null = null;

      const isolated = (self as any).crossOriginIsolated === true;
      if (isolated) {
        shellHtml = await fetchText(`${GAME_BASE}/index.html`);
      } else {
        shellHtml = await fetchText(`${FALLBACK_BASE}/index.html`);
        if (shellHtml) {
          base = FALLBACK_BASE;
          threads = false;
          setUseFallback(true);
        } else {
          // No fallback exported, but maybe the browser is fine anyway —
          // getMissingFeatures below makes the final call.
          shellHtml = await fetchText(`${GAME_BASE}/index.html`);
        }
      }
      if (!shellHtml || cancelled) {
        if (!cancelled) setPhase("error");
        return;
      }

      const parsed = parseShellConstants(shellHtml);
      if (!parsed) {
        setPhase("error");
        return;
      }
      threads = parsed.threads;
      // The glue fetches the pack URL relative to the DOCUMENT URL, so make it
      // absolute — this component's page (/play) is not the export folder.
      parsed.config.mainPack = `${base}/index.pck`;

      // Load the engine glue (defines window.Engine for later reloads and the
      // class itself before this point via its own module scope).
      await new Promise<void>((resolve, reject) => {
        if (window.Engine) return resolve();
        const s = document.createElement("script");
        s.src = `${base}/index.js`;
        s.async = false; // keep execution order deterministic
        s.onload = () => resolve();
        s.onerror = () => reject(new Error(`failed to load ${base}/index.js`));
        document.head.appendChild(s);
      });
      if (cancelled) return;

      // Definitive feature check (same one Godot's own shell does).
      const missing: string[] =
        (await window.Engine?.getMissingFeatures?.({ threads })) ?? [];
      if (missing.length !== 0) {
        console.error("[GodotGame] missing features:", missing.join(", "));
        setPhase("error");
        return;
      }
      if (cancelled) return;

      const canvas = canvasRef.current;
      if (!canvas || !window.Engine) {
        setPhase("error");
        return;
      }

      try {
        const engine = new window.Engine(parsed.config);
        // Pre-load the wasm with an ABSOLUTE path so loadPath doesn't resolve
        // against this page's URL (/play). Engine.load is a no-op once a load
        // promise exists, and startGame's init() then reuses our loadPath.
        window.Engine.load(
          `${base}/index`,
          parsed.config.fileSizes?.["index.wasm"] ?? 0,
        );
        const done = engine.startGame({
          onProgress: (current: number, total: number) => {
            // Keep something meaningful even without content-length.
            if (total > 0 && !cancelled) {
              // progress events are authoritative; seed state once
              if (!bytesWasm) setBytesWasm(current);
            }
          },
        });
        Promise.resolve(done).then(
          () => {
            if (!cancelled) setPhase("running");
            requestAnimationFrame(() => canvas.focus());
          },
          (err: unknown) => {
            console.error("[GodotGame] startGame failed", err);
            if (!cancelled) setPhase("error");
          },
        );
      } catch (err) {
        console.error("[GodotGame] boot failed", err);
        if (!cancelled) setPhase("error");
      }
    })().catch((e) => {
      console.error("[GodotGame]", e);
      if (!cancelled) setPhase("error");
    });

    return () => {
      cancelled = true;
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [phase]);

  const kb = (n: number) => `${(n / 1024 / 1024).toFixed(1)} MB`;

  return (
    <div className={className} style={{ position: "relative", width: "100%", height: "100%" }}>
      {/* Canvas is always mounted so the ref is stable across phases */}
      <canvas
        ref={canvasRef}
        id="canvas"
        tabIndex={0}
        style={{
          width: "100%",
          height: "100%",
          display: phase === "running" ? "block" : "none",
          outline: "none",
        }}
      />

      {phase === "idle" && (
        <div className="game-overlay">
          <button className="game-start-btn" onClick={start}>
            ▶ Play
          </button>
          <p className="game-hint">WASD / arrows to move · touch buttons on mobile</p>
        </div>
      )}

      {phase === "loading" && (
        <div className="game-overlay">
          <div className="game-spinner" aria-hidden />
          <p>
            Loading game… engine {kb(bytesWasm)} · data {kb(bytesPck)}
            {useFallback ? " (compat mode)" : ""}
          </p>
        </div>
      )}

      {phase === "error" && (
        <div className="game-overlay">
          <p>
            This browser couldn&apos;t start the game. Try a recent Chrome, Firefox, Edge or
            Safari 15.2+.
          </p>
        </div>
      )}
    </div>
  );
}