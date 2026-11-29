import Link from "next/link";

export default function Home() {
  return (
    <main className="landing">
      <h1>Cozy RPG</h1>
      <p>A tiny house. One character. A community experiment in gamification.</p>
      <Link href="/play" className="cta">
        Play the prototype
      </Link>
      <p className="muted">
        Built with Godot 4 · runs as WebAssembly · best on desktop Chrome/Firefox/Edge or
        Safari 15.2+
      </p>
    </main>
  );
}