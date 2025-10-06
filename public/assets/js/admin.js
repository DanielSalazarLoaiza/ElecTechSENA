// Este archivo gestiona únicamente las operaciones de administración una vez autenticado.
// No maneja autenticación; el login se realiza en login.js. Si no hay token, el HTML redirige.

// Variable global para el filtro

// Carga inicial al abrir la página: trae datos y llena selectores
document.addEventListener('DOMContentLoaded', async () => {
  try {
    await loadAll();
    await populateSelects();
    await setupGlobalEventFilter();
    setupSectionToggles(); // Inicializar los controles de visibilidad de secciones
    
    // Conectar automáticamente resultados en vivo al primer evento
    const sel = document.getElementById('r_event');
    if(sel && sel.options.length > 0){
      connectWS(+sel.value);
    }
    // Reconectar resultados cuando cambie el selector
    sel?.addEventListener('change', () => {
      connectWS(+sel.value);
    });
  } catch (e) {
    if (e?.status === 401) {
      localStorage.removeItem('token');
      location.href = 'login.html';
    } else {
      console.error(e);
    }
  }
});

// Rellena los combos para eventos en candidatos, resultados y votantes
async function populateSelects() {
  try {
    const events = await api('/events');
    const candSelect   = document.getElementById('cand_event');
    const resultsSelect= document.getElementById('r_event');
    const voterSelect  = document.getElementById('v_event');
    const opts = events.map(ev => `<option value="${ev.id}">${ev.nombre}</option>`).join('');
    if(candSelect)   candSelect.innerHTML    = opts;
    if(resultsSelect)resultsSelect.innerHTML = opts;
    if(voterSelect)  voterSelect.innerHTML   = '<option value="">(sin asignar)</option>' + opts;
  } catch (e) {
    console.error(e);
  }
}

async function loadAll(){
  await loadEvents();
  await loadCandidates();
  await loadVoters();
  await loadSites();
}

async function loadEvents(){
  try{
    const data = await api('/events');
    const rows = ['<tr><th>ID</th><th>Nombre</th><th>Inicio</th><th>Fin</th><th>Estado</th><th>Acciones</th></tr>']
      .concat(data.map(ev => {
        // Solo manejar dos estados: activo y cerrado
        const isActive = ev.estado === 'activo';
        const isClosed = ev.estado === 'cerrado';
        
        // Si está en borrador, lo tratamos como inactivo (cerrado)
        const currentState = isActive ? 'activo' : 'cerrado';
        const displayState = isActive ? 'activo' : 'cerrado';
        
        return row(ev.id, ev.nombre, ev.fecha_inicio, ev.fecha_fin, 
          `<span class="status-badge status-${displayState}">${displayState}</span>`,
          `<div class="event-controls">
             <button class="btn" onclick="editEvent(${ev.id})">Editar</button>
             <div class="event-switch-container">
               <div class="switch-states">
                 <span class="state-label ${!isActive ? 'active' : ''}">Cerrado</span>
                 <span class="state-label ${isActive ? 'active' : ''}">Activo</span>
               </div>
               <div class="dual-switch" data-event-id="${ev.id}" data-current-state="${currentState}">
                 <div class="switch-track">
                   <div class="switch-thumb ${isActive ? 'right' : 'left'}" onclick="toggleEventState(${ev.id}, '${currentState}')"></div>
                 </div>
               </div>
             </div>
             <button class="btn danger" onclick="delEvent(${ev.id})">Eliminar</button>
           </div>`
        );
      }));
    h(document.getElementById('ev_table'), rows.join(''));
    // Actualiza los combos de eventos en candidatos y resultados
    await populateSelects();
  }catch(e){ console.error(e); }
}
document.getElementById('ev_create').addEventListener('click', async()=>{
  try{
    const body={ nombre:document.getElementById('ev_nombre').value,
      fecha_inicio: fmtDT(document.getElementById('ev_inicio').value)+':00',
      fecha_fin: fmtDT(document.getElementById('ev_fin').value)+':00',
      estado: document.getElementById('ev_estado').value };
    await api('/events','POST', body, true);
    await loadEvents();
  }catch(e){ alert(JSON.stringify(e.data)); }
});
// Nueva función para alternar entre activo y cerrado
async function toggleEventState(id, currentState) {
  try {
    // Alternar entre activo y cerrado
    const newState = currentState === 'activo' ? 'cerrado' : 'activo';
    
    await api('/events/'+id,'PUT',{estado: newState}, true);
    await loadEvents();
    
    const stateMessages = {
      'activo': 'Evento activado correctamente',
      'cerrado': 'Evento cerrado correctamente'
    };
    
    toast(stateMessages[newState] || 'Estado actualizado', 'success');
    
  } catch(e) { 
    toast('Error al cambiar el estado del evento', 'error');
    console.error(e);
  }
}
async function delEvent(id){
  if(!confirm('Eliminar evento?')) return;
  try{ await api('/events/'+id,'DELETE',null,true); await loadEvents(); }catch(e){ alert(JSON.stringify(e.data)); }
}

