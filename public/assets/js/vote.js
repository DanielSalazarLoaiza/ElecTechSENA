// Script para la pantalla de votación

async function getActiveEvents(){
  const data = await api('/events');
  return data.filter(ev => ev.estado === 'activo');
}

async function populateEvents(){
  const sel = document.getElementById('event');
  const events = await getActiveEvents();
  sel.innerHTML = events.map(ev => `<option value="${ev.id}">${ev.nombre}</option>`).join('');
  return events;
}

async function loadCandidates(eventId){
  const data = await api('/candidates?event_id='+eventId);
  const cont = document.getElementById('candidates');
  
  cont.innerHTML = data.map(c => {
    const isBlankVote = c.nombre === 'Voto en Blanco';
    const cardClass = isBlankVote ? 'card blank-vote-card' : 'card candidate-card';
    const icon = isBlankVote ? '🗳️' : '👤';
    
    return `<label class="${cardClass}" style="cursor:pointer">
      <div class="candidate-content">
        <div class="candidate-icon">${icon}</div>
        <div class="candidate-info">
          <input type="radio" name="cand" value="${c.id}" class="candidate-radio">
          <strong class="candidate-name">${c.nombre}</strong>
          ${isBlankVote ? '<p class="blank-vote-description">Selecciona esta opción si no deseas votar por ningún candidato específico</p>' : ''}
        </div>
      </div>
    </label>`;
  }).join('');
}

document.getElementById('loadEv').addEventListener('click', async () => {
  const doc = document.getElementById('doc').value.trim();
  if(!doc){ alert('Ingresa documento'); return; }
  document.getElementById('voteBox').style.display = 'block';
  const events = await populateEvents();
  if(events.length > 0){
    await loadCandidates(+events[0].id);
  }
});

document.getElementById('event').addEventListener('change', async (e) => {
  const id = +e.target.value;
  await loadCandidates(id);
});

document.getElementById('sendVote').addEventListener('click', async () => {
  const doc = document.getElementById('doc').value.trim();
  const eventId = +document.getElementById('event').value;
  const candInput = document.querySelector('input[name="cand"]:checked');
  if(!candInput){ alert('Selecciona un candidato o voto en blanco'); return; }
  const candidateId = +candInput.value;
  
  // Verificar si es voto en blanco para mostrar confirmación especial
  const candidateLabel = candInput.closest('label').querySelector('.candidate-name').textContent;
  const isBlankVote = candidateLabel === 'Voto en Blanco';
  
  if (isBlankVote) {
    const confirm = window.confirm('¿Estás seguro de que deseas votar en blanco? Esta acción no se puede deshacer.');
    if (!confirm) return;
  }
  
  try {
    const res = await api('/votes','POST', { event_id: eventId, document_number: doc, candidate_id: candidateId });
    const message = isBlankVote ? '¡Voto en blanco registrado!' : '¡Voto registrado!';
    document.getElementById('msg').textContent = message;
    document.getElementById('sendVote').disabled = true;
  } catch (e) {
    alert(e.data?.error || 'Error');
  }
});
