'use client';
export default function SuppliersPage() {
  return (
    <div>
      <div className="flex items-center justify-between mb-8">
        <div><h1 className="text-2xl font-bold">Suppliers</h1><p className="text-sm text-gray-500 mt-1">Sound, lighting, staging, deco — who supplies what</p></div>
        <button className="bg-accent text-white text-[10px] font-medium tracking-wider px-5 py-2.5 uppercase rounded hover:bg-accent-light transition-colors">+ Add Supplier</button>
      </div>
      <div className="border border-gray-200 rounded-lg bg-white p-12 text-center text-gray-400 text-sm">No suppliers yet.</div>
    </div>
  );
}