// Candidates
async function loadCandidates(){
  try{
    const data = await api('/candidates');
    // Obtener lista de eventos para mapear IDs a nombres
    const events = await api('/events');
    const eventMap = {};
    events.forEach(ev => { eventMap[ev.id] = ev.nombre; });
    
    const rows = ['<tr><th>ID</th><th>Evento</th><th>Nombre</th><th>Foto</th><th></th></tr>']
      .concat(data.map(c => row(c.id, eventMap[c.event_id] || `ID ${c.event_id}`, c.nombre, c.foto_url || '—',
        `<button class="btn" onclick="editCandidate(${c.id})">Editar</button> <button class="btn danger" onclick="delCandidate(${c.id})">Eliminar</button>`)));
    h(document.getElementById('cand_table'), rows.join(''));
  }catch(e){ console.error(e); }
}
document.getElementById('cand_create').addEventListener('click', async()=>{
  try{
    const body={ event_id: +document.getElementById('cand_event').value,
                 nombre: document.getElementById('cand_nombre').value,
                 foto_url: document.getElementById('cand_foto').value || null };
    await api('/candidates','POST', body, true);
    await loadCandidates();
  }catch(e){ alert(JSON.stringify(e.data)); }
});
async function delCandidate(id){
  if(!confirm('Eliminar candidato?')) return;
  try{ await api('/candidates/'+id,'DELETE',null,true); await loadCandidates(); }catch(e){ alert(JSON.stringify(e.data)); }
}

// Voters
async function loadVoters(){
  try{
    const data = await api('/voters');
    // Obtener lista de eventos para mapear IDs a nombres
    const events = await api('/events');
    const map = {};
    events.forEach(ev => { map[ev.id] = ev.nombre; });
    const header = '<tr><th>ID</th><th>Doc</th><th>Nombre</th><th>Eventos</th><th>Activo</th><th>Creado</th><th></th></tr>';
    const rows = data.map(v => {
      // Convertir cadena de IDs de eventos a nombres
      let evNames = '—';
      if(v.events){
        const ids = v.events.split(',').filter(x => x);
        const names = ids.map(id => map[id] || 'ID ' + id);
        evNames = names.join(', ');
      }
      return row(v.id, v.document_number, v.nombre, evNames, v.activo? 'Sí':'No', v.created_at || '—',
        `<button class="btn" onclick="editVoter(${v.id})">Editar</button> <button class="btn danger" onclick="delVoter(${v.id})">Eliminar</button>`);
    });
    h(document.getElementById('v_table'), [header].concat(rows).join(''));
  }catch(e){ console.error(e); }
}
document.getElementById('v_create').addEventListener('click', async()=>{
  try{
    const body={
      document_number: document.getElementById('v_doc').value,
      nombre: document.getElementById('v_nombre').value,
      event_id: document.getElementById('v_event').value ? +document.getElementById('v_event').value : 0,
      activo: +document.getElementById('v_activo').value
    };
    await api('/voters','POST', body, true);
    // Limpia campos
    document.getElementById('v_doc').value = '';
    document.getElementById('v_nombre').value = '';
    document.getElementById('v_event').value = '';
    document.getElementById('v_activo').value = '1';
    await loadVoters();
  }catch(e){ alert(JSON.stringify(e.data)); }
});
async function delVoter(id){
  if(!confirm('Eliminar votante?')) return;
  try{ await api('/voters/'+id,'DELETE',null,true); await loadVoters(); }catch(e){ alert(JSON.stringify(e.data)); }
}

// Sites
async function loadSites(){
  try{
    const data = await api('/sites');
    const rows = ['<tr><th>ID</th><th>Nombre</th><th>Ubicación</th><th></th></tr>']
      .concat(data.map(s => row(s.id, s.nombre, s.ubicacion,
        `<button class="btn" onclick="editSite(${s.id})">Editar</button> <button class="btn danger" onclick="delSite(${s.id})">Eliminar</button>`)));
    h(document.getElementById('s_table'), rows.join(''));
    // No necesitamos actualizar el selector de sitios porque ya no existe
  }catch(e){ console.error(e); }
}
document.getElementById('s_create').addEventListener('click', async()=>{
  try{
    await api('/sites','POST', {nombre:document.getElementById('s_nombre').value, ubicacion:document.getElementById('s_ubic').value}, true);
    await loadSites();
  }catch(e){ alert(JSON.stringify(e.data)); }
});
async function delSite(id){
  if(!confirm('Eliminar sitio?')) return;
  try{ await api('/sites/'+id,'DELETE',null,true); await loadSites(); }catch(e){ alert(JSON.stringify(e.data)); }
}

// Live Results
let wsAdmin;
function connectWS(eventId){
  const bars = document.getElementById('bars');
  if(!bars) return;
  
  // Cerrar conexión previa si existe
  if(wsAdmin && wsAdmin.readyState === WebSocket.OPEN){
    wsAdmin.close();
  }
  
  // Cargar totales iniciales
  api('/results/' + eventId).then(data => {
    renderAdminTotals(data);
  }).catch(() => {});
  
  // Usar la IP del servidor dinámicamente
  const wsHost = window.location.hostname;
  const wsUrl = `ws://${wsHost}:8080/?event_id=${eventId}`;
  console.log('🔌 Admin WebSocket conectando a:', wsUrl);
  
  wsAdmin = new WebSocket(wsUrl);
  
  wsAdmin.onopen = function(event) {
    console.log('✅ Admin WebSocket conectado para evento:', eventId);
    toast('Conexión en tiempo real establecida');
  };
  
  wsAdmin.onmessage = async (ev) => {
    console.log('📨 Admin mensaje WebSocket:', ev.data);
    try {
      const data = await api('/results/' + eventId);
      renderAdminTotals(data);
      console.log('🔄 Admin resultados actualizados');
    } catch (error) {
      console.error('❌ Error al actualizar admin:', error);
    }
  };
  
  wsAdmin.onerror = function(error) {
    console.error('❌ Admin WebSocket error:', error);
    toast('Error en conexión en tiempo real');
  };
  
  wsAdmin.onclose = function(event) {
    console.log('🔌 Admin WebSocket cerrado:', event.code, event.reason);
    if (event.code !== 1000 && event.code !== 1001) {
      toast('Conexión perdida, reintentando...');
      setTimeout(() => connectWS(eventId), 3000);
    }
  };
}

