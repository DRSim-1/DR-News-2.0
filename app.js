'use strict';
const $=q=>document.querySelector(q), data=window.edicion;
const sections={co:'Colombia',world:'Mundo'};
const fold=t=>t.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g,'');
const publication=i=>'Publicación: '+(i.d?i.d.split('-').reverse().join('/'):'Desconocida');
function add(parent,tag,text,cls){
 const e=document.createElement(tag);
 if(text)e.textContent=text;
 if(cls)e.className=cls;
 parent.append(e);return e;
}
function link(parent,url){
 const a=add(parent,'a');a.href=url;a.target='_blank';a.rel='noopener noreferrer';return a;
}
function panel(title){
 const p=$('#panel');p.replaceChildren();add(p,'h2',title);$('dialog').showModal();return p;
}
function compare(story){
 const p=panel('Comparar cobertura');
 add(p,'p',story.items.length+' medios · El titular de portada aparece primero.');
 for(const i of [story.lead,...story.items.filter(i=>i.u!==story.lead.u)]){
 const a=link(p,i.u);add(a,'small',i.n+' · '+publication(i));add(a,'span',i.t+' ↗');
 }
}
let section='all';
function render(){
 const feed=$('#feed');feed.replaceChildren();
 const query=fold($('input').value.trim());
 document.querySelectorAll('nav button').forEach(b=>b.setAttribute('aria-pressed',b.dataset.s===section));
 for(const [s,name] of Object.entries(sections)){
 if(section!=='all'&&s!==section)continue;
 const stories=data.stories.filter(a=>a.s===s);
 const col=add(feed,'section'),heading=add(col,'h2',name);
 let count=0;
 stories.forEach((a,j)=>{
 if(!a.items.some(i=>fold(i.t+' '+i.n).includes(query)))return;
 count++;
 const box=add(col,'article'),bar=add(box,'div','','line');
 add(bar,'span',String(j+1).padStart(2,'0'),'num');
 add(bar,'button',a.items.length+' medios  +').onclick=()=>compare(a);
 link(add(box,'h3'),a.lead.u).textContent=a.lead.t;
 add(box,'p',a.lead.n+' ↗  ·  '+publication(a.lead));
 });
 add(heading,'span',count+' de '+stories.length);
 if(!count)add(col,'p','No hay coincidencias para esta búsqueda.');
 }
}
$('#time').textContent='Consulta: '+new Date(data.consulta).toLocaleString('es-CO',{dateStyle:'long',timeStyle:'short'})+' · Hora local';
$('input').oninput=render;
document.querySelectorAll('nav button').forEach(b=>b.onclick=()=>{section=b.dataset.s;render()});
$('#sources').onclick=()=>{
 const p=panel('Medios consultados');
 add(p,'p','La cifra indica cuántos titulares se extrajeron. La cobertura se estima por coincidencias de palabras y puede reunir asuntos relacionados.');
 for(const [s,name] of Object.entries(sections)){
 const list=data.media.filter(m=>m.s===s);
 add(p,'h2',name+' · '+list.filter(m=>m.count).length+' de '+list.length);
 for(const m of list)link(p,m.url).textContent=m.n+' ↗ · '+(m.count?m.count+' titulares':'Sin titulares utilizables');
 }
};
$('#refresh').onclick=()=>{
 const p=panel('Actualizar edición');
 add(p,'p','Abre la carpeta de DR News 2.0 y haz doble clic en Actualizar.cmd. Windows consultará los medios y abrirá la nueva portada al terminar.');
 add(p,'p','Se requiere internet. El navegador no puede ejecutar el archivo de Windows directamente. Si ya lo ejecutaste, vuelve a cargar esta pestaña.');
 add(p,'button','Recargar edición guardada').onclick=()=>location.reload();
};
render();
