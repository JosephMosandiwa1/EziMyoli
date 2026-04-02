'use client';
import Link from 'next/link';

const kpis = [
  { label: 'Active Projects', value: '0', color: 'text-accent' },
  { label: 'Team Members', value: '0', color: 'text-blue-600' },
  { label: 'Outstanding Invoices', value: 'R0', color: 'text-amber-600' },
  { label: 'Revenue (MTD)', value: 'R0', color: 'text-green-600' },
];

export default function DashboardPage() {
  return (
    <div>
      <div className="mb-8">
        <h1 className="text-2xl font-bold">Dashboard</h1>
        <p className="text-sm text-gray-500 mt-1">EziMyoli Productions — everything at a glance</p>
      </div>
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4 mb-8">
        {kpis.map(k => (
          <div key={k.label} className="border border-gray-200 rounded-lg p-5 bg-white">
            <p className="text-[10px] uppercase tracking-widest text-gray-400">{k.label}</p>
            <p className={`text-2xl font-bold mt-1 ${k.color}`}>{k.value}</p>
          </div>
        ))}
      </div>
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <div className="border border-gray-200 rounded-lg p-6 bg-white">
          <h2 className="text-xs font-semibold uppercase tracking-widest text-gray-400 mb-4">Quick Actions</h2>
          <div className="space-y-2">
            {[
              { label: 'New Project', href: '/admin/projects' },
              { label: 'Add Team Member', href: '/admin/people' },
              { label: 'Create Quote', href: '/admin/finance/quotes' },
              { label: 'Record Expense', href: '/admin/finance/expenses' },
            ].map(a => (
              <Link key={a.label} href={a.href} className="block px-4 py-3 text-sm border border-gray-100 rounded hover:border-accent/30 hover:bg-accent/5 transition-colors">{a.label}</Link>
            ))}
          </div>
        </div>
        <div className="border border-gray-200 rounded-lg p-6 bg-white">
          <h2 className="text-xs font-semibold uppercase tracking-widest text-gray-400 mb-4">Getting Started</h2>
          <div className="space-y-3 text-sm text-gray-600">
            <p>1. Add your promoters and crew to the <Link href="/admin/people" className="text-accent font-medium">People</Link> section</p>
            <p>2. Add your clients to the <Link href="/admin/clients" className="text-accent font-medium">Clients</Link> section</p>
            <p>3. Create your first <Link href="/admin/projects" className="text-accent font-medium">Project</Link></p>
            <p>4. Generate a <Link href="/admin/finance/quotes" className="text-accent font-medium">Quote</Link> and send it</p>
          </div>
        </div>
      </div>
    </div>
  );
}