function renderAdminTotals(data){
  const bars = document.getElementById('bars');
  // Calcular el total de votos para porcentajes y asegurar al menos 1
  let totalVotes = 0;
  data.totals.forEach(t => { totalVotes += +t.votes; });
  if(totalVotes === 0) totalVotes = 1;
  bars.innerHTML = data.candidates.map(c => {
    const total = data.totals.find(t => +t.candidate_id === +c.id);
    const votes = total ? +total.votes : 0;
    const pct = Math.round((votes * 100) / totalVotes);
    return `<div class="bar"><div class="fill" style="width:${pct}%">${votes} (${pct}%)</div><div class="label">${c.nombre}</div></div>`;
  }).join('');
}

// Editing functions for CRUD
async function editEvent(id){
  try{
    const ev = await api('/events/' + id);
    const inicioVal = ev.fecha_inicio ? ev.fecha_inicio.replace(' ','T') : '';
    const finVal    = ev.fecha_fin ? ev.fecha_fin.replace(' ','T') : '';
    openModal({
      title:'Editar evento',
      fields:[
        {name:'nombre', label:'Nombre', type:'text', value: ev.nombre || ''},
        {name:'fecha_inicio', label:'Fecha inicio', type:'datetime-local', value: inicioVal},
        {name:'fecha_fin', label:'Fecha fin', type:'datetime-local', value: finVal}
      ],
      onSubmit: async(values) => {
        const fi = values.fecha_inicio ? values.fecha_inicio.replace('T',' ') + ':00' : null;
        const ff = values.fecha_fin ? values.fecha_fin.replace('T',' ') + ':00' : null;
        await api('/events/' + id, 'PUT', { nombre: values.nombre, fecha_inicio: fi, fecha_fin: ff }, true);
        closeModal();
        toast('Evento actualizado');
        await loadEvents();
      }
    });
  }catch(e){ toast(e.data?.error || 'Error al editar evento'); }
}

async function editCandidate(id){
  try{
    // Obtener candidato y lista de eventos
    const [cand, events] = await Promise.all([
      (async() => { 
        const list = await api('/candidates'); 
        return list.find(c => +c.id === id); 
      })(),
      api('/events')
    ]);
    if(!cand) return;
    
    const opts = events.map(ev => ({ value: ev.id, label: ev.nombre }));
    openModal({
      title:'Editar candidato',
      fields:[
        {name:'nombre', label:'Nombre', type:'text', value: cand.nombre || ''},
        {name:'foto_url', label:'Foto URL', type:'text', value: cand.foto_url || ''},
        {name:'event_id', label:'Evento', type:'select', value: cand.event_id, options: opts}
      ],
      onSubmit: async(values) => {
        await api('/candidates/' + id, 'PUT', { 
          nombre: values.nombre, 
          foto_url: values.foto_url || null, 
          event_id: +values.event_id 
        }, true);
        closeModal();
        toast('Candidato actualizado');
        await loadCandidates();
      }
    });
  }catch(e){ toast(e.data?.error || 'Error al editar candidato'); }
}

async function editVoter(id){
  try{
    // Obtener votante específico y eventos disponibles
    const [voterList, events] = await Promise.all([api('/voters'), api('/events')]);
    const voter = voterList.find(v => +v.id === id);
    if(!voter) return;
    
    let firstEv = 0;
    if(voter.events){
      const ids = voter.events.split(',').filter(x=>x);
      if(ids.length > 0) firstEv = parseInt(ids[0]);
    }
    
    const opts = [{ value:'', label:'(sin asignar)' }].concat(
      events.map(ev => ({ value: ev.id, label: ev.nombre }))
    );
    
    openModal({
      title:'Editar votante',
      fields:[
        {name:'document_number', label:'Documento', type:'text', value: voter.document_number || ''},
        {name:'nombre', label:'Nombre', type:'text', value: voter.nombre || ''},
        {name:'activo', label:'Activo', type:'checkbox', value: !!voter.activo},
        {name:'event_id', label:'Evento', type:'select', value: firstEv, options: opts}
      ],
      onSubmit: async(values) => {
        await api('/voters/' + id, 'PUT', { 
          document_number: values.document_number, 
          nombre: values.nombre, 
          activo: values.activo ? 1 : 0, 
          event_id: values.event_id ? +values.event_id : 0 
        }, true);
        closeModal();
        toast('Votante actualizado');
        await loadVoters();
      }
    });
  }catch(e){ toast(e.data?.error || 'Error al editar votante'); }
}

