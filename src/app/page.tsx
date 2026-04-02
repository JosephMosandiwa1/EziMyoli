import Link from 'next/link';
export default function Home() {
  return (
    <div style={{ minHeight: '100vh', display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', textAlign: 'center', padding: 24 }}>
      <h1 style={{ fontSize: 36, fontWeight: 700, letterSpacing: -0.5 }}>EziMyoli Productions</h1>
      <p style={{ fontSize: 14, color: '#777', marginTop: 8 }}>Curated Event Experiences &bull; Promoter Staffing &bull; Creative Production</p>
      <Link href="/admin" style={{ marginTop: 24, background: '#8B5CF6', color: '#fff', padding: '12px 32px', fontSize: 12, letterSpacing: 1, textTransform: 'uppercase', textDecoration: 'none' }}>Enter Dashboard</Link>
    </div>
  );
}
