(function(){
var root=document.documentElement;function $(i){return document.getElementById(i)}
var tb=$('themeBtn'),mb=$('menuBtn'),mn=$('menu');
function lbl(){tb.textContent=root.classList.contains('dark')?'Light mode':'Dark mode'}lbl();
tb.addEventListener('click',function(){root.classList.toggle('dark');try{localStorage.theme=root.classList.contains('dark')?'dark':'light'}catch(e){}lbl();if(window.CHARTS)location.reload()});
mb.addEventListener('click',function(){var o=mn.classList.toggle('open');mb.setAttribute('aria-expanded',String(o));mb.textContent=o?'Close':'Menu'});
document.querySelectorAll('.toggle').forEach(function(b){b.addEventListener('click',function(){var h=$(b.dataset.target).classList.toggle('closed');b.textContent=h?'Show output':'Hide output';b.setAttribute('aria-expanded',String(!h))})});
var els=document.querySelectorAll('main h1,main section,main article,main figure');els.forEach(function(e){e.classList.add('reveal')});
if('IntersectionObserver' in window){var io=new IntersectionObserver(function(es){es.forEach(function(x){if(x.isIntersecting){x.target.classList.add('in');io.unobserve(x.target)}})},{threshold:.05});els.forEach(function(e){io.observe(e)})}else{els.forEach(function(e){e.classList.add('in')})}
document.querySelectorAll('[data-count]').forEach(function(e){var n=+e.dataset.count,t0=null;function st(t){if(!t0)t0=t;var p=Math.min((t-t0)/1400,1);e.textContent=Math.round(n*(1-Math.pow(1-p,3))).toLocaleString('en-IN');if(p<1)requestAnimationFrame(st)}requestAnimationFrame(st)});
window.addEventListener('scroll',function(){var h=root.scrollHeight-innerHeight;$('bar').style.width=(h>0?scrollY/h*100:0)+'%'},{passive:true});
var rows=$('rows');
if(rows&&window.DISTRICTS){var q=$('q'),s=$('st'),c=$('cnt');
var states=Array.from(new Set(DISTRICTS.map(function(d){return d[0]}))).sort();states.forEach(function(x){var o=document.createElement('option');o.value=o.textContent=x;s.appendChild(o)});
function f(v){return v===null?'-':v}
function draw(){var t=q.value.trim().toLowerCase(),st=s.value;var r=DISTRICTS.filter(function(d){return(!st||d[0]===st)&&(!t||d[1].toLowerCase().indexOf(t)>-1)});
rows.innerHTML=r.length?r.map(function(d){return '<tr>'+d.map(function(v,i){return '<td class="px-3 py-2 border-t border-slate-200 dark:border-slate-700">'+(i<2?v:f(v))+'</td>'}).join('')+'</tr>'}).join(''):'<tr><td colspan="6" class="px-3 py-4 text-center">No district matches. Check the spelling.</td></tr>';c.textContent='Showing '+r.length+' of '+DISTRICTS.length+' districts'}
q.addEventListener('input',draw);s.addEventListener('change',draw);draw()}
if(window.CHARTS&&window.Chart){var C=CHARTS,dk=root.classList.contains('dark');Chart.defaults.color=dk?'#e2e8f0':'#334155';Chart.defaults.borderColor=dk?'#475569':'#e2e8f0';Chart.defaults.animation={duration:1400,easing:'easeOutQuart'};
new Chart($('c1'),{type:'pie',data:{labels:C.tier.labels,datasets:[{data:C.tier.data,backgroundColor:['#34d399','#38bdf8','#f87171']}]}});
new Chart($('c2'),{type:'bar',data:{labels:C.top.labels,datasets:[{label:'Average cost (Rs)',data:C.top.data,backgroundColor:'#0f766e',borderRadius:4}]},options:{indexAxis:'y',plugins:{legend:{display:false}}}});
new Chart($('c3'),{type:'bar',data:{labels:C.bins.labels,datasets:[{label:'NFHS-4',data:C.bins.n4,backgroundColor:'#94a3b8',borderRadius:4},{label:'NFHS-5',data:C.bins.n5,backgroundColor:'#0f766e',borderRadius:4}]},options:{scales:{x:{title:{display:true,text:'Households with insurance (%)'}},y:{title:{display:true,text:'Districts'}}}}});
new Chart($('c4'),{type:'scatter',data:{datasets:[{label:'District',data:C.sc,backgroundColor:'rgba(15,118,110,.55)'}]},options:{plugins:{legend:{display:false}},scales:{x:{title:{display:true,text:'Insurance coverage (%)'}},y:{title:{display:true,text:'Out-of-pocket cost per delivery (Rs)'}}}}})}
})();