async function editSite(id){
  try{
    const siteList = await api('/sites');
    const site = siteList.find(s => +s.id === id);
    if(!site) return;
    
    openModal({
      title:'Editar sitio',
      fields:[
        {name:'nombre', label:'Nombre', type:'text', value: site.nombre || ''},
        {name:'ubicacion', label:'Ubicación', type:'text', value: site.ubicacion || ''}
      ],
      onSubmit: async(values) => {
        await api('/sites/' + id, 'PUT', { 
          nombre: values.nombre, 
          ubicacion: values.ubicacion 
        }, true);
        closeModal();
        toast('Sitio actualizado');
        await loadSites();
      }
    });
  }catch(e){ toast(e.data?.error || 'Error al editar sitio'); }
}

// ==================== SISTEMA DE MODALES ====================

function openModal(config){
  const overlay = document.getElementById('modalContainer');
  const titleEl = document.getElementById('modalTitle');
  const bodyEl = document.getElementById('modalBody');
  const saveBtn = document.getElementById('modalSave');
  const cancelBtn = document.getElementById('modalCancel');
  
  if (!overlay || !titleEl || !bodyEl || !saveBtn || !cancelBtn) {
    console.error('Modal elements not found');
    return;
  }
  
  titleEl.textContent = config.title || '';
  
  // Construir el cuerpo del formulario
  bodyEl.innerHTML = (config.fields || []).map(f => {
    if(f.type === 'select'){
      const opts = (f.options || []).map(o => 
        `<option value="${o.value}" ${String(o.value)===String(f.value)?'selected':''}>${o.label}</option>`
      ).join('');
      return `<div><label>${f.label}</label><select name="${f.name}" class="input">${opts}</select></div>`;
    } else if(f.type === 'checkbox'){
      return `<div style="display:flex;align-items:center;gap:8px">
        <input name="${f.name}" type="checkbox" ${f.value?'checked':''}> 
        <label>${f.label}</label>
      </div>`;
    } else {
      return `<div><label>${f.label}</label><input name="${f.name}" class="input" type="${f.type}" value="${f.value || ''}"></div>`;
    }
  }).join('');
  
  // Mostrar modal
  overlay.style.display = 'flex';
  
  // Limpiar oyentes anteriores
  saveBtn.onclick = null;
  cancelBtn.onclick = null;
  overlay.onclick = null;
  
  // Cerrar modal al hacer clic fuera
  overlay.onclick = (e) => {
    if (e.target === overlay) {
      closeModal();
    }
  };
  
  cancelBtn.onclick = () => {
    closeModal();
  };
  
  saveBtn.onclick = async () => {
    const inputs = overlay.querySelectorAll('[name]');
    const values = {};
    inputs.forEach(el => {
      if(el.type === 'checkbox'){
        values[el.name] = el.checked ? 1 : 0;
      } else {
        values[el.name] = el.value;
      }
    });
    try{
      await config.onSubmit(values);
      closeModal();
    }catch(err){
      toast(err?.data?.error || 'Error al guardar');
    }
  };
  
  // Enfocar el primer input
  setTimeout(() => {
    const firstInput = bodyEl.querySelector('input, select, textarea');
    if (firstInput) {
      firstInput.focus();
    }
  }, 100);
}

function closeModal(){
  const overlay = document.getElementById('modalContainer');
  if (overlay) {
    overlay.style.display = 'none';
  }
}

function toast(message, type = 'info') {
  // Crear elemento toast si no existe
  let toastContainer = document.getElementById('toast-container');
  if (!toastContainer) {
    toastContainer = document.createElement('div');
    toastContainer.id = 'toast-container';
    toastContainer.style.cssText = `
      position: fixed;
      top: 20px;
      right: 20px;
      z-index: 10000;
      display: flex;
      flex-direction: column;
      gap: 10px;
      pointer-events: none;
    `;
    document.body.appendChild(toastContainer);
  }
  
  // Colores según el tipo
  const colors = {
    info: { bg: 'var(--bg-secondary)', border: 'var(--stroke)', icon: 'ℹ️' },
    success: { bg: 'rgba(34, 197, 94, 0.1)', border: 'var(--success)', icon: '✅' },
    warning: { bg: 'rgba(245, 158, 11, 0.1)', border: '#f59e0b', icon: '⚠️' },
    error: { bg: 'rgba(239, 68, 68, 0.1)', border: 'var(--danger)', icon: '❌' }
  };
  
  const color = colors[type] || colors.info;
  
  // Crear toast
  const toast = document.createElement('div');
  toast.style.cssText = `
    background: ${color.bg};
    color: var(--text);
    padding: 12px 16px;
    border-radius: 8px;
    border: 1px solid ${color.border};
    box-shadow: 0 4px 12px rgba(0,0,0,0.15);
    max-width: 300px;
    animation: slideIn 0.3s ease;
    pointer-events: auto;
    display: flex;
    align-items: center;
    gap: 8px;
    font-size: 14px;
  `;
  
  // Agregar estilos de animación si no existen
  if (!document.getElementById('toast-styles')) {
    const style = document.createElement('style');
    style.id = 'toast-styles';
    style.textContent = `
      @keyframes slideIn {
        from { transform: translateX(100%); opacity: 0; }
        to { transform: translateX(0); opacity: 1; }
      }
      @keyframes slideOut {
        from { transform: translateX(0); opacity: 1; }
        to { transform: translateX(100%); opacity: 0; }
      }
    `;
    document.head.appendChild(style);
  }
  
  toast.innerHTML = `<span>${color.icon}</span><span>${message}</span>`;
  toastContainer.appendChild(toast);
  
  // Auto-remove después de 3 segundos
  setTimeout(() => {
    toast.style.animation = 'slideOut 0.3s ease';
    setTimeout(() => {
      if (toast.parentNode) {
        toast.parentNode.removeChild(toast);
      }
    }, 300);
  }, 3000);
}

