// Configuración para tu servidor
const API_BASE = 'http://10.2.17.205:8000/api';
const WS_HOST = '10.2.17.205';
const WS_PORT = 8080;

// Utilidades comunes
function token(){ return localStorage.getItem('token') || ''; }
async function api(endpoint, method='GET', body=null, auth=false){
  const headers = {'Content-Type':'application/json'};
  if(auth && token()) headers['Authorization'] = 'Bearer ' + token();
  const res = await fetch(API_BASE + endpoint, { method, headers, body: body?JSON.stringify(body):undefined });
  const txt = await res.text();
  let data = null;
  try{ data = txt? JSON.parse(txt): null; }catch(_){ data = {raw:txt} }
  if(!res.ok){ throw {status:res.status, data}; }
  return data;
}
function $(q){ return document.querySelector(q); }
function h(el, html){ el.innerHTML = html; }
function row(...tds){ return '<tr>' + tds.map(td=>`<td>${td}</td>`).join('') + '</tr>'; }
function fmtDT(s){ return s?.replace('T',' ')?.slice(0,16) || ''; }
