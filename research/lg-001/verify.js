// RLT-LG-001: independent finite combinatorial checks. Run: node verify.js
function audit() {
  const assert=(ok,msg)=>{if(!ok)throw Error(msg)};
  const boxes=k=>k.flatMap((n,a)=>Array.from({length:n},(_,i)=>[a,a+i]));
  const le=(x,y)=>x[0]<=y[0]&&x[1]<=y[1];
  const count=(p,lo,hi,strict,diag=true)=>{
    const v=[]; let total=0n;
    function visit(i){
      if(i===p.length){total++;return}
      let min=lo;
      for(let t=0;t<i;t++)if(le(p[t],p[i]))min=Math.max(min,v[t]+Number(strict));
      for(let x=min;x<=hi;x++)if(!diag||p[i][0]!==p[i][1]||x%2===0){v[i]=x;visit(i+1)}
    }
    visit(0);return total
  };
  const partitions=m=>Array.from({length:2**m},(_,mask)=>Array.from({length:m},(_,i)=>m-i).filter((_,i)=>mask&(1<<i)));
  const gcd=(a,b)=>b===0n?(a<0n?-a:a):gcd(b,a%b);
  const rat=(n,d=1n)=>{if(d<0n){n=-n;d=-d}const g=gcd(n,d);return [n/g,d/g]};
  const add=([a,b],[c,d])=>rat(a*d+c*b,b*d);
  const mul=([a,b],[c,d])=>rat(a*c,b*d);
  const fmt=([a,b])=>b===1n?String(a):`${a}/${b}`;
  function interpolate(values,x2){
    let delta=values.slice(), sum=rat(0n), basis=rat(1n);
    for(let i=0;delta.length;i++){
      sum=add(sum,mul(rat(delta[0]),basis));
      basis=mul(basis,rat(BigInt(x2-2*i),BigInt(2*(i+1))));
      delta=delta.slice(1).map((v,j)=>v-delta[j]);
    }
    return sum
  }
  const table=[
    [[1],"0 -1 -2 -3 -4 1/2 -1/2 -3/2 -5/2 -7/2"],
    [[2],"0 1 4 9 16 1/4 1/4 9/4 25/4 49/4"],
    [[3],"0 0 -3 -13 -34 1/8 1/8 -7/8 -55/8 -175/8"],
    [[2,1],"0 0 -1 -5 -14 1/4 0 -1/4 -5/2 -35/4"],
    [[3,1],"0 0 2 15 56 1/8 0 3/8 25/4 245/8"],
    [[3,2],"0 0 -1 -13 -70 1/8 0 -1/8 -17/4 -259/8"],
    [[3,2,1],"0 0 0 1 14 1/8 0 0 1/8 35/8"]
  ];
  let tableChecks=0,reciprocity=0,window=0,recursion=0,coefficients=0;
  for(const [k,expected] of table){
    const p=boxes(k);
    const values=Array.from({length:p.length+1},(_,j)=>count(p,0,2*j,false));
    const actual=[-2,-4,-6,-8,-10,-1,-3,-5,-7,-9].map(x=>fmt(interpolate(values,x))).join(" ");
    assert(actual===expected,`Table 1 ${k}: ${actual}`);
    tableChecks+=10;
    for(let j=1;j<=5;j++){
      assert(fmt(interpolate(values,-2*j))===String((p.length%2?-1n:1n)*count(p,1,2*j-1,true)),`reciprocity ${k} ${j}`);
      reciprocity++;
    }
  }
  const key=x=>x.join(",");
  for(const k of partitions(4)){
    const p=boxes(k),r=Math.max(0,...k.map((n,i)=>n+2*i)),w=Math.ceil(r/2);
    const N=j=>count(p,1,2*j-1,true);
    for(let j=1;j<=5;j++){
      assert((N(j)>0n)===(j>w)&&N(j)<=N(j+1),`window ${k} ${j}`);window++;
    }
    const ideals=partitions(4).map(boxes).filter(q=>q.every(x=>p.some(y=>key(x)===key(y))));
    const terms=ideals.map(q=>{
      const s=new Set(q.map(key)), t=p.filter(x=>!s.has(key(x)));
      const V=count(t,0,1,true);
      const chain3=t.some(x=>t.some(y=>x!==y&&le(x,y)&&t.some(z=>z!==y&&le(y,z))));
      const diagBad=t.some(d=>d[0]===d[1]&&t.some(x=>x!==d&&le(x,d)));
      const isolated=t.filter(x=>x[0]!==x[1]&&!t.some(y=>x!==y&&(le(x,y)||le(y,x)))).length;
      assert(V===(chain3||diagBad?0n:2n**BigInt(isolated)),`coefficient ${k}`);coefficients++;
      return [q,V]
    });
    for(let j=1;j<=4;j++){
      const rhs=terms.reduce((acc,[q,V])=>acc+V*count(q,1,2*j-1,true),0n);
      assert(N(j+1)===rhs,`recursion ${k} ${j}`);recursion++;
    }
  }
  return {tableChecks,reciprocity,window,coefficients,recursion,status:"PASS"};
}
console.log(JSON.stringify(audit(),null,2));