// ==================== FILTRO GLOBAL DE EVENTOS ====================

// Configurar el selector global de eventos
async function setupGlobalEventFilter() {
  const filterSelect = document.getElementById('globalEventFilter');
  const clearBtn = document.getElementById('clearFilter');
  
  if (!filterSelect) return;
  
  // Cargar eventos en el selector
  await populateGlobalEventFilter();
  
  // Event listener para cambio de filtro
  filterSelect.addEventListener('change', async (e) => {
    currentEventFilter = e.target.value ? parseInt(e.target.value) : null;
    
    if (currentEventFilter) {
      // Obtener datos del evento seleccionado
      const events = await api('/events');
      const selectedEvent = events.find(ev => ev.id === currentEventFilter);
      if (selectedEvent) {
        await showEventData(selectedEvent);
      }
    } else {
      await hideEventData();
    }
  });
  
  // Event listener para limpiar filtro
  if (clearBtn) {
    clearBtn.addEventListener('click', async () => {
      filterSelect.value = '';
      currentEventFilter = null;
      await hideEventData();
    });
  }
}

// Función para poblar el selector global de eventos
async function populateGlobalEventFilter() {
  try {
    const events = await api('/events');
    const filterSelect = document.getElementById('globalEventFilter');
    
    if (filterSelect) {
      filterSelect.innerHTML = '<option value="">-- Selecciona un evento --</option>' +
        events.map(event => `<option value="${event.id}">${event.nombre}</option>`).join('');
    }
  } catch (error) {
    console.error('Error cargando eventos para el filtro:', error);
  }
}

// ==================== VISUALIZACIÓN DE DATOS DEL EVENTO ====================

// Mostrar datos del evento
async function showEventData(event) {
  const eventDataSection = document.getElementById('eventDataSection');
  const eventDataTitle = document.getElementById('eventDataTitle');
  
  if (!eventDataSection || !eventDataTitle) return;
  
  // Mostrar la sección de datos del evento
  eventDataSection.style.display = 'block';
  eventDataTitle.textContent = `📊 Datos del Evento: ${event.nombre}`;
  
  try {
    const [candidates, votes, results] = await Promise.all([
      api(`/candidates?event_id=${event.id}`),
      api(`/votes?event_id=${event.id}`),
      api(`/results/${event.id}`)
    ]);
    
    // Mostrar datos existentes
    await displayEventCandidates(candidates);
    await displayEventVoters(votes);
    await displayEventResults(results);
    
    // Mostrar nuevas funcionalidades
    await displayEventNonVoters(event.id);
    await displayParticipationChart(event.id);
    
    // *** NUEVA FUNCIONALIDAD: Conectar WebSocket para resultados en tiempo real ***
    connectEventDataWS(event.id);
    
  } catch (error) {
    console.error('Error cargando datos del evento:', error);
  }
  
  // Mostrar todas las secciones de administración
  const sections = ['eventsSection', 'candidatesSection', 'votersSection', 'sitesSection', 'resultsSection'];
  sections.forEach(sectionId => {
    const section = document.getElementById(sectionId);
    if (section) section.style.display = 'block';
  });
}

// Ocultar datos del evento
async function hideEventData() {
  const eventDataSection = document.getElementById('eventDataSection');
  if (eventDataSection) {
    eventDataSection.style.display = 'none';
  }
  
  // Ocultar todas las secciones de administración
  const sections = ['eventsSection', 'candidatesSection', 'votersSection', 'sitesSection', 'resultsSection'];
  sections.forEach(sectionId => {
    const section = document.getElementById(sectionId);
    if (section) section.style.display = 'none';
  });
  
  // Cerrar WebSockets
  if (wsAdmin) {
    wsAdmin.close();
  }
  if (wsEventData) {
    wsEventData.close();
  }
}

// Mostrar candidatos del evento
async function displayEventCandidates(candidates) {
  const container = document.getElementById('eventCandidates');
  if (!container) return;
  
  if (candidates.length === 0) {
    container.innerHTML = '<p style="color: var(--muted); text-align: center;">No hay candidatos registrados</p>';
    return;
  }
  
  const defaultAvatar = 'data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iNTAiIGhlaWdodD0iNTAiIHZpZXdCb3g9IjAgMCA1MCA1MCIgZmlsbD0ibm9uZSIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIj4KPGNpcmNsZSBjeD0iMjUiIGN5PSIyNSIgcj0iMjUiIGZpbGw9IiNmMGYwZjAiLz4KPHN2ZyB3aWR0aD0iMzAiIGhlaWdodD0iMzAiIHZpZXdCb3g9IjAgMCAzMCAzMCIgZmlsbD0ibm9uZSIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIj4KPHBhdGggZD0iTTE1IDE1QzE3Ljc2MTQgMTUgMjAgMTIuNzYxNCAyMCAxMEMyMCA3LjIzODU4IDE3Ljc2MTQgNSAxNSA1QzEyLjIzODYgNSAxMCA3LjIzODU4IDEwIDEwQzEwIDEyLjc2MTQgMTIuMjM4NiAxNSAxNSAxNVoiIGZpbGw9IiM5OTkiLz4KPHBhdGggZD0iTTE1IDE3LjVDMTEuNjYyNSAxNi4yNSA1IDE4LjE3NSA1IDI1VjI3LjVIMjVWMjVDMjUgMTguMTc1IDExLjY2MjUgMTYuMjUgMTUgMTYuMjVaIiBmaWxsPSIjOTk5Ii8+Cjwvc3ZnPgo8L3N2Zz4K';
  
  container.innerHTML = candidates.map(candidate => `
    <div class="candidate-card">
      <img src="${candidate.foto_url || defaultAvatar}" alt="${candidate.nombre}" 
           onerror="this.src='${defaultAvatar}'">
      <div class="name">${candidate.nombre}</div>
    </div>
  `).join('');
}

