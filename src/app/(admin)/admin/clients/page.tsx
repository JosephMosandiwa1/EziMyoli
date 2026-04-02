'use client';
import { useState, useEffect } from 'react';
import { supabase } from '@/lib/supabase/client';

export default function ClientsPage() {
  const [clients, setClients] = useState<any[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    if (!supabase) { setLoading(false); return; }
    supabase.from('clients').select('*').order('name').then(({ data }) => { setClients(data || []); setLoading(false); });
  }, []);

  return (
    <div>
      <div className="flex items-center justify-between mb-8">
        <div><h1 className="text-2xl font-bold">Clients</h1><p className="text-sm text-gray-500 mt-1">Direct clients and agency partners</p></div>
        <button className="bg-accent text-white text-[10px] font-medium tracking-wider px-5 py-2.5 uppercase rounded hover:bg-accent-light transition-colors">+ Add Client</button>
      </div>
      <div className="border border-gray-200 rounded-lg bg-white">
        {clients.length === 0 ? (
          <div className="p-12 text-center text-gray-400 text-sm">{loading ? 'Loading...' : 'No clients yet — add Toyota, Capitec, and your other clients.'}</div>
        ) : clients.map((c: any) => (
          <div key={c.id} className="flex items-center justify-between px-4 py-4 border-b border-gray-100 hover:bg-gray-50 transition-colors">
            <div>
              <p className="text-sm font-medium">{c.name}</p>
              <p className="text-xs text-gray-400">{c.contact_person} &middot; {c.type}</p>
            </div>
            <span className={`text-[10px] uppercase tracking-wider px-2 py-0.5 rounded ${c.type === 'agency' ? 'bg-blue-50 text-blue-600' : 'bg-gray-100 text-gray-500'}`}>{c.type}</span>
          </div>
        ))}
      </div>
    </div>
  );
}
