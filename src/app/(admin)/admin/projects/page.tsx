'use client';
import { useState } from 'react';

const statuses = ['All', 'Lead', 'Quoted', 'Confirmed', 'Production', 'Event Day', 'Wrap-up', 'Invoiced', 'Paid'];

export default function ProjectsPage() {
  const [tab, setTab] = useState('All');
  return (
    <div>
      <div className="flex items-center justify-between mb-8">
        <div><h1 className="text-2xl font-bold">Projects</h1><p className="text-sm text-gray-500 mt-1">Every job from lead to paid</p></div>
        <button className="bg-accent text-white text-[10px] font-medium tracking-wider px-5 py-2.5 uppercase rounded hover:bg-accent-light transition-colors">+ New Project</button>
      </div>
      <div className="flex gap-1 mb-6 flex-wrap">
        {statuses.map(s => (
          <button key={s} onClick={() => setTab(s)} className={`text-[10px] px-3 py-1.5 rounded transition-colors ${tab === s ? 'bg-accent/10 text-accent border border-accent/30' : 'text-gray-400 border border-gray-200'}`}>{s}</button>
        ))}
      </div>
      <div className="border border-gray-200 rounded-lg bg-white p-12 text-center text-gray-400 text-sm">
        No projects yet — create your first project to get started.
      </div>
    </div>
  );
}