// Mostrar votantes que ya votaron en el evento
async function displayEventVoters(voters) {
  const container = document.getElementById('eventVoters');
  if (!container) return;
  
  try {
    // Obtener los votos realizados para este evento específico
    const votes = await api(`/votes?event_id=${currentEventFilter}`);
    
    if (votes.length === 0) {
      container.innerHTML = '<p style="color: var(--muted); text-align: center;">Aún no hay votos registrados para este evento</p>';
      return;
    }
    
    // Mostrar la lista de votantes con su información
    container.innerHTML = votes.map(vote => `
      <div class="voter-item">
        <div class="info">
          <div class="doc">${vote.document_number}</div>
          <div class="name">${vote.voter_name}</div>
          <div class="voted-for">Votó por: <strong>${vote.candidate_name}</strong></div>
        </div>
        <div class="status">✅ Votó</div>
      </div>
    `).join('');
    
  } catch (error) {
    console.error('Error cargando votantes que votaron:', error);
    container.innerHTML = '<p style="color: var(--muted); text-align: center;">Error al cargar los votantes que votaron</p>';
  }
}

// Mostrar resultados del evento con gráficas en tiempo real
async function displayEventResults(results) {
  const container = document.getElementById('eventResults');
  if (!container) return;
  
  if (!results.candidates || results.candidates.length === 0) {
    container.innerHTML = '<p style="color: var(--muted); text-align: center;">No hay resultados disponibles</p>';
    return;
  }
  
  // Calcular total de votos
  let totalVotes = 0;
  results.totals.forEach(t => { totalVotes += +t.votes; });
  if(totalVotes === 0) totalVotes = 1;
  
  // Crear gráfica de barras similar a la sección de resultados principales
  const resultsHTML = `
    <div class="event-results-container">
      <div class="results-header">
        <h4>📊 Resultados en Tiempo Real</h4>
        <div class="total-votes">Total de votos: <strong>${totalVotes}</strong></div>
      </div>
      <div class="results-bars">
        ${results.candidates.map(candidate => {
          const total = results.totals.find(t => +t.candidate_id === +candidate.id);
          const votes = total ? +total.votes : 0;
          const pct = Math.round((votes * 100) / totalVotes);
          const isBlankVote = candidate.nombre === 'Voto en Blanco';
          
          return `
            <div class="result-bar ${isBlankVote ? 'blank-vote' : ''}">
              <div class="candidate-info">
                <div class="candidate-name">${candidate.nombre}</div>
                <div class="vote-count">${votes} votos (${pct}%)</div>
              </div>
              <div class="progress-bar">
                <div class="progress-fill" style="width: ${pct}%"></div>
              </div>
            </div>
          `;
        }).join('')}
      </div>
    </div>
  `;
  
  container.innerHTML = resultsHTML;
  
  // Configurar botón para agregar voto en blanco (ahora con selección de evento)
  const addBlankBtn = document.getElementById('addBlankVotesBtn');
  if (addBlankBtn && !addBlankBtn.hasEventListener) {
    addBlankBtn.hasEventListener = true;
    addBlankBtn.addEventListener('click', async () => {
      try {
        // Obtener lista de eventos
        const events = await api('/events');
        if (!events || events.length === 0) {
          alert('No hay eventos disponibles');
          return;
        }

        // Crear opciones para el selector
        const eventOptions = events.map(event => ({
          value: event.id,
          label: event.nombre
        }));

        // Abrir modal para seleccionar evento
        openModal({
          title: 'Agregar Voto en Blanco',
          fields: [
            {
              name: 'event_id',
              label: 'Seleccionar Evento:',
              type: 'select',
              options: eventOptions,
              value: eventOptions[0]?.value || ''
            }
          ],
          onSubmit: async (values) => {
            const eventId = parseInt(values.event_id);
            if (!eventId) {
              toast('Por favor selecciona un evento');
              return;
            }

            // Verificar si el evento ya tiene voto en blanco
            const candidates = await api('/candidates');
            const hasBlankVote = candidates.some(c => 
              c.event_id === eventId && c.nombre === 'Voto en Blanco'
            );

            if (hasBlankVote) {
              toast('Este evento ya tiene voto en blanco');
              return;
            }

            const selectedEvent = events.find(e => e.id === eventId);
            const confirmMessage = `¿Estás seguro de que deseas agregar "Voto en Blanco" al evento "${selectedEvent.nombre}"?`;
            
            if (!confirm(confirmMessage)) {
              return;
            }

            try {
              // Agregar voto en blanco al evento específico
              await api('/candidates', 'POST', {
                event_id: eventId,
                nombre: 'Voto en Blanco',
                foto_url: null
              }, true);

              toast('Voto en blanco agregado exitosamente');
              
              // Recargar datos
              await loadCandidates();
              closeModal();
              
            } catch (error) {
              console.error('Error al agregar voto en blanco:', error);
              toast(error.data?.error || 'Error al agregar voto en blanco');
            }
          }
        });

      } catch (error) {
        console.error('Error al cargar eventos:', error);
        toast('Error al cargar la lista de eventos');
      }
    });
  }
}

