// what each compiler level of V8 costs on the same work
const fs=require('fs'),vm=require('vm');let s=fs.readFileSync(__dirname+'/../../scratch/probes/draw_probe.js','utf8');s=s.slice(0,s.indexOf('// ---- Max side'));
const c={};vm.createContext(c);vm.runInContext(s+`
this.go=(now)=>{const rnd=randomizer(3),glass=new Float64Array(5184),out={};
 for(const T of [1000,1900]){const R=makeRain(6000,glass,96,54),land=new Float64Array(240);let m=0,t=0;for(let f=0;f<700;f++){const n=Math.max(0,Math.min(60,T-m));for(let k=0;k<n;k++)land.set([rnd()*16/9,rnd(),.004*(1+2.2*rnd()**5),rnd()],k*4);const a=now();m=R.step(m,land,n,.003,1.2e-6,0,1);if(f>=300)t+=now()-a}out['rain '+T]=(t/400).toFixed(2)}
 const g=make({R:30,L:10,stiff:.5,push:.25,full:4,rate:.05,shrink:.02,map:()=>1,cap:1300,seed:5});for(let i=0;i<500;i++)step(g);let t=0;for(let i=0;i<300;i++){const a=now();step(g);t+=now()-a}out['line '+g.n]=(t/300).toFixed(2);return JSON.stringify(out)}`,c);
console.log(process.execArgv.join(' ')||'normal',c.go(()=>performance.now()));
