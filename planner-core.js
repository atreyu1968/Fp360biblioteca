/* FP360 Biblioteca 0.6.0 — deterministic coverage planner, no network or credentials. */
const FP360Planner=(()=>{
 const key=q=>q.ra+' · '+q.ce;
 const stable=x=>Array.isArray(x)?x.map(stable):x&&typeof x==='object'?Object.fromEntries(Object.keys(x).sort().map(k=>[k,stable(x[k])])):x;
 const signature=q=>JSON.stringify(stable([q.type,String(q.prompt||'').trim().replace(/\s+/g,' '),q.data,q.documents||[]]));
 function plan({moduleCode,criteria,quotas,local=[],community=[],reserved=[],usedForPractice=[],allowCommunityExam=false,reservedSignatures=[],practiceSignatures=[]}){
  const stages=['training','guided','assessment','exam'];
  if(!moduleCode||!Array.isArray(criteria)||!criteria.length||new Set(criteria).size!==criteria.length||criteria.length>80)throw Error('Criterios no válidos.');
  if(stages.some(s=>!Number.isInteger(quotas[s])||quotas[s]<0||quotas[s]>30)||quotas.assessment<1||quotas.exam<1||criteria.length*stages.reduce((n,s)=>n+quotas[s],0)>600)throw Error('Cuotas no válidas (1–30 por CE en evaluación y examen; máximo 600 en total).');
  const blocked=new Set(reserved),practice=new Set(usedForPractice),seenIds=new Set(),seenSigs=new Set(reservedSignatures),practiceSigs=new Set(practiceSignatures),rows=[],all=[...local.map(q=>({q,source:'local'})),...community.map(q=>({q,source:'community'}))];
  const privateFirst=all.filter(x=>x.source==='local'&&!x.q.shared);
  function take(s,k,pool){let picks=[];for(const x of pool){const q=x.q;if(picks.length>=quotas[s])break;if(!q.id||q.moduleCode!==moduleCode||key(q)!==k||q.caseId||q.partial||blocked.has(q.id)||seenIds.has(q.id)||(s==='exam'&&(practice.has(q.id)||(!allowCommunityExam&&(x.source==='community'||q.shared)))))continue;let sig=signature(q);if(seenSigs.has(sig)||(s==='exam'&&practiceSigs.has(sig)))continue;seenIds.add(q.id);seenSigs.add(sig);picks.push(x);}return picks;}
  // Reserve scarce private exercises for the exam; use community only for practice by default.
  for(const s of ['exam','training','guided','assessment'])for(const k of criteria){if(!quotas[s])continue;let pool=s==='exam'&&!allowCommunityExam?privateFirst:all;let picks=take(s,k,pool);rows.push({stage:s,criterion:k,target:quotas[s],picks,missing:quotas[s]-picks.length});}
  rows.sort((a,b)=>stages.indexOf(a.stage)-stages.indexOf(b.stage)||criteria.indexOf(a.criterion)-criteria.indexOf(b.criterion));
  return {rows,complete:rows.every(r=>!r.missing),missing:rows.reduce((n,r)=>n+r.missing,0)};
 }
 return {plan,key,signature,stable};
})();
if(typeof module!=='undefined'&&module.exports)module.exports=FP360Planner;