// ==================== ANÁLISIS DE PARTICIPACIÓN ====================

// Función para obtener votantes que NO han votado en un evento
async function getNonVotersForEvent(eventId) {
  try {
    // Obtener todos los votantes asignados al evento
    const allVoters = await api('/voters');
    const eventVoters = allVoters.filter(voter => {
      if (!voter.events) return false;
      const eventIds = voter.events.split(',').map(id => parseInt(id.trim()));
      return eventIds.includes(eventId);
    });
    
    // Obtener votantes que ya votaron
    const votes = await api(`/votes?event_id=${eventId}`);
    const voterIdsThatVoted = votes.map(vote => vote.voter_id);
    
    // Filtrar votantes que NO han votado
    const nonVoters = eventVoters.filter(voter => 
      !voterIdsThatVoted.includes(voter.id) && voter.activo
    );
    
    return nonVoters;
  } catch (error) {
    console.error('Error obteniendo no votantes:', error);
    return [];
  }
}

// Función para mostrar votantes que NO han votado
async function displayEventNonVoters(eventId) {
  const container = document.getElementById('eventNonVoters');
  if (!container) return;
  
  try {
    const nonVoters = await getNonVotersForEvent(eventId);
    
    if (nonVoters.length === 0) {
      container.innerHTML = '<p style="color: var(--success); text-align: center; font-weight: 500;">🎉 ¡Todos los votantes asignados ya han ejercido su voto!</p>';
      return;
    }
    
    // Mostrar la lista de no votantes
    container.innerHTML = nonVoters.map(voter => `
      <div class="voter-item">
        <div class="info">
          <div class="doc">${voter.document_number}</div>
          <div class="name">${voter.nombre}</div>
          <div class="voted-for">Estado: <strong>Pendiente por votar</strong></div>
        </div>
        <div class="status" style="color: var(--danger);">❌ No ha votado</div>
      </div>
    `).join('');
    
  } catch (error) {
    console.error('Error cargando no votantes:', error);
    container.innerHTML = '<p style="color: var(--muted); text-align: center;">Error al cargar los no votantes</p>';
  }
}

// Función para mostrar la gráfica de participación
async function displayParticipationChart(eventId) {
  try {
    // Obtener datos de participación
    const allVoters = await api('/voters');
    const eventVoters = allVoters.filter(voter => {
      if (!voter.events) return false;
      const eventIds = voter.events.split(',').map(id => parseInt(id.trim()));
      return eventIds.includes(eventId);
    }).filter(voter => voter.activo);
    
    const votes = await api(`/votes?event_id=${eventId}`);
    const votedCount = votes.length;
    const totalVoters = eventVoters.length;
    const notVotedCount = totalVoters - votedCount;
    
    // Calcular porcentajes
    const votedPercent = totalVoters > 0 ? Math.round((votedCount * 100) / totalVoters) : 0;
    const notVotedPercent = 100 - votedPercent;
    
    // Actualizar estadísticas
    const votedCountEl = document.getElementById('votedCount');
    const votedPercentEl = document.getElementById('votedPercent');
    const notVotedCountEl = document.getElementById('notVotedCount');
    const notVotedPercentEl = document.getElementById('notVotedPercent');
    
    if (votedCountEl) votedCountEl.textContent = votedCount;
    if (votedPercentEl) votedPercentEl.textContent = `${votedPercent}%`;
    if (notVotedCountEl) notVotedCountEl.textContent = notVotedCount;
    if (notVotedPercentEl) notVotedPercentEl.textContent = `${notVotedPercent}%`;
    
    // Actualizar barra de progreso unificada
    const votedBar = document.getElementById('votedBar');
    const notVotedBar = document.getElementById('notVotedBar');
    
    if (votedBar) {
      votedBar.style.width = `${votedPercent}%`;
      const votedText = votedBar.querySelector('.progress-text');
      if (votedText) {
        if (votedPercent > 20) {
          votedText.textContent = `${votedCount} (${votedPercent}%)`;
        } else if (votedPercent > 10) {
          votedText.textContent = `${votedPercent}%`;
        } else {
          votedText.textContent = '';
        }
      }
    }
    
    if (notVotedBar) {
      notVotedBar.style.width = `${notVotedPercent}%`;
      const notVotedText = notVotedBar.querySelector('.progress-text');
      if (notVotedText) {
        if (notVotedPercent > 20) {
          notVotedText.textContent = `${notVotedCount} (${notVotedPercent}%)`;
        } else if (notVotedPercent > 10) {
          notVotedText.textContent = `${notVotedPercent}%`;
        } else {
          notVotedText.textContent = '';
        }
      }
    }
    
  } catch (error) {
    console.error('Error cargando gráfica de participación:', error);
  }
}

