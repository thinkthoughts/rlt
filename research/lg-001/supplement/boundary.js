"use strict";
// Independent finite boundary probes, not Lean execution.
const box = k => k.flatMap((n,a) => Array.from({length:n},(_,i)=>[a,a+i]));
const key = x => x.join(",");
const le = (x,y) => x[0]<=y[0] && x[1]<=y[1];
const lt = (x,y) => le(x,y) && key(x)!==key(y);
const partitions = m => {
  const out=[];
  for(let mask=0;mask<2**m;mask++)
    out.push(Array.from({length:m},(_,i)=>m-i).filter((_,i)=>mask&(1<<i)));
  return out;
};
function count(P, lo, hi, parity=false) {
  const f=[];
  function run(i) {
    if(i===P.length) return 1n;
    let total=0n;
    for(let v=lo;v<=hi;v++){
      if(parity && P[i][0]===P[i][1] && v%2) continue;
      if(P.slice(0,i).some((x,t)=>lt(x,P[i]) && f[t]>=v)) continue;
      f[i]=v;
      total+=run(i+1);
    }
    return total;
  }
  return run(0);
}
function verify() {
  const checks={ordinaryThreshold:0,ordinaryMonotonicity:0,emptyOrdinary:0,
    diagonalOrigin:0,diagonalPositive:0,emptySkew:0,separatedRecursion:0};
  function check(name,ok,context) {
    if(!ok) throw Error(name+": "+JSON.stringify(context));
    checks[name]++;
  }
  const ks=partitions(4);
  for(const k of ks) {
    const P=box(k), r=Math.max(0,...P.map(x=>x[0]+x[1]+1));
    let last=0n;
    for(let n=0;n<=r+1;n++){
      const v=count(P,1,n);
      if(P.length) check("ordinaryThreshold",(v>0n)===(n>=r),{k,n});
      else check("emptyOrdinary",v===1n,{n});
      if(n>0) check("ordinaryMonotonicity",v>=last,{k,n});
      last=v;
    }
    for(let mask=0;mask<2**P.length;mask++){
      const T=P.filter((_,i)=>mask&(1<<i)), keys=new Set(T.map(key));
      if(T.some(x=>P.some(y=>le(x,y)&&!keys.has(key(y))))) continue;
      for(const [a,b] of T) if(a===b){
        const lhs=T.some(x=>lt(x,[a,b]));
        const rhs=a>0&&keys.has(key([a-1,a]));
        check(a===0?"diagonalOrigin":"diagonalPositive",lhs===rhs,{k,mask,a});
      }
    }
    const subs=ks.filter(q=>box(q).every(x=>P.some(y=>key(x)===key(y))));
    const N=(q,j)=>count(box(q),1,2*j-1,true);
    const V=T=>count(T,0,1,true);
    check("emptySkew",V(P.filter(x=>!P.some(y=>key(x)===key(y))))===1n,{k});
    for(let j=1;j<=4;j++){
      let rhs=N(k,j);
      for(const q of subs){
        if(JSON.stringify(k)===JSON.stringify(q)) continue;
        const Q=new Set(box(q).map(key));
        rhs+=V(P.filter(x=>!Q.has(key(x))))*N(q,j);
      }
      check("separatedRecursion",N(k,j+1)===rhs,{k,j});
    }
  }
  return {checks,total:Object.values(checks).reduce((a,b)=>a+b,0),status:"PASS"};
}
console.log(JSON.stringify(verify()));
