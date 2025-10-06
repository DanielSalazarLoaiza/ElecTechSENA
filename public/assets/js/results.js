async function renderTotals(eventId, data){
  const bars = document.getElementById('bars');
  // Calcular el total de votos entre todos los candidatos
  let totalVotes = 0;
  data.totals.forEach(t => { totalVotes += +t.votes; });
  if(totalVotes === 0) totalVotes = 1;
  
  // Verificar si hay candidatos
  if (!data.candidates || data.candidates.length === 0) {
    bars.innerHTML = '<div class="no-data">No hay candidatos para este evento</div>';
    return;
  }
  
  bars.innerHTML = data.candidates.map(c => {
    const total = data.totals.find(t => +t.candidate_id === +c.id);
    const votes = total ? +total.votes : 0;
    const pct = Math.round((votes * 100) / totalVotes);
    const isBlankVote = c.nombre === 'Voto en Blanco';
    const barClass = isBlankVote ? 'bar blank-vote' : 'bar';
    
    return `
      <div class="${barClass}">
        <div class="fill" style="width:${pct}%"></div>
        <div class="label">${c.nombre}</div>
        <div class="percentage">${votes} votos (${pct}%)</div>
      </div>
    `;
  }).join('');
}

// Función para obtener solo eventos activos
async function getActiveEvents(){
  const data = await api('/events', 'GET', null, false); // false = sin autenticación
  return data.filter(ev => ev.estado === 'activo');
}

// Conexión persistente de WebSocket para resultados en vivo
let ws;

document.addEventListener('DOMContentLoaded', async () => {
  try {
    // Usar función para obtener solo eventos activos
    const events = await getActiveEvents();
    const sel = document.getElementById('event'); // Corregir ID del selector
    
    if (!sel) {
      console.error('No se encontró el selector de eventos');
      return;
    }
    
    if (events && events.length > 0) {
      // Limpiar opciones existentes
      sel.innerHTML = '';
      
      // Agregar opción por defecto
      const defaultOption = document.createElement('option');
      defaultOption.value = '';
      defaultOption.textContent = 'Selecciona un evento';
      sel.appendChild(defaultOption);
      
      // Agregar solo eventos activos
      events.forEach(ev => {
        const opt = document.createElement('option');
        opt.value = ev.id;
        opt.textContent = ev.nombre;
        sel.appendChild(opt);
      });
      
      // Conectar al primer evento activo automáticamente
      if (events[0]) {
        sel.value = events[0].id;
        connectWS(+events[0].id);
      }
      
      // Reconectar cuando cambie el selector
      sel.addEventListener('change', () => {
        const selectedEventId = +sel.value;
        if (selectedEventId) {
          connectWS(selectedEventId);
        } else {
          // Limpiar resultados si no hay evento seleccionado
          document.getElementById('bars').innerHTML = '<div class="no-data">Selecciona un evento para ver los resultados</div>';
        }
      });
    } else {
      // No hay eventos activos disponibles
      sel.innerHTML = '<option value="">No hay eventos activos</option>';
      document.getElementById('bars').innerHTML = '<div class="no-data">No hay eventos activos en este momento</div>';
    }
  } catch (e) {
    console.error('Error al cargar eventos:', e);
    const sel = document.getElementById('event');
    if (sel) {
      sel.innerHTML = '<option value="">Error al cargar eventos</option>';
    }
    document.getElementById('bars').innerHTML = '<div class="error">Error al cargar los datos. Por favor, recarga la página.</div>';
  }
});

function connectWS(eventId){
  // Cerrar conexión previa si existe
  if(ws && ws.readyState === WebSocket.OPEN){
    ws.close();
  }
  
  // Cargar totales iniciales (sin autenticación)
  api('/results/' + eventId, 'GET', null, false)
    .then(data => renderTotals(eventId, data))
    .catch((error) => {
      console.error('Error al cargar resultados iniciales:', error);
      document.getElementById('bars').innerHTML = '<div class="error">Error al cargar los resultados</div>';
    });
  
  // Crear nueva conexión usando la IP del servidor
  const wsHost = window.location.hostname;
  const wsUrl = `ws://${wsHost}:8080/?event_id=${eventId}`;
  console.log('🔌 Conectando WebSocket a:', wsUrl);
  
  ws = new WebSocket(wsUrl);
  
  ws.onopen = function(event) {
    console.log('✅ WebSocket conectado exitosamente para evento:', eventId);
  };
  
  ws.onmessage = async (ev) => {
    console.log('📨 Mensaje WebSocket recibido:', ev.data);
    try {
      // Al recibir mensaje, solicitar datos completos (sin autenticación)
      const data = await api('/results/' + eventId, 'GET', null, false);
      await renderTotals(eventId, data);
      console.log('🔄 Resultados actualizados automáticamente');
    } catch (error) {
      console.error('❌ Error al actualizar resultados:', error);
    }
  };
  
  ws.onerror = function(error) {
    console.error('❌ Error WebSocket:', error);
  };
  
  ws.onclose = function(event) {
    console.log('🔌 WebSocket cerrado:', event.code, event.reason);
    if (event.code !== 1000 && event.code !== 1001) {
      console.log('🔄 Conexión perdida, reintentando en 3 segundos...');
      setTimeout(() => connectWS(eventId), 3000);
    }
  };
}
