'use client';
import { useState, useEffect } from 'react';
import { supabase } from '@/lib/supabase/client';

const types = ['All', 'Promoter', 'Ambassador', 'MC', 'Crew', 'Driver', 'Carpenter'];

export default function PeoplePage() {
  const [people, setPeople] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);
  const [filter, setFilter] = useState('All');

  useEffect(() => {
    if (!supabase) { setLoading(false); return; }
    supabase.from('people').select('*').order('name').then(({ data }) => { setPeople(data || []); setLoading(false); });
  }, []);

  return (
    <div>
      <div className="flex items-center justify-between mb-8">
        <div><h1 className="text-2xl font-bold">Team &amp; Crew</h1><p className="text-sm text-gray-500 mt-1">Promoters, crew, drivers, carpenters — your people database</p></div>
        <button className="bg-accent text-white text-[10px] font-medium tracking-wider px-5 py-2.5 uppercase rounded hover:bg-accent-light transition-colors">+ Add Person</button>
      </div>
      <div className="flex gap-1 mb-6 flex-wrap">
        {types.map(t => (
          <button key={t} onClick={() => setFilter(t)} className={`text-[10px] px-3 py-1.5 rounded transition-colors ${filter === t ? 'bg-accent/10 text-accent border border-accent/30' : 'text-gray-400 border border-gray-200'}`}>{t}</button>
        ))}
      </div>
      <div className="border border-gray-200 rounded-lg bg-white">
        {people.length === 0 ? (
          <div className="p-12 text-center text-gray-400 text-sm">{loading ? 'Loading...' : 'No team members yet — add your first promoter or crew member.'}</div>
        ) : (
          <div>
            <div className="grid grid-cols-12 gap-2 px-4 py-3 text-[10px] uppercase tracking-widest text-gray-400 border-b border-gray-200">
              <span className="col-span-3">Name</span><span className="col-span-2">Type</span><span className="col-span-1">Tier</span><span className="col-span-2">Rate</span><span className="col-span-2">Phone</span><span className="col-span-2">Bank</span>
            </div>
            {people.map((p: any) => (
              <div key={p.id} className="grid grid-cols-12 gap-2 px-4 py-3 border-b border-gray-100 text-sm hover:bg-gray-50 transition-colors">
                <span className="col-span-3 font-medium">{p.name}</span>
                <span className="col-span-2 text-gray-500 text-xs capitalize">{p.type}</span>
                <span className="col-span-1 text-accent text-xs">T{p.tier}</span>
                <span className="col-span-2 text-gray-500 text-xs">R{p.rate_default}/{p.rate_basis}</span>
                <span className="col-span-2 text-gray-400 text-xs">{p.phone}</span>
                <span className="col-span-2 text-gray-400 text-xs">{p.bank_name} ...{p.bank_account?.slice(-4)}</span>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
