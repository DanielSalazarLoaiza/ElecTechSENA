// Manejador de login para usuarios internos
const emailInput = document.getElementById('email');
const passwordInput = document.getElementById('password');
const loginButton = document.getElementById('loginBtn');
const msgLabel = document.getElementById('msg');

loginButton.addEventListener('click', async () => {
  const email = emailInput.value.trim();
  const password = passwordInput.value;
  if (!email || !password) {
    msgLabel.textContent = 'Ingresa email y contraseña';
    return;
  }
  msgLabel.textContent = 'Autenticando...';
  try {
    const res = await api('/auth/login', 'POST', { email, password });
    // Guarda el token y redirige al panel de administración
    localStorage.setItem('token', res.token);
    msgLabel.textContent = 'Ingreso exitoso, redirigiendo...';
    location.href = 'admin.html';
  } catch (e) {
    // Muestra mensaje de error legible
    msgLabel.textContent = e.data?.error || 'Error de autenticación';
  }
});