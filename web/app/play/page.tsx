import GodotGame from "@/components/GodotGame";

// GodotGame is marked "use client" and only touches browser globals inside
// effects/handlers, so the server can safely render its idle state.
export default function PlayPage() {
  return (
    <main className="play-shell">
      <GodotGame className="play-frame" />
    </main>
  );
}