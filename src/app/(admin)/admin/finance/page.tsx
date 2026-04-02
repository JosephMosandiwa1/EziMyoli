'use client';
import Link from 'next/link';

export default function FinancePage() {
  return (
    <div>
      <div className="mb-8"><h1 className="text-2xl font-bold">Finance</h1><p className="text-sm text-gray-500 mt-1">Quotes, invoices, expenses, payments, and the books</p></div>
      <div className="grid grid-cols-2 lg:grid-cols-3 gap-4">
        {[
          { href: '/admin/finance/quotes', label: 'Quotes', desc: 'Create and send professional quotes from project scope', icon: '📝' },
          { href: '/admin/finance/invoices', label: 'Invoices', desc: 'Generate invoices, track payments, aging alerts', icon: '💰' },
          { href: '/admin/finance/expenses', label: 'Expenses', desc: 'Per-project expenses with receipt uploads', icon: '🧾' },
          { href: '/admin/finance/payments', label: 'Payments', desc: 'Promoter & crew batch payments, EFT export', icon: '💳' },
          { href: '/admin/finance/accounting', label: 'Accounting', desc: 'Chart of accounts, ledger, P&L, trial balance', icon: '📊' },
        ].map(f => (
          <Link key={f.href} href={f.href} className="border border-gray-200 rounded-lg p-6 bg-white hover:border-accent/30 hover:shadow-sm transition-all group">
            <div className="text-2xl mb-3">{f.icon}</div>
            <h3 className="text-sm font-semibold group-hover:text-accent transition-colors">{f.label}</h3>
            <p className="text-xs text-gray-400 mt-1">{f.desc}</p>
          </Link>
        ))}
      </div>
    </div>
  );
}