// ==================== CONTROL DE VISIBILIDAD DE SECCIONES ====================

// Funcionalidad para el dropdown de secciones que controla la visibilidad de las secciones CRUD
function setupSectionToggles() {
  // Mapeo de checkboxes a sus secciones correspondientes
  const sectionToggles = {
    'toggleEvents': 'eventsSection',
    'toggleCandidates': 'candidatesSection', 
    'toggleVoters': 'votersSection',
    'toggleSites': 'sitesSection',
    'toggleResults': 'resultsSection'
  };

  // Elementos del dropdown
  const dropdownToggle = document.getElementById('sectionDropdownToggle');
  const dropdownMenu = document.getElementById('sectionDropdownMenu');
  const selectAllBtn = document.getElementById('selectAllSections');
  const clearAllBtn = document.getElementById('clearAllSections');

  // Función para actualizar el texto del botón principal
  const updateDropdownText = () => {
    const checkedBoxes = Object.keys(sectionToggles).filter(toggleId => {
      const checkbox = document.getElementById(toggleId);
      return checkbox && checkbox.checked;
    });
    
    const total = Object.keys(sectionToggles).length;
    const checked = checkedBoxes.length;
    
    const dropdownText = dropdownToggle.querySelector('.dropdown-text');
    if (checked === 0) {
      dropdownText.textContent = 'Ninguna sección';
    } else if (checked === total) {
      dropdownText.textContent = 'Todas las secciones';
    } else {
      dropdownText.textContent = `${checked} de ${total} secciones`;
    }
  };

  // Configurar event listeners para cada checkbox
  Object.keys(sectionToggles).forEach(toggleId => {
    const checkbox = document.getElementById(toggleId);
    const sectionId = sectionToggles[toggleId];
    const section = document.getElementById(sectionId);
    
    if (checkbox && section) {
      // Función para mostrar/ocultar sección
      const toggleSection = () => {
        if (checkbox.checked) {
          section.style.display = 'block';
        } else {
          section.style.display = 'none';
        }
        updateDropdownText();
      };
      
      // Aplicar estado inicial
      toggleSection();
      
      // Agregar event listener
      checkbox.addEventListener('change', toggleSection);
    }
  });

  // Manejar apertura/cierre del dropdown
  if (dropdownToggle && dropdownMenu) {
    dropdownToggle.addEventListener('click', (e) => {
      e.stopPropagation();
      const isOpen = dropdownMenu.classList.contains('show');
      
      if (isOpen) {
        dropdownMenu.classList.remove('show');
        dropdownToggle.classList.remove('active');
      } else {
        dropdownMenu.classList.add('show');
        dropdownToggle.classList.add('active');
      }
    });

    // Cerrar dropdown al hacer clic fuera
    document.addEventListener('click', (e) => {
      if (!dropdownToggle.contains(e.target) && !dropdownMenu.contains(e.target)) {
        dropdownMenu.classList.remove('show');
        dropdownToggle.classList.remove('active');
      }
    });

    // Prevenir que el dropdown se cierre al hacer clic dentro
    dropdownMenu.addEventListener('click', (e) => {
      e.stopPropagation();
    });
  }

  // Botón "Seleccionar todo"
  if (selectAllBtn) {
    selectAllBtn.addEventListener('click', () => {
      Object.keys(sectionToggles).forEach(toggleId => {
        const checkbox = document.getElementById(toggleId);
        if (checkbox) {
          checkbox.checked = true;
          checkbox.dispatchEvent(new Event('change'));
        }
      });
    });
  }

  // Botón "Deseleccionar todo"
  if (clearAllBtn) {
    clearAllBtn.addEventListener('click', () => {
      Object.keys(sectionToggles).forEach(toggleId => {
        const checkbox = document.getElementById(toggleId);
        if (checkbox) {
          checkbox.checked = false;
          checkbox.dispatchEvent(new Event('change'));
        }
      });
    });
  }

  // Función global para mostrar/ocultar todas las secciones (mantener compatibilidad)
  window.toggleAllSections = (show) => {
    Object.keys(sectionToggles).forEach(toggleId => {
      const checkbox = document.getElementById(toggleId);
      if (checkbox) {
        checkbox.checked = show;
        checkbox.dispatchEvent(new Event('change'));
      }
    });
  };

  // Inicializar el texto del dropdown
  updateDropdownText();
}

// Agregar botones de control global
const headerControls = document.querySelector('.section-toggles');
if (headerControls) {
  const showAllBtn = document.createElement('button');
  showAllBtn.textContent = 'Mostrar Todo';
  showAllBtn.className = 'btn ghost small';
  showAllBtn.onclick = () => toggleAllSections(true);
  
  const hideAllBtn = document.createElement('button');
  hideAllBtn.textContent = 'Ocultar Todo';
  hideAllBtn.className = 'btn ghost small';
  hideAllBtn.onclick = () => toggleAllSections(false);
  
  const controlsDiv = document.createElement('div');
  controlsDiv.className = 'global-controls';
  controlsDiv.appendChild(showAllBtn);
  controlsDiv.appendChild(hideAllBtn);
  
  headerControls.appendChild(controlsDiv);
}
