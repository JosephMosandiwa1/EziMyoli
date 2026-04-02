'use client';
export default function AccountingPage() {
  return (
    <div>
      <div className="mb-8"><h1 className="text-2xl font-bold">Accounting</h1><p className="text-sm text-gray-500 mt-1">The books keep themselves — auto-generated from your operations</p></div>
      <div className="border border-accent/20 bg-accent/5 rounded-lg p-6 mb-6">
        <p className="text-sm text-gray-700"><strong>How it works:</strong> Every invoice, expense, and payment automatically creates proper accounting entries. You don&apos;t need to touch this — but when you&apos;re ready, the full ledger, P&amp;L, and trial balance are here.</p>
      </div>
      <div className="grid grid-cols-2 lg:grid-cols-3 gap-4">
        {['Chart of Accounts', 'General Ledger', 'Profit & Loss', 'Cash Flow', 'Trial Balance', 'VAT Summary'].map(r => (
          <div key={r} className="border border-gray-200 rounded-lg p-5 bg-white">
            <h3 className="text-sm font-semibold">{r}</h3>
            <p className="text-xs text-gray-400 mt-1">Auto-populated from operations</p>
          </div>
        ))}
      </div>
    </div>
  );
}
