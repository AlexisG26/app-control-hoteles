// Control de Hoteles · PWA (sin dependencias)
const API = (self.APP_CONFIG?.API_URL || '').replace(/\/$/, '');
const TZ = 'America/Tegucigalpa';
const $ = (id) => document.getElementById(id);
const app = $('app');

// ---------------- Utilidades ----------------
const esc = (t) => String(t ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const fmt = (n) => 'L ' + (Math.round((+n || 0) * 100) / 100).toLocaleString('es-HN', { minimumFractionDigits: 0, maximumFractionDigits: 2 });
const fmt2 = (n) => 'L ' + (+n || 0).toLocaleString('es-HN', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
const fmtShort = (n) => Math.round(+n || 0).toLocaleString('es-HN');
const hnDate = (ms = Date.now()) => new Intl.DateTimeFormat('en-CA', { timeZone: TZ, year: 'numeric', month: '2-digit', day: '2-digit' }).format(ms);
const hnTime = (ms = Date.now()) => new Intl.DateTimeFormat('es-HN', { timeZone: TZ, hour: '2-digit', minute: '2-digit', hour12: true }).format(ms);
const hnDay = (ms) => new Intl.DateTimeFormat('es-HN', { timeZone: TZ, weekday: 'long', day: 'numeric', month: 'short' }).format(ms);
const hnShort = (ms) => new Intl.DateTimeFormat('es-HN', { timeZone: TZ, day: 'numeric', month: 'short' }).format(ms);
const parseD = (s) => { const [y, m, d] = s.split('-').map(Number); return new Date(Date.UTC(y, m - 1, d, 12)); };
const addDays = (s, n) => { const d = parseD(s); d.setUTCDate(d.getUTCDate() + n); return d.toISOString().slice(0, 10); };
const monday = (s) => addDays(s, -((parseD(s).getUTCDay() + 6) % 7));
const DOW = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
const LS = {
  get(k, d) { try { const v = localStorage.getItem(k); return v == null ? d : JSON.parse(v); } catch { return d; } },
  set(k, v) { try { localStorage.setItem(k, JSON.stringify(v)); } catch { /* sin almacenamiento */ } },
  del(k) { try { localStorage.removeItem(k); } catch { /* */ } },
};
const b64u = (buf) => btoa(String.fromCharCode(...new Uint8Array(buf))).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
const unb64u = (s) => Uint8Array.from(atob(s.replace(/-/g, '+').replace(/_/g, '/') + '==='.slice((s.length + 3) % 4)), (c) => c.charCodeAt(0));

function toast(t) {
  const el = $('toast'); el.textContent = t; el.hidden = false;
  clearTimeout(toast.t); toast.t = setTimeout(() => { el.hidden = true; }, 2600);
}

// ---------------- API ----------------
let token = LS.get('ch-token', null);
async function api(method, path, body, { raw = false } = {}) {
  const headers = {};
  if (token) headers.authorization = `Bearer ${token}`;
  let payload;
  if (body instanceof FormData) payload = body;
  else if (body !== undefined) { headers['content-type'] = 'application/json'; payload = JSON.stringify(body); }
  let res;
  try { res = await fetch(API + path, { method, headers, body: payload }); }
  catch { throw new Error('Sin conexión con el servidor. Revisa tu internet.'); }
  if (raw && res.ok) return res;
  const data = res.status === 204 ? null : await res.json().catch(() => null);
  if (res.status === 401 && token) { logout(false); throw new Error(data?.error || 'Tu sesión terminó.'); }
  if (!res.ok) throw new Error(data?.error || `Error ${res.status}`);
  return data;
}

// ---------------- Estado ----------------
let me = null; // { user, hotels, pay, vapidPublicKey }
let unread = 0;
let refreshTimer = null;
const roleLabel = { admin: 'Administración', contabilidad: 'Contabilidad', recepcion: 'Recepción y reservas', limpieza: 'Limpieza', mantenimiento: 'Mantenimiento' };
const statusLabel = { libre: 'Libre', ocupada: 'Ocupada', por_limpiar: 'Por limpiar', limpiando: 'Limpiando', bloqueada: 'Bloqueada' };
const hotelById = (id) => me.hotels.find((h) => h.id === id) || (me.demo_hotels || []).find((h) => h.id === id);
const has = (hotelId, ...roles) => { const h = hotelById(hotelId); return !!h && roles.some((r) => h.roles.includes(r)); };
const isGlobal = () => !!me.user.is_owner; // el panel global es solo para gerencia

function logout(callApi = true) {
  if (callApi && token) api('POST', '/api/auth/logout').catch(() => {});
  token = null; me = null; LS.del('ch-token');
  location.hash = '#/entrar';
  render();
}

// ---------------- Rutas ----------------
function parseRoute() {
  const parts = location.hash.replace(/^#\/?/, '').split('/').filter(Boolean);
  return { parts, name: parts[0] || 'inicio' };
}
function go(hash) { if (location.hash === hash) render(); else location.hash = hash; }

function homeRoute() {
  if (isGlobal()) return '#/global';
  const h = me.hotels[0];
  if (!h) return me.events?.length ? (me.events.length === 1 ? `#/eventos/${me.events[0].id}` : '#/eventos') : '#/ajustes';
  const order = [['recepcion', 'recepcion'], ['limpieza', 'limpieza'], ['mantenimiento', 'problemas'], ['contabilidad', 'contabilidad']];
  for (const [role, view] of order) if (h.roles.includes(role) && hotelTabs(h).some((t) => t[0] === view)) return `#/hotel/${h.id}/${view}`;
  return '#/ajustes';
}
function hotelTabs(h) {
  const t = [];
  if (h.roles.includes('recepcion')) t.push(['recepcion', 'Habitaciones', 'key']);
  if (h.roles.includes('limpieza') && h.cleaning !== 0) t.push(['limpieza', 'Limpieza', 'broom']);
  if (h.roles.some((r) => ['recepcion', 'limpieza', 'mantenimiento'].includes(r))) t.push(['problemas', 'Problemas', 'wrench']);
  if (h.roles.includes('contabilidad')) t.push(['contabilidad', 'Contabilidad', 'cash']);
  if (h.roles.includes('contabilidad') && h.quote_info) t.push(['cotizaciones', 'Cotizaciones', 'doc']);
  if (me?.user?.is_owner) t.push(['historial', 'Historial', 'history']);
  return t;
}
const globalTabs = () => [['#/global', 'Resumen', 'grid'], ['#/finanzas', 'Finanzas', 'chart'], ['#/historial', 'Historial', 'history'], ['#/clientes', 'Clientes', 'person'], ['#/eventos', 'Eventos', 'ticket'], ['#/usuarios', 'Equipo', 'users']];

window.addEventListener('hashchange', render);
document.addEventListener('visibilitychange', () => { if (!document.hidden && me) softRefresh(); });

async function render() {
  closeSheet();
  clearInterval(refreshTimer);
  const r = parseRoute();
  if (!token) return viewLogin();
  if (!me) {
    try { me = await api('GET', '/api/me'); } catch (e) { if (!token) return; app.innerHTML = errorBox(e.message); return; }
    loadUnread();
  }
  try {
    if (r.name === 'inicio' || r.name === 'entrar') return go(homeRoute());
    if (r.name === 'global' && isGlobal()) return await viewGlobal();
    if (r.name === 'finanzas' && isGlobal()) return await viewFinanzas();
    if (r.name === 'hotel') {
      const h = hotelById(r.parts[1]);
      if (!h) return go(homeRoute());
      LS.set('ch-hotel', h.id);
      const view = r.parts[2] || hotelTabs(h)[0]?.[0];
      // Gerencia: el historial de un hotel abre el historial ya filtrado por ese hotel
      if (view === 'historial' && me.user.is_owner) { LS.set('ch-hist', { ...LS.get('ch-hist', { period: '30', status: '', q: '' }), hotel: h.id }); return go('#/historial'); }
      const fn = { recepcion: viewRecepcion, limpieza: viewLimpieza, problemas: viewProblemas, contabilidad: viewContabilidad, cotizaciones: viewCotizaciones }[view];
      if (!fn || !hotelTabs(h).some((t) => t[0] === view)) return go(homeRoute());
      return await fn(h);
    }
    if (r.name === 'eventos' && (me.user.is_owner || me.events?.length)) return r.parts[1] ? await viewEvento(+r.parts[1]) : await viewEventos();
    if (r.name === 'avisos') return await viewAvisos();
    if (r.name === 'ajustes') return await viewAjustes();
    if (r.name === 'usuarios' && me.user.is_owner) return await viewUsuarios();
    if (r.name === 'historial' && me.user.is_owner) return await viewHistorial();
    if (r.name === 'clientes' && me.user.is_owner) return await viewClientes();
    if (r.name === 'comisiones' && me.user.is_owner) return await viewComisiones();
    go(homeRoute());
  } catch (e) {
    app.innerHTML = header() + errorBox(e.message);
  }
}
const errorBox = (m) => `<div class="panel"><h2>No se pudo cargar</h2><p>${esc(m)}</p><button class="btn ghost" onclick="location.reload()">Reintentar</button></div>`;

// Recarga silenciosa de la vista actual (cada 20 s en pantallas de operación).
async function softRefresh() {
  if (document.querySelector('.scrim')) return;
  const y = scrollY;
  await render();
  scrollTo(0, y);
}
function autoRefresh() { refreshTimer = setInterval(() => { if (!document.hidden) softRefresh(); }, 20000); }

// ---------------- Íconos (trazos simples, heredan el color del texto) ----------------
const ICON = {
  key: '<circle cx="8" cy="15" r="4"/><path d="M11 12l9-9M17 6l3 3M15 8l2 2"/>',
  broom: '<path d="M14 4l-4 8M7 13h8l1 7H6z"/><path d="M9 20v-3M12 20v-3"/>',
  wrench: '<path d="M14.5 5.5a4 4 0 0 0 4.9 5L12 18a2.1 2.1 0 0 1-3-3l7.5-7.4a4 4 0 0 0-2-2.1z"/>',
  doc: '<path d="M7 3h7l5 5v13H7z"/><path d="M14 3v5h5M10 13h6M10 17h6"/>',
  cash: '<rect x="3" y="6" width="18" height="12" rx="2"/><circle cx="12" cy="12" r="2.5"/><path d="M6 9v.01M18 15v.01"/>',
  grid: '<rect x="4" y="4" width="7" height="7" rx="1.5"/><rect x="13" y="4" width="7" height="7" rx="1.5"/><rect x="4" y="13" width="7" height="7" rx="1.5"/><rect x="13" y="13" width="7" height="7" rx="1.5"/>',
  chart: '<path d="M4 20h16M7 16v-4M12 16V8M17 16v-7"/>',
  history: '<path d="M4 12a8 8 0 1 0 2.4-5.7"/><path d="M4 4v4h4"/><path d="M12 8v4l3 2"/>',
  camera: '<path d="M4 8h3l2-3h6l2 3h3v11H4z"/><circle cx="12" cy="13" r="3.5"/>',
  person: '<circle cx="12" cy="8" r="3.5"/><path d="M5 20a7 7 0 0 1 14 0"/>',
  users: '<circle cx="9" cy="8" r="3"/><path d="M3.5 19a5.5 5.5 0 0 1 11 0M16 5.5a3 3 0 0 1 0 5.5M17.5 19a5 5 0 0 0-2.5-4.3"/>',
  bell: '<path d="M6 16V11a6 6 0 0 1 12 0v5l1.5 2h-15z"/><path d="M10 20a2 2 0 0 0 4 0"/>',
  ticket: '<path d="M4 7h16v3a2 2 0 0 0 0 4v3H4v-3a2 2 0 0 0 0-4z"/><path d="M14 7v10" stroke-dasharray="2 2"/>',
  gear: '<circle cx="12" cy="12" r="3"/><path d="M12 3v2.5M12 18.5V21M3 12h2.5M18.5 12H21M5.6 5.6l1.8 1.8M16.6 16.6l1.8 1.8M5.6 18.4l1.8-1.8M16.6 7.4l1.8-1.8"/>',
};
const icon = (n) => `<svg viewBox="0 0 24 24" width="24" height="24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">${ICON[n] || ''}</svg>`;

// ---------------- Encabezado y barra inferior ----------------
function header(current = {}) {
  const hotelSel = current.hotel;
  const gl = isGlobal();
  const title = hotelSel ? hotelSel.name : (current.title || 'Control de Hoteles');
  const switcher = me.hotels.length > 1 || gl
    ? `<div class="seg ctx" role="group" aria-label="Hotel">
        ${gl ? `<button aria-pressed="${current.global ? 'true' : 'false'}" data-go="#/global">Global</button>` : ''}
        ${me.hotels.map((h) => `<button aria-pressed="${hotelSel?.id === h.id}" data-go="#/hotel/${h.id}/${hotelTabs(h)[0]?.[0] || ''}">${esc(h.name.replace('Hostal ', ''))}</button>`).join('')}
      </div>` : '';
  const items = hotelSel
    ? hotelTabs(hotelSel).map(([k, l, ic]) => [`#/hotel/${hotelSel.id}/${k}`, l, ic, current.view === k])
    : current.global ? globalTabs().map(([href, l, ic]) => [href, l, ic, current.view === href]) : [];
  const nav = items.length > 1
    ? `<nav class="tabbar" aria-label="Secciones">${items.map(([href, l, ic, on]) => `<a href="${href}" ${on ? 'aria-current="page"' : ''}>${icon(ic)}<span>${l}</span></a>`).join('')}</nav>` : '';
  const initials = me.user.name.split(/\s+/).map((w) => w[0]).slice(0, 2).join('').toUpperCase();
  return `
    <header class="appbar">
      <div class="appbar-row">
        <div class="brand"><img src="icons/icon-192.png" alt=""><div><b>${esc(title)}</b><small>${esc(me.user.name)} · <span class="clock" id="clock">${hnTime()}</span></small></div></div>
        <div class="top-actions">
          <button class="round" data-go="#/avisos" aria-label="Avisos${unread ? `, ${unread} sin leer` : ''}">${icon('bell')}${unread ? `<span class="dot">${unread > 9 ? '9+' : unread}</span>` : ''}</button>
          <button class="round avatar" data-go="#/ajustes" aria-label="Ajustes">${esc(initials)}</button>
        </div>
      </div>
      ${switcher}
    </header>
    ${hotelSel?.demo_of ? `<div class="demo-bar"><span><b>MODO DEMO</b> · práctica: nada de esto toca los datos reales ni avisa a nadie.</span>
      <span class="demo-acts"><button class="mini" data-demo-reset="${hotelSel.id}">Vaciar</button><button class="mini primary" data-go="#/hotel/${hotelSel.demo_of}/${hotelTabs(hotelById(hotelSel.demo_of) || hotelSel)[0]?.[0] || ''}">Salir</button></span></div>`
      : hotelSel && (me.demo_hotels || []).some((d) => d.demo_of === hotelSel.id) ? `<button class="demo-enter" data-go="#/hotel/${me.demo_hotels.find((d) => d.demo_of === hotelSel.id).id}/${hotelTabs(hotelSel)[0]?.[0] || ''}">▶ Probar en modo DEMO</button>` : ''}
    ${nav}`;
}
// Apariencia (claro / oscuro / automático): solo cambia colores
function applyTheme(t) {
  if (t === 'light' || t === 'dark') document.documentElement.dataset.theme = t; else delete document.documentElement.dataset.theme;
  const dark = t === 'dark' || (t !== 'light' && matchMedia('(prefers-color-scheme: dark)').matches);
  document.querySelectorAll('meta[name="theme-color"]').forEach((m) => { m.setAttribute('content', dark ? '#000000' : '#f2f2f7'); m.removeAttribute('media'); });
}
applyTheme(LS.get('ch-theme', 'auto'));
document.addEventListener('click', (e) => {
  const dr = e.target.closest('[data-demo-reset]');
  if (dr) {
    if (dr.dataset.sure !== '1') { dr.dataset.sure = '1'; dr.textContent = '¿Borrar todo? Toca otra vez'; setTimeout(() => { if (dr.isConnected) { dr.dataset.sure = ''; dr.textContent = 'Vaciar'; } }, 4000); return; }
    api('POST', `/api/hotels/${dr.dataset.demoReset}/demo-reset`).then(() => { toast('DEMO vacía: todas las habitaciones libres'); render(); }).catch((er) => toast(er.message));
    return;
  }
  const tp = e.target.closest('[data-theme-pick]');
  if (tp) { LS.set('ch-theme', tp.dataset.themePick); applyTheme(tp.dataset.themePick); document.querySelectorAll('[data-theme-pick]').forEach((b) => b.setAttribute('aria-pressed', String(b === tp))); return; }
  const g = e.target.closest('[data-go]');
  if (g) { e.preventDefault(); go(g.dataset.go); }
});
setInterval(() => { const c = $('clock'); if (c) c.textContent = hnTime(); }, 15000);
async function loadUnread() {
  try {
    const l = await api('GET', '/api/notifications');
    unread = l.filter((n) => !n.read_at).length;
  } catch { /* */ }
}

// ---------------- Hoja de acciones ----------------
function sheet(html, bind) {
  $('sheetHost').innerHTML = `<div class="scrim" id="scrim"><div class="sheet" role="dialog" aria-modal="true">${html}</div></div>`;
  $('scrim').addEventListener('click', (e) => { if (e.target.id === 'scrim') closeSheet(); });
  bind?.();
  const f = $('sheetHost').querySelector('input:not([type=checkbox]):not([type=file]), textarea');
  if (f && matchMedia('(pointer:fine)').matches) f.focus();
}
function closeSheet() { $('sheetHost').innerHTML = ''; }
document.addEventListener('keydown', (e) => { if (e.key === 'Escape') closeSheet(); });

async function act(btn, fn, okMsg) {
  const err = $('err');
  if (err) err.textContent = '';
  btn.disabled = true;
  try { await fn(); closeSheet(); if (okMsg) toast(okMsg); await softRefresh(); if (act.next) { const n = act.next; act.next = null; n(); } }
  catch (e) { act.next = null; if (err) err.textContent = e.message; else toast(e.message); btn.disabled = false; }
}

function payFields(h) {
  const pays = me.pay.filter((p) => p !== 'Orden de compra' || h.allow_po);
  return `<label>Forma de pago<select id="f-pay">${pays.map((p) => `<option>${p}</option>`).join('')}</select></label>
    <label id="poL" hidden>Número de orden de compra<input id="f-po" autocomplete="off" placeholder="Ej. OC-2026-0153"></label>
    <p class="note" id="pendL" hidden>Queda como <b>pago pendiente</b>. No suma a la caja hasta que se cobre en <b>Pagos pendientes</b>, con su comprobante.</p>
    <label id="usdL" hidden>Total cobrado en dólares (US$)<input id="f-usd" type="number" min="0" step="any" inputmode="decimal" placeholder="Ej. 120"></label>
    <p class="note" id="usdN" hidden>Se pasa a lempiras con la <b>tasa del día siguiente</b>, que es cuando cae el dinero de PayPal. Contabilidad puede ajustar lo que realmente cayó.</p>`;
}
function bindPay() {
  const s = $('f-pay');
  s?.addEventListener('change', () => {
    $('poL').hidden = s.value !== 'Orden de compra'; if (!$('poL').hidden) $('f-po').focus();
    if ($('pendL')) $('pendL').hidden = s.value !== 'Pendiente';
    if ($('usdL')) { $('usdL').hidden = $('usdN').hidden = s.value !== 'PayPal'; if (s.value === 'PayPal') $('f-usd').focus(); }
  });
}
const payBody = () => {
  const pay = $('f-pay').value;
  const b = { pay, po: $('f-po')?.value.trim() || undefined };
  if (pay === 'PayPal' && $('f-usd')) {
    if (!(+$('f-usd').value > 0)) throw new Error('Escribe cuántos dólares pagó por PayPal.');
    b.usd = +$('f-usd').value;
  }
  return b;
};

// ================= INICIO DE SESIÓN =================
function viewLogin() {
  const canPasskey = !!window.PublicKeyCredential;
  const hasPasskey = LS.get('ch-passkey', false);
  app.innerHTML = `
    <div class="login">
      <img class="logo" src="icons/icon-192.png" alt="">
      <div class="stack" style="gap:6px"><h1>Control de Hoteles</h1><p class="hint">Hostal Prado Alto · ProKinto</p></div>
      ${canPasskey && hasPasskey ? `<button class="btn big" id="pk">Entrar con huella o Face ID</button><div class="divider">o con tu correo</div>` : ''}
      <form id="f1" class="stack">
        <label>Correo<input id="email" type="email" autocomplete="email" inputmode="email" required value="${esc(LS.get('ch-email', ''))}"></label>
        <button class="btn ${hasPasskey ? 'ghost' : 'big'}" id="send">Enviar código a mi correo</button>
        <button class="btn ghost" type="button" id="haveCode">Ya tengo un código de acceso</button>
      </form>
      <form id="f2" class="stack" hidden>
        <p id="sentMsg">Te enviamos un código de 6 números a <b id="sentTo"></b>.</p>
        <label>Código<input id="code" class="code-input" inputmode="numeric" autocomplete="one-time-code" maxlength="6" pattern="[0-9]*" required></label>
        <button class="btn big" id="verify">Entrar</button>
        <button class="btn ghost" type="button" id="back">Usar otro correo</button>
      </form>
      <div class="err" id="err"></div>
      ${!API || API.includes('127.0.0.1') ? '<p class="hint">Modo de prueba: la app apunta a una API local.</p>' : ''}
      ${isStandalone() ? '' : `<button class="btn ghost" type="button" id="getApp">${isIOS() ? 'Instalar en iPhone' : 'Descargar la app (Android / Samsung)'}</button>`}
    </div>`;
  if ($('getApp')) $('getApp').onclick = installGuide;
  const err = (m) => { $('err').textContent = m; };
  $('f1').onsubmit = async (e) => {
    e.preventDefault(); err('');
    const email = $('email').value.trim();
    $('send').disabled = true;
    try {
      const r = await api('POST', '/api/auth/code', { email });
      LS.set('ch-email', email);
      $('sentTo').textContent = email; $('f1').hidden = true; $('f2').hidden = false;
      if (r.devCode) $('code').value = r.devCode;
      $('code').focus();
    } catch (x) { err(x.message + ' Si gerencia te dio un código de acceso, toca "Ya tengo un código de acceso".'); }
    $('send').disabled = false;
  };
  $('f2').onsubmit = async (e) => {
    e.preventDefault(); err('');
    $('verify').disabled = true;
    try {
      const r = await api('POST', '/api/auth/verify', { email: $('email').value.trim(), code: $('code').value });
      await startSession(r.token);
    } catch (x) { err(x.message); $('verify').disabled = false; }
  };
  $('code').addEventListener('input', (e) => { if (e.target.value.replace(/\D/g, '').length === 6) $('f2').requestSubmit(); });
  $('back').onclick = () => { $('f2').hidden = true; $('f1').hidden = false; };
  $('haveCode').onclick = () => {
    const email = $('email').value.trim();
    if (!$('email').checkValidity() || !email) { err('Escribe primero tu correo.'); $('email').focus(); return; }
    err(''); LS.set('ch-email', email);
    $('sentMsg').innerHTML = `Escribe el código de acceso que te dio gerencia para <b>${esc(email)}</b>.`;
    $('f1').hidden = true; $('f2').hidden = false; $('code').focus();
  };
  if ($('pk')) $('pk').onclick = () => passkeyLogin().catch((x) => err(x.message));
}

async function startSession(t) {
  token = t; LS.set('ch-token', t); me = null;
  location.hash = '#/inicio';
  await render();
  // Después del primer ingreso, ofrecer huella y avisos.
  if (window.PublicKeyCredential && !LS.get('ch-passkey', false) && !LS.get('ch-passkey-skip', false)) offerSetup();
}

async function passkeyLogin() {
  const o = await api('POST', '/api/auth/passkey/login-options', {});
  let cred;
  try {
    cred = await navigator.credentials.get({ publicKey: { ...o.publicKey, challenge: unb64u(o.publicKey.challenge) } });
  } catch { throw new Error('No se completó la verificación. Puedes entrar con tu correo.'); }
  const r = await api('POST', '/api/auth/passkey/login', {
    challengeId: o.challengeId, id: cred.id,
    clientDataJSON: b64u(cred.response.clientDataJSON), authenticatorData: b64u(cred.response.authenticatorData),
    signature: b64u(cred.response.signature),
  });
  await startSession(r.token);
}

async function passkeyRegister() {
  const o = await api('POST', '/api/auth/passkey/register-options', {});
  const pk = o.publicKey;
  let cred;
  try {
    cred = await navigator.credentials.create({ publicKey: {
      ...pk, challenge: unb64u(pk.challenge), user: { ...pk.user, id: unb64u(pk.user.id) },
      excludeCredentials: pk.excludeCredentials.map((c) => ({ ...c, id: unb64u(c.id) })),
    } });
  } catch (e) {
    if (e.name === 'InvalidStateError') throw new Error('Este dispositivo ya tiene la huella o Face ID activada.');
    throw new Error('No se completó la activación.');
  }
  const res = cred.response;
  if (!res.getPublicKey || !res.getPublicKey()) throw new Error('Este navegador no permite activar la huella. Actualízalo o usa Chrome o Safari.');
  await api('POST', '/api/auth/passkey/register', {
    challengeId: o.challengeId, id: cred.id,
    clientDataJSON: b64u(res.clientDataJSON), authenticatorData: b64u(res.getAuthenticatorData()),
    publicKey: b64u(res.getPublicKey()), alg: res.getPublicKeyAlgorithm(), label: deviceName(),
  });
  LS.set('ch-passkey', true);
}
function deviceName() {
  const ua = navigator.userAgent;
  if (/iPhone/.test(ua)) return 'iPhone'; if (/iPad/.test(ua)) return 'iPad'; if (/Android/.test(ua)) return 'Android';
  if (/Mac/.test(ua)) return 'Mac'; if (/Windows/.test(ua)) return 'Windows'; return 'Este dispositivo';
}

function offerSetup() {
  sheet(`<h3>Entra más rápido</h3>
    <p>Activa la huella o Face ID en este teléfono para no tener que escribir el código cada vez.</p>
    <div class="err" id="err"></div>
    <div class="row"><button class="btn ghost" id="skip">Ahora no</button><button class="btn" id="ok">Activar huella o Face ID</button></div>`, () => {
    $('skip').onclick = () => { LS.set('ch-passkey-skip', true); closeSheet(); };
    $('ok').onclick = async () => {
      try { await passkeyRegister(); closeSheet(); toast('Listo. La próxima vez entra con tu huella o rostro.'); }
      catch (e) { $('err').textContent = e.message; }
    };
  });
}

// ================= PANEL GLOBAL (dueño) =================
async function viewGlobal() {
  const ov = await api('GET', '/api/overview');
  const t = ov.totals;
  const statusKeys = ['libre', 'ocupada', 'por_limpiar', 'limpiando', 'bloqueada'];
  const colors = { libre: 'var(--free)', ocupada: 'var(--occ)', por_limpiar: 'var(--dirty)', limpiando: 'var(--cleaning)', bloqueada: 'var(--block)' };
  app.innerHTML = header({ global: true, view: '#/global', title: 'Gerencia' }) + `
    <section>
      <div class="sec-head"><h1>Todos los hoteles</h1><span class="hint">${esc(hnDay(Date.now()))}</span></div>
      <div class="tiles">
        <div class="tile s-libre"><b>${t.libre}</b><span>Libres</span></div>
        <div class="tile s-ocupada"><b>${t.ocupada}</b><span>Ocupadas</span></div>
        <div class="tile s-por_limpiar"><b>${t.por_limpiar}</b><span>Por limpiar</span></div>
        <div class="tile s-bloqueada"><b>${t.bloqueada}</b><span>Con problema</span></div>
      </div>
      <div class="panel">
        <div class="money">
          <div><span>Hoy</span><b>${fmt(t.today)}</b></div>
          <div><span>Esta semana</span><b>${fmt(t.week)}</b></div>
          <div><span>Este mes</span><b>${fmt(t.month)}</b></div>
        </div>
        <a class="btn ghost" href="#/finanzas">Ver análisis por hotel</a>
        ${t.open_issues || t.po_alerts || t.pending_count ? `<div class="alerts">
          ${t.open_issues ? `<span class="tag t-bloqueada">${t.open_issues} problema${t.open_issues > 1 ? 's' : ''} abierto${t.open_issues > 1 ? 's' : ''}</span>` : ''}
          ${t.pending_count ? `<span class="tag t-warn">${fmt(t.pending_amount)} por cobrar (${t.pending_count})</span>` : ''}
          ${t.po_alerts ? `<span class="tag t-warn">${t.po_alerts} orden${t.po_alerts > 1 ? 'es' : ''} de compra con aviso</span>` : ''}
        </div>` : ''}
      </div>
    </section>
    <section class="hotels">
      ${ov.hotels.map((h) => `
        <button class="panel hotel-card" data-go="#/hotel/${h.id}/${hotelTabs(hotelById(h.id))[0]?.[0] || 'contabilidad'}">
          <div class="sec-head"><h2>${esc(h.name)}</h2><span class="tag t-info">Ocupación ${h.occupancy}%</span></div>
          <div class="occbar" aria-hidden="true">${statusKeys.map((k) => `<i class="${k}" style="width:${h.total ? (h.counts[k] / h.total) * 100 : 0}%"></i>`).join('')}</div>
          <div class="legend">${statusKeys.map((k) => `<span style="--c:${colors[k]}">${statusLabel[k]} ${h.counts[k]}</span>`).join('')}</div>
          <div class="money">
            <div><span>Hoy</span><b>${fmt(h.revenue.today)}</b></div>
            <div><span>Semana</span><b>${fmt(h.revenue.week)}</b></div>
            <div><span>Mes</span><b>${fmt(h.revenue.month)}</b></div>
          </div>
          <div class="alerts">
            ${h.checkouts_today ? `<span class="tag t-warn">${h.checkouts_today} salida${h.checkouts_today > 1 ? 's' : ''} hoy</span>` : ''}
            ${h.open_issues ? `<span class="tag t-bloqueada">${h.open_issues} problema${h.open_issues > 1 ? 's' : ''}</span>` : ''}
            ${h.po_pending ? `<span class="tag ${h.po_alerts ? 't-bad' : 't-info'}">${h.po_pending} OC pendiente${h.po_pending > 1 ? 's' : ''} · ${fmt(h.po_pending_amount)}</span>` : ''}
          </div>
        </button>`).join('')}
    </section>
    ${installBanner()}`;
  bindInstall();
  autoRefresh();
}


// ================= FINANZAS (gerencia) =================
// Cuánto generó cada hotel en el período, su parte del total y cómo va contra el período anterior.
const PERIODS = [['hoy', 'Hoy'], ['semana', 'Semana'], ['mes', 'Mes'], ['mes_ant', 'Mes pasado'], ['anio', 'Año']];
function periodRange(k) {
  const t = hnDate();
  if (k === 'hoy') return [t, t];
  if (k === 'semana') return [monday(t), t];
  if (k === 'mes') return [t.slice(0, 8) + '01', t];
  if (k === 'anio') return [t.slice(0, 5) + '01-01', t];
  const first = t.slice(0, 8) + '01';
  const lastPrev = addDays(first, -1);
  return [lastPrev.slice(0, 8) + '01', lastPrev];
}
const MONTHS = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];
const HOTEL_COLOR = ['var(--h1)', 'var(--h2)', 'var(--h3)'];
const delta = (d, prev) => (d === null
  ? `<span class="chg flat">${prev ? '' : 'Sin datos del período anterior'}</span>`
  : `<span class="chg ${d > 0 ? 'up' : d < 0 ? 'down' : 'flat'}">${d > 0 ? '▲' : d < 0 ? '▼' : '='} ${Math.abs(d)}%</span>`);

// ================= FINANZAS (gerencia): reporte mensual =================
const WEEKDAYS = ['Dom', 'Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb'];
const PAY_COLOR = { Efectivo: 'var(--free-dot)', Tarjeta: 'var(--cleaning-dot)', Transferencia: 'var(--brass)', PayPal: 'var(--paypal)', 'Orden de compra': 'var(--block-dot)' };
const finState = { day: null, metric: 'ingresos' };
const pct = (a, b) => (b ? Math.round((a / b) * 1000) / 10 : 0);
const lastDay = (m) => { const [y, mo] = m.split('-').map(Number); return new Date(Date.UTC(y, mo, 0)).getUTCDate(); };
function mergeBy(lists, key = 'k') {
  const m = new Map();
  for (const l of lists) for (const r of l || []) {
    const o = m.get(r[key]) || { ...r, t: 0, n: 0, nights: 0 };
    o.t += r.t || 0; o.n += r.n || 0; o.nights += r.nights || 0;
    if (r.oldest && (!o.oldest || r.oldest < o.oldest)) o.oldest = r.oldest;
    m.set(r[key], o);
  }
  return [...m.values()].sort((a, b) => b.t - a.t);
}
const barList = (rows, { total, color, sub, fmtV = fmt } = {}) => {
  const max = Math.max(1, ...rows.map((r) => r.t));
  return `<ul class="blist">${rows.map((r) => `<li><div class="bl-top"><span class="bl-k">${color ? `<i style="background:${color(r)}"></i>` : ''}${esc(r.k)}</span>
    <span class="bl-v">${fmtV(r.t)}${total ? ` <small>${pct(r.t, total)}%</small>` : ''}</span></div>
    <div class="bl-bar"><span style="width:${(r.t / max) * 100}%;${color ? `background:${color(r)}` : ''}"></span></div>${sub ? `<small class="bl-sub">${sub(r)}</small>` : ''}</li>`).join('')}</ul>`;
};
async function viewFinanzas() {
  const today = hnDate();
  const curM = today.slice(0, 7);
  let month = LS.get('ch-fin-month', curM);
  if (month > curM) month = curM;
  const hsel = LS.get('ch-fin-hotel', 'all');
  const from = `${month}-01`;
  const full = `${month}-${String(lastDay(month)).padStart(2, '0')}`;
  const to = month === curM ? today : full;
  const days = +to.slice(8, 10);
  // Se compara con los mismos días del mes anterior
  const pm = shiftMonth(month, -1);
  const pto = `${pm}-${String(Math.min(days, lastDay(pm))).padStart(2, '0')}`;
  const f = await api('GET', `/api/finance/compare?from=${from}&to=${to}&pfrom=${pm}-01&pto=${pto}`);
  const allH = f.hotels.map((h, i) => ({ ...h, color: HOTEL_COLOR[i % HOTEL_COLOR.length] }));
  const H = hsel === 'all' ? allH : allH.filter((h) => h.id === hsel);
  const sum = (k) => H.reduce((a, h) => a + (h[k] || 0), 0);
  const total = sum('total'), prev = sum('prev_total');
  const dlt = prev ? Math.round(((total - prev) / prev) * 100) : null;
  const rooms = sum('rooms');
  const occN = sum('occupied_nights');
  const occ = pct(occN, rooms * days);
  const soldLodging = H.reduce((a, h) => a + (h.avg_night || 0) * (h.sold_nights || 0), 0);
  const soldN = sum('sold_nights');
  const adr = soldN ? soldLodging / soldN : 0;
  const revpar = rooms ? soldLodging / (rooms * days) : 0;
  const pending = sum('pending_balance');
  const soldAll = sum('sold_all');
  const byPay = mergeBy(H.map((h) => h.by_pay));
  const payTotal = byPay.reduce((a, r) => a + r.t, 0);
  const byType = mergeBy(H.map((h) => h.by_type));
  const byCompany = mergeBy(H.map((h) => h.by_company));
  const recv = mergeBy(H.map((h) => h.receivables));
  const top = mergeBy(H.map((h) => h.top_clients)).slice(0, 8);
  const byUser = mergeBy(H.map((h) => h.by_user));
  const taxes = H.reduce((a, h) => (h.taxes ? { base: a.base + h.taxes.base, isv: a.isv + h.taxes.isv, tourism: a.tourism + h.taxes.tourism } : a), { base: 0, isv: 0, tourism: 0 });
  const kinds = mergeBy(H.map((h) => h.by_kind));
  const hourly = sum('hourly_stays');
  const comm = sum('commissions');
  const pp = H.reduce((a, h) => ({ usd: a.usd + (h.paypal?.usd || 0), l: a.l + (h.paypal?.lempiras || 0) }), { usd: 0, l: 0 });
  // Serie diaria del mes completo (los días que faltan quedan vacíos)
  const dates = []; for (let d = from; d <= full; d = addDays(d, 1)) dates.push(d);
  const dayVal = (h, d) => h.by_day.find((r) => r.d === d)?.t || 0;
  const dayOcc = (h, d) => h.occupancy_by_day?.find((r) => r.d === d)?.rooms || 0;
  const series = dates.map((d) => ({ d, future: d > to, per: H.map((h) => ({ h, t: dayVal(h, d), occ: dayOcc(h, d) })) }));
  series.forEach((s) => { s.t = s.per.reduce((a, p) => a + p.t, 0); s.occ = s.per.reduce((a, p) => a + p.occ, 0); s.occPct = pct(s.occ, rooms); });
  const best = series.filter((s) => !s.future).reduce((a, s) => (s.t > (a?.t || 0) ? s : a), null);
  const wk = WEEKDAYS.map((k, i) => { const ss = series.filter((s) => !s.future && parseD(s.d).getUTCDay() === i); return { k, t: ss.length ? ss.reduce((a, s) => a + s.t, 0) / ss.length : 0, n: ss.length, occ: ss.length ? ss.reduce((a, s) => a + s.occPct, 0) / ss.length : 0 }; });
  const wkOrder = [1, 2, 3, 4, 5, 6, 0].map((i) => wk[i]);
  if (finState.day && (finState.day < from || finState.day > full)) finState.day = null;
  const kpi = (label, value, sub = '') => `<div class="kpi"><span>${label}</span><b>${value}</b>${sub ? `<small>${sub}</small>` : ''}</div>`;
  const dpill = dlt === null ? '' : `<span class="pill ${dlt >= 0 ? 'up' : 'down'}">${dlt >= 0 ? '▲' : '▼'} ${Math.abs(dlt)}%</span>`;
  const monthTxt = monthName(month).replace(/^./, (c) => c.toUpperCase());
  const partial = month === curM && to !== full;

  app.innerHTML = header({ global: true, view: '#/finanzas', title: 'Gerencia' }) + `
    <div class="fin-top">
      <div class="mnav"><button class="icon-btn" id="mprev" aria-label="Mes anterior">‹</button><b>${monthTxt}</b><button class="icon-btn" id="mnext" aria-label="Mes siguiente" ${month >= curM ? 'disabled' : ''}>›</button></div>
      <div class="seg" role="group" aria-label="Hotel"><button data-fh="all" aria-pressed="${hsel === 'all'}">Todos</button>${allH.map((h) => `<button data-fh="${h.id}" aria-pressed="${hsel === h.id}">${esc(h.name.replace('Hostal ', ''))}</button>`).join('')}</div>
    </div>

    <section class="panel fin-hero">
      <span class="eyebrow">Ingresos cobrados${partial ? ` · al ${parseD(to).getUTCDate()} de ${MONTHS_LONG[+month.slice(5) - 1]}` : ''}</span>
      <div class="fh-row"><b class="big">${fmt(total)}</b>${dpill}</div>
      <p class="hint">${prev ? `${fmt(prev)} en los mismos días de ${monthName(pm)}` : `Sin datos de ${monthName(pm)} para comparar`}</p>
      ${hsel === 'all' && allH.length > 1 ? `<div class="share">${allH.map((h) => `<span style="flex:${Math.max(h.total, 0.0001)};background:${h.color}" title="${esc(h.name)}"></span>`).join('')}</div>
        <div class="legend">${allH.map((h) => `<span style="--c:${h.color}">${esc(h.name.replace('Hostal ', ''))} <b>${fmt(h.total)}</b> · ${h.share_pct}%</span>`).join('')}</div>` : ''}
    </section>

    <div class="kgrid">
      ${kpi('Ocupación', `${occ}%`, `${occN} de ${rooms * days} noches-habitación`)}
      ${kpi('Tarifa promedio', adr ? fmt(Math.round(adr)) : '–', `${soldN} noche${soldN === 1 ? '' : 's'} vendida${soldN === 1 ? '' : 's'}`)}
      ${kpi('Ingreso por habitación', fmt(Math.round(revpar)), 'por noche disponible (RevPAR)')}
      ${kpi('Promedio diario', fmt(Math.round(total / days)), `${days} día${days === 1 ? '' : 's'}`)}
      ${kpi('Vendido en el mes', fmt(soldAll), 'cobrado + a crédito')}
      ${kpi('Por cobrar hoy', fmt(pending), `<a href="#fin-recv">ver detalle</a>`)}
    </div>

    <section class="panel">
      <div class="sec-head"><h2>Día a día</h2>
        <div class="seg mini-seg" role="group"><button data-fm="ingresos" aria-pressed="${finState.metric === 'ingresos'}">Ingresos</button><button data-fm="ocupacion" aria-pressed="${finState.metric === 'ocupacion'}">Ocupación</button></div></div>
      <div class="fchart" id="fchart" style="--n:${series.length}"></div>
      <div class="fday" id="fday"></div>
    </section>

    <section class="fgrid">
      <article class="panel"><h2>Formas de pago</h2>${byPay.length ? barList(byPay, { total: payTotal, color: (r) => PAY_COLOR[r.k] || 'var(--faint)', sub: (r) => `${r.n} cobro${r.n === 1 ? '' : 's'}` }) : '<p class="empty">Sin cobros.</p>'}</article>
      <article class="panel"><h2>Tipo de habitación</h2>${byType.length ? barList(byType, { total: byType.reduce((a, r) => a + r.t, 0), sub: (r) => `${r.nights} noche${r.nights === 1 ? '' : 's'} · promedio ${fmt(Math.round(r.t / Math.max(1, r.nights)))}` }) : '<p class="empty">Sin noches vendidas.</p>'}
        ${hourly ? `<p class="hint">Además, ${hourly} estadía${hourly === 1 ? '' : 's'} por hora${kinds.find((k) => k.k === 'hora') ? ` · ${fmt(kinds.find((k) => k.k === 'hora').t)} cobrados` : ''}.</p>` : ''}</article>
      <article class="panel"><h2>Día de la semana</h2><p class="hint" style="margin-top:-6px">Promedio por día${finState.metric === 'ocupacion' ? ' (ocupación)' : ''}</p>
        <div class="wk">${(() => { const mx = Math.max(1, ...wkOrder.map((w) => (finState.metric === 'ocupacion' ? w.occ : w.t))); return wkOrder.map((w) => { const v = finState.metric === 'ocupacion' ? w.occ : w.t; return `<div class="wk-c"><span class="wk-v">${finState.metric === 'ocupacion' ? Math.round(v) + '%' : (v >= 1000 ? (v / 1000).toFixed(1) + 'k' : Math.round(v))}</span><div class="wk-b"><span style="height:${(v / mx) * 100}%"></span></div><span class="wk-k">${w.k}</span></div>`; }).join(''); })()}</div></article>
      <article class="panel"><h2>Mejores clientes</h2>${top.length ? barList(top, { sub: (r) => `${r.co ? 'Empresa · ' : ''}${r.nights ? `${r.nights} noche${r.nights === 1 ? '' : 's'}` : `${r.n} cobro${r.n === 1 ? '' : 's'}`}` }) : '<p class="empty">Sin datos.</p>'}</article>
    </section>

    <section class="panel" id="fin-recv">
      <div class="sec-head"><h2>Cuentas por cobrar</h2><b>${fmt(pending)}</b></div>
      ${recv.length ? `<ul class="list">${recv.map((r) => { const dd = Math.round((parseD(today) - parseD(r.oldest)) / 86400000); return `<li><div class="d"><b>${esc(r.k)}</b><small>${r.n} cargo${r.n === 1 ? '' : 's'} · el más viejo del ${hnShort(parseD(r.oldest))} (${dd} día${dd === 1 ? '' : 's'})</small></div>
        <span class="m"><b>${fmt(r.t)}</b>${dd > 30 ? ' <span class="tag t-bad">+30 días</span>' : dd > 15 ? ' <span class="tag t-warn">+15 días</span>' : ''}</span></li>`; }).join('')}</ul>` : '<p class="empty">Nadie debe nada. 🎉</p>'}
      ${byCompany.length ? `<details><summary>Vendido a empresas este mes</summary>${barList(byCompany, { sub: (r) => `${r.nights} noche${r.nights === 1 ? '' : 's'}` })}</details>` : ''}
    </section>

    <section class="panel">
      <h2>Impuestos y otros</h2>
      <ul class="list kv">
        ${taxes.base ? `<li><div class="d">Venta sin impuestos</div><span class="m">${fmt(Math.round(taxes.base))}</span></li>
        <li><div class="d">ISV (15%)</div><span class="m">${fmt(Math.round(taxes.isv))}</span></li>
        <li><div class="d">Impuesto de turismo (4%)</div><span class="m">${fmt(Math.round(taxes.tourism))}</span></li>` : ''}
        ${pp.l ? `<li><div class="d">PayPal<small>${pp.usd ? `$${pp.usd.toFixed(2)}` : ''}</small></div><span class="m">${fmt(pp.l)}</span></li>` : ''}
        ${comm ? `<li><div class="d">Comisiones generadas<small><a href="#/comisiones">ver comisiones</a></small></div><span class="m">${fmt(comm)}</span></li>` : ''}
        ${kinds.find((k) => k.k === 'abono') ? `<li><div class="d">Cobros de cuentas pendientes<small>incluidos en los ingresos</small></div><span class="m">${fmt(kinds.find((k) => k.k === 'abono').t)}</span></li>` : ''}
      </ul>
      ${byUser.length ? `<details><summary>Por quién registró</summary>${barList(byUser, { sub: (r) => `${r.n} cobro${r.n === 1 ? '' : 's'}` })}</details>` : ''}
    </section>

    ${hsel === 'all' && allH.length > 1 ? `<section class="panel"><h2>Comparación de hoteles</h2>
      <div class="cmp-table" style="--cols:${allH.length}"><div class="ct-h"><span></span>${allH.map((h) => `<span><i class="hdot" style="background:${h.color}"></i>${esc(h.name.replace('Hostal ', ''))}</span>`).join('')}</div>
      ${[['Ingresos', (h) => fmt(h.total)], ['vs. mes anterior', (h) => (h.delta_pct === null ? '–' : `${h.delta_pct >= 0 ? '+' : ''}${h.delta_pct}%`)], ['Ocupación', (h) => `${h.occupancy_pct_real}%`], ['Tarifa prom.', (h) => (h.avg_night ? fmt(Math.round(h.avg_night)) : '–')], ['Noches vendidas', (h) => h.sold_nights || 0], ['Por cobrar', (h) => fmt(h.pending_balance)]]
        .map(([l, fn]) => `<div class="ct-r"><span>${l}</span>${allH.map((h) => `<b>${fn(h)}</b>`).join('')}</div>`).join('')}</div></section>` : ''}

    <div class="row fin-foot"><button class="btn ghost" id="csv">Descargar el mes (CSV)</button><a class="btn ghost" href="#/comisiones">Comisiones</a>${H.length === 1 ? `<a class="btn ghost" href="#/hotel/${H[0].id}/contabilidad">Movimientos</a>` : ''}</div>
    <p class="hint">Ingresos = dinero recibido (lo pendiente cuenta el día que se paga). Ocupación = habitaciones ocupadas cada noche sobre las disponibles. Tarifa promedio y RevPAR usan lo vendido por noche. Montos anulados no cuentan.</p>`;

  const drawChart = () => {
    const occM = finState.metric === 'ocupacion';
    const mx = occM ? 100 : Math.max(1, ...series.map((s) => s.t));
    $('fchart').innerHTML = series.map((s, i) => {
      const day = +s.d.slice(8, 10);
      const show = day === 1 || day % 5 === 0 || s.d === today;
      const bars = occM
        ? `<span style="height:${s.occPct}%;background:var(--accent)"></span>`
        : s.per.map((p) => `<span style="height:${(p.t / mx) * 100}%;background:${p.h.color}"></span>`).join('');
      return `<button class="fc ${s.future ? 'fut' : ''} ${finState.day === s.d ? 'sel' : ''} ${s.d === today ? 'now' : ''}" data-fd="${s.d}" ${s.future ? 'disabled' : ''} aria-label="${s.d}">
        <div class="fc-bars ${occM ? '' : 'stack'}">${bars}</div><span class="fc-l">${show ? day : ''}</span></button>`;
    }).join('');
    $('fchart').querySelectorAll('[data-fd]').forEach((b) => { b.onclick = () => { finState.day = finState.day === b.dataset.fd ? null : b.dataset.fd; drawChart(); }; });
    const s = series.find((x) => x.d === finState.day);
    $('fday').innerHTML = s ? `<div class="fday-in"><div><b>${WEEKDAYS[parseD(s.d).getUTCDay()]} ${parseD(s.d).getUTCDate()} de ${MONTHS_LONG[parseD(s.d).getUTCMonth()]}</b>
        <small>${s.occ} de ${rooms} habitaciones ocupadas (${s.occPct}%)</small></div><b class="fday-t">${fmt(s.t)}</b></div>
        ${s.per.length > 1 ? `<div class="legend">${s.per.map((p) => `<span style="--c:${p.h.color}">${esc(p.h.name.replace('Hostal ', ''))} ${fmt(p.t)} · ${p.occ} hab.</span>`).join('')}</div>` : ''}`
      : `<p class="hint">${best ? `Mejor día: <b>${parseD(best.d).getUTCDate()} de ${MONTHS_LONG[parseD(best.d).getUTCMonth()]}</b> con ${fmt(best.t)}. ` : ''}Toca una barra para ver el detalle del día.</p>`;
  };
  drawChart();
  app.querySelectorAll('[data-fm]').forEach((b) => { b.onclick = () => { finState.metric = b.dataset.fm; app.querySelectorAll('[data-fm]').forEach((x) => x.setAttribute('aria-pressed', x === b)); render(); }; });
  app.querySelectorAll('[data-fh]').forEach((b) => { b.onclick = () => { LS.set('ch-fin-hotel', b.dataset.fh); render(); }; });
  $('mprev').onclick = () => { LS.set('ch-fin-month', shiftMonth(month, -1)); finState.day = null; render(); };
  $('mnext').onclick = () => { if (month < curM) { LS.set('ch-fin-month', shiftMonth(month, 1)); finState.day = null; render(); } };
  $('csv').onclick = () => {
    const rows = [['Fecha', ...H.map((h) => `Ingresos ${h.name}`), 'Ingresos total', ...H.map((h) => `Habitaciones ocupadas ${h.name}`), 'Ocupación %']];
    series.filter((s) => !s.future).forEach((s) => rows.push([s.d, ...s.per.map((p) => p.t), s.t, ...s.per.map((p) => p.occ), s.occPct]));
    rows.push([]); rows.push(['Forma de pago', 'Monto', 'Cobros']); byPay.forEach((r) => rows.push([r.k, r.t, r.n]));
    rows.push([]); rows.push(['Por cobrar', 'Monto', 'Cargos', 'Desde']); recv.forEach((r) => rows.push([r.k, r.t, r.n, r.oldest]));
    const csv = '﻿' + rows.map((r) => r.map((c) => `"${String(c ?? '').replace(/"/g, '""')}"`).join(',')).join('\n');
    const a = document.createElement('a'); a.href = URL.createObjectURL(new Blob([csv], { type: 'text/csv;charset=utf-8' })); a.download = `finanzas-${month}${hsel === 'all' ? '' : '-' + hsel}.csv`; document.body.appendChild(a); a.click(); a.remove();
  };
}

// ================= RECEPCIÓN =================
async function viewRecepcion(h) {
  const today = hnDate();
  const [rooms, sales, pending] = await Promise.all([
    api('GET', `/api/hotels/${h.id}/rooms`),
    api('GET', `/api/hotels/${h.id}/sales?from=${today}&to=${today}`),
    api('GET', `/api/hotels/${h.id}/pending`),
  ]);
  const po = await api('GET', `/api/hotels/${h.id}/po-reservations`).catch(() => ({ reservations: [], stays: [] }));
  const cnt = { libre: 0, ocupada: 0, por_limpiar: 0, limpiando: 0, bloqueada: 0 };
  rooms.forEach((r) => cnt[r.status]++);
  const live = sales.filter((s) => !s.voided_at && s.pay !== 'Pendiente');
  const total = live.reduce((a, s) => a + s.amount, 0);
  const byPay = {}; live.forEach((s) => { byPay[s.pay] = (byPay[s.pay] || 0) + s.amount; });
  const now = Date.now();

  app.innerHTML = header({ hotel: h, view: 'recepcion' }) + `
    <div class="tiles status">
      ${['libre', 'ocupada', 'por_limpiar', 'limpiando', 'bloqueada'].map((k) => `<div class="tile s-${k}"><b>${cnt[k]}</b><span>${statusLabel[k]}</span></div>`).join('')}
    </div>
    ${poPanel(h, po)}
    <section>
      <div class="sec-head"><h2>Habitaciones</h2><span class="hint">Salida automática a las ${esc(h.checkout_time)}</span></div>
      <div class="board">${rooms.map((r) => {
        let due = '';
        if (r.status === 'ocupada') {
          const late = r.due_out_at <= now;
          if (r.kind === 'hora') due = `<span class="due ${late ? 'late' : ''}">${late ? 'Tiempo vencido' : 'Hasta ' + hnTime(r.due_out_at)}</span>`;
          else if (hnDate(r.due_out_at) === today) due = `<span class="due">Sale hoy ${hnTime(r.due_out_at)}</span>`;
          else due = `<span class="due" style="color:var(--muted)">Sale ${hnShort(r.due_out_at)}</span>`;
        }
        if (r.status === 'limpiando' && r.cleaning_by) due = `<span class="who">${esc(r.cleaning_by)}</span>`;
        return `<button class="key k-${r.status}" data-room="${r.id}" aria-label="Habitación ${esc(r.number)}, ${statusLabel[r.status]}">
          ${r.open_issues ? '<span class="issue" title="Problema reportado"></span>' : ''}
          <span class="num">${esc(r.number)}</span><span class="tag t-${r.status}">${statusLabel[r.status]}</span>
          ${r.status === 'ocupada' ? `<span class="who">${esc(r.guest)}</span>` : ''}${due}
          ${r.pending_balance > 0 ? `<span class="owe">Debe ${fmt(r.pending_balance)}</span>` : ''}
        </button>`;
      }).join('')}</div>
    </section>
    ${pendingPanel(pending)}
    <section class="panel">
      <div class="sec-head"><h2>Caja de hoy</h2><b style="font-family:var(--display);font-size:24px">${fmt(total)}</b></div>
      <p class="hint" style="margin-top:-6px">Dinero recibido hoy. Lo que quedó pendiente no suma hasta que se pague.</p>
      <div class="alerts">${Object.entries(byPay).map(([k, v]) => `<span class="tag t-info">${esc(k)} ${fmt(v)}</span>`).join('')}</div>
      <ul class="list">${sales.length ? sales.map((s) => saleRow(s, true)).join('') : '<li class="empty" style="display:block">Sin cobros hoy. Cada entrada o ingreso que registres aparece aquí.</li>'}</ul>
      <button class="btn ghost" id="extra">+ Registrar otro ingreso</button>
    </section>`;

  app.querySelectorAll('[data-room]').forEach((b) => { b.onclick = () => roomSheet(h, rooms.find((r) => r.id === +b.dataset.room)); });
  $('extra').onclick = () => extraSheet(h);
  bindPo(h, po, rooms);
  bindVoid(h);
  bindPending(h, pending);
  bindProofs();
  autoRefresh();
}

// ---------------- Reservas por orden de compra ----------------
function poPanel(h, po) {
  const open = po.reservations.flatMap((r) => r.rooms.filter((x) => !x.stay_id).map((x) => ({ ...x, res: r })));
  const conf = po.stays.filter((x) => x.needs_confirm);
  const owner = has(h.id, 'contabilidad');
  if (!open.length && !conf.length && !owner) return '';
  return `<section class="panel po-panel">
    <div class="sec-head"><h2>Órdenes de compra</h2>${owner ? '<button class="btn ghost sm" id="poNew">+ Nueva orden</button>' : ''}</div>
    ${open.length ? `<p class="hint" style="margin-top:-6px">Habitaciones reservadas por empresas. Cuando lleguen, elige en qué habitación van: las noches y la factura se llevan solas.</p>
    <ul class="list">${open.map((x) => `<li class="po-slot">
      <div><b>${esc(x.guests || 'Huéspedes de ' + x.res.company)}</b>
        <p class="hint">${esc(x.res.company)} · OC ${esc(x.res.po)} · ${esc(x.room_type || 'Habitación')} · ${x.nights} noche${x.nights === 1 ? '' : 's'}${x.res.unit ? ' · ' + esc(x.res.unit) : ''}</p></div>
      <button class="btn" data-poslot="${x.id}">Asignar habitación</button>
      ${owner ? `<button class="icon-btn" data-podel="${x.res.id}" aria-label="Quitar la orden ${esc(x.res.po)}" title="Quitar orden">✕</button>` : ''}</li>`).join('')}</ul>` : (owner && !conf.length ? '<p class="hint">No hay órdenes por asignar.</p>' : '')}
    ${conf.length ? `<h3 style="margin:14px 0 6px">Confirma que siguen hospedados</h3>
    <ul class="list">${conf.map((x) => `<li class="po-slot">
      <span class="num">${esc(x.room)}</span>
      <div><b>${esc(x.guest)}</b><p class="hint">${esc(x.company || '')} · OC ${esc(x.po)} · sale ${hnShort(x.due_out_at)}</p></div>
      <button class="btn" data-pook="${x.stay_id}">Siguen aquí</button>
      <button class="btn ghost" data-poout="${x.room_id}">Ya salieron</button></li>`).join('')}</ul>` : ''}
  </section>`;
}

function bindPo(h, po, rooms) {
  const slots = po.reservations.flatMap((r) => r.rooms.map((x) => ({ ...x, res: r })));
  app.querySelectorAll('[data-poslot]').forEach((b) => { b.onclick = () => poAssignSheet(h, slots.find((x) => x.id === +b.dataset.poslot), rooms); });
  app.querySelectorAll('[data-pook]').forEach((b) => { b.onclick = async () => { b.disabled = true; try { await api('POST', `/api/stays/${b.dataset.pook}/confirm`, {}); toast('Confirmado'); } catch (e) { toast(e.message); } render(); }; });
  app.querySelectorAll('[data-poout]').forEach((b) => { b.onclick = () => roomSheet(h, rooms.find((r) => r.id === +b.dataset.poout)); });
  app.querySelectorAll('[data-podel]').forEach((b) => { b.onclick = async () => { if (!confirm('¿Quitar esta orden de compra de la lista? Las habitaciones ya asignadas no cambian.')) return; try { await api('DELETE', `/api/po-reservations/${b.dataset.podel}`); toast('Orden quitada'); } catch (e) { toast(e.message); } render(); }; });
  if ($('poNew')) $('poNew').onclick = () => poNewSheet(h);
}

function poAssignSheet(h, x, rooms) {
  const free = rooms.filter((r) => r.status === 'libre');
  sheet(`<h3>Asignar habitación</h3>
    <p class="hint">${esc(x.res.company)} · OC ${esc(x.res.po)} · ${esc(x.room_type || 'Habitación')} · <b>${x.nights} noche${x.nights === 1 ? '' : 's'}</b> · sale ${hnDay(parseD(addDays(hnDate(), x.nights)))}, ${esc(h.checkout_time)}</p>
    ${free.length ? `<label>Habitación<div class="board mini">${free.map((r) => `<button type="button" class="key k-libre" data-pick="${r.id}" aria-pressed="false"><span class="num">${esc(r.number)}</span></button>`).join('')}</div></label>` : '<p class="warn">No hay habitaciones libres ahora.</p>'}
    <label>Huéspedes<input id="po-g" value="${esc(x.guests || '')}" placeholder="Nombre de los huéspedes" autocomplete="off"></label>
    ${x.guests ? '' : `<p class="hint">La orden no trae nombres: escribe el de quien llega (dice que viene de ${esc(x.res.company)}).</p>`}
    <div class="row"><button class="btn ghost" id="c">Cancelar</button><button class="btn" id="ok" disabled>Registrar entrada</button></div>`, () => {
    let pick = null;
    $('c').onclick = closeSheet;
    document.querySelectorAll('[data-pick]').forEach((b) => { b.onclick = () => { pick = +b.dataset.pick; document.querySelectorAll('[data-pick]').forEach((y) => y.setAttribute('aria-pressed', y === b)); $('ok').disabled = false; }; });
    $('ok').onclick = (e) => act(e.target, async () => {
      const guest = $('po-g').value.trim();
      if (!guest) throw new Error('Escribe el nombre de los huéspedes.');
      const res = await api('POST', `/api/po-rooms/${x.id}/assign`, { room_id: pick, guest });
      const r = rooms.find((y) => y.id === pick);
      if (h.guest_docs) await afterCheckinDocs(h, r, res.stay_id, guest);
      return res;
    }, 'Entrada registrada');
  });
}

function poNewSheet(h) {
  const types = roomTypes(h);
  const companies = h.companies || [];
  const line = () => `<div class="row po-line"><select class="po-t">${types.map((t) => `<option>${esc(t)}</option>`).join('')}</select><input class="po-n" type="number" min="1" value="1" style="max-width:80px" aria-label="Noches"><input class="po-gs" placeholder="Huéspedes (opcional)"></div>`;
  sheet(`<h3>Nueva orden de compra</h3>
    <label>Empresa<input id="po-co" list="po-cos" value="${esc(companies[0] || '')}"><datalist id="po-cos">${companies.map((c) => `<option value="${esc(c)}">`).join('')}</datalist></label>
    <label>N.º de orden<input id="po-no" inputmode="numeric"></label>
    <label>Unidad / observación<input id="po-u" placeholder="Ej. Operaciones China Wok"></label>
    <p class="hint">Una línea por habitación: tipo, noches y huéspedes.</p>
    <div id="po-lines">${line()}</div>
    <button class="btn ghost" id="po-add">+ Otra habitación</button>
    <div class="row"><button class="btn ghost" id="c">Cancelar</button><button class="btn" id="ok">Guardar orden</button></div>`, () => {
    $('c').onclick = closeSheet;
    $('po-add').onclick = () => $('po-lines').insertAdjacentHTML('beforeend', line());
    $('ok').onclick = (e) => act(e.target, () => api('POST', `/api/hotels/${h.id}/po-reservations`, {
      company: $('po-co').value.trim(), po: $('po-no').value.trim(), unit: $('po-u').value.trim(),
      rooms: [...document.querySelectorAll('.po-line')].map((l) => ({ room_type: l.querySelector('.po-t').value, nights: +l.querySelector('.po-n').value, guests: l.querySelector('.po-gs').value.trim() })),
    }), 'Orden guardada');
  });
}

// ---------------- Pagos pendientes ----------------
function pendingPanel(list) {
  if (!list.length) return '';
  const total = list.reduce((a, p) => a + p.balance, 0);
  return `<section class="panel pend-panel">
    <div class="sec-head"><h2>Pagos pendientes</h2><b class="owe-total">${fmt(total)}</b></div>
    <ul class="list">${list.map((p) => {
      const pct = p.nights ? (p.paid_nights / p.nights) * 100 : (p.paid_amount / p.amount) * 100;
      return `<li class="pend-item"><div class="d"><b>${esc(p.concept.replace(/^Hab\. /, 'Hab. '))}</b>
        <small>${p.nights ? `${p.paid_nights} de ${p.nights} noches pagadas · ` : ''}desde ${hnShort(p.ts)}${p.days ? ` · hace ${p.days} día${p.days > 1 ? 's' : ''}` : ''}</small>
        <div class="progress"><span style="width:${pct}%"></span></div></div>
        <span class="m">${fmt(p.balance)}</span>
        <button class="mini primary" data-pay="${p.id}">Registrar pago</button></li>`;
    }).join('')}</ul>
  </section>`;
}
function bindPending(h, list) {
  app.querySelectorAll('[data-pay]').forEach((b) => { b.onclick = () => paySheet(h, list.find((p) => p.id === +b.dataset.pay)); });
}
function bindProofs(root = app) {
  root.querySelectorAll('[data-proof]').forEach((b) => {
    b.onclick = async () => {
      try {
        const res = await api('GET', `/api/sales/${b.dataset.proof}/proof`, undefined, { raw: true });
        const url = URL.createObjectURL(await res.blob());
        sheet(`<h3>Comprobante</h3><img class="photo" style="max-height:70vh" src="${url}" alt="Comprobante de pago"><button class="btn ghost" id="c">Cerrar</button>`, () => { $('c').onclick = closeSheet; });
      } catch (e) { toast(e.message); }
    };
  });
}
function paySheet(h, p) {
  const byNight = p.nights > 0;
  const per = byNight ? p.amount / p.nights : 0;
  const methods = me.pay_now || ['Efectivo', 'Tarjeta', 'Transferencia'];
  sheet(`<h3>Registrar pago</h3>
    <p><b>${esc(p.concept)}</b></p>
    <div class="kpis">
      <div><span>Total</span><b>${fmt(p.amount)}</b></div>
      <div><span>Saldo</span><b>${fmt(p.balance)}</b></div>
      ${byNight ? `<div><span>Noches pagadas</span><b>${p.paid_nights} de ${p.nights}</b></div><div><span>Precio por noche</span><b>${fmt(Math.round(per))}</b></div>` : ''}
    </div>
    ${p.payments.length ? `<details><summary>Pagos anteriores (${p.payments.length})</summary><ul class="list">${p.payments.map((x) => `<li><div class="d">${hnShort(x.ts)} · ${esc(x.pay)}${x.paid_nights ? ` · ${x.paid_nights} noche${x.paid_nights > 1 ? 's' : ''}` : ''}<small>${esc(x.by_name || '')}</small></div><span class="m">${fmt(x.amount)}</span>${x.has_proof ? `<button class="mini" data-proof="${x.id}">Comprobante</button>` : '<span></span>'}</li>`).join('')}</ul></details>` : ''}
    ${byNight ? `<label>¿Cuántas noches está pagando?
      <div class="stepper"><button type="button" id="nm" aria-label="Menos">−</button><input id="f-n" type="number" inputmode="numeric" min="1" max="${p.nights_left}" value="${p.nights_left}"><button type="button" id="np" aria-label="Más">+</button></div></label>` : ''}
    <label>Monto recibido (L)<input id="f-a" type="number" inputmode="decimal" step="any" min="0" value="${p.balance}"></label>
    <label>¿Cómo pagó?<select id="f-m">${methods.map((m) => `<option ${m === 'Transferencia' ? 'selected' : ''}>${m}</option>`).join('')}</select></label>
    <label id="phL">Foto del comprobante <span id="phReq">(obligatoria para transferencia)</span>
      <input id="f-ph" type="file" accept="image/*"></label>
    <img id="prev" class="photo" alt="" hidden>
    <div class="calc" id="calc"></div><div class="err" id="err"></div>
    ${p.stay_id ? '<button class="btn ghost" id="fixr">Corregir la reserva (fechas, noches o precio)</button>' : ''}
    <div class="row"><button class="btn ghost" id="c">Cancelar</button><button class="btn" id="ok">Registrar pago</button></div>`, () => {
    bindProofs($('sheetHost'));
    if ($('fixr')) $('fixr').onclick = () => editStayById(h, p.stay_id, () => paySheet(h, p));
    const moreHint = `Esta cuenta solo tiene <b>${p.nights_left} noche${p.nights_left === 1 ? '' : 's'}</b> por pagar (${fmt(p.balance)}). Si el huésped se quedó más noches, primero agrégalas en la habitación con <b>Extender</b> o <b>Editar estadía</b>, y luego registra el pago.`;
    let warn = '';
    const showCalc = () => {
      const a = +$('f-a').value || 0;
      const rest = Math.max(0, p.balance - a);
      const nLeft = byNight ? p.nights_left - Math.min(p.nights_left, +$('f-n').value || 0) : 0;
      $('calc').innerHTML = (a > p.balance + 0.009
        ? `<span class="err-inline">El monto (${fmt(a)}) es mayor que lo que debe (${fmt(p.balance)}).</span> ${byNight ? moreHint : 'Revisa el monto.'}`
        : rest <= 0.009 ? '<b>Queda saldado.</b>' : `Quedará un saldo de <b>${fmt(rest)}</b>${byNight ? ` (${nLeft} noche${nLeft === 1 ? '' : 's'} por pagar)` : ''}.`)
        + (warn ? `<br>${warn}` : '');
      if (byNight) { const n = +$('f-n').value || 1; $('nm').classList.toggle('off', n <= 1); $('np').classList.toggle('off', n >= p.nights_left); }
    };
    const upd = () => {
      if (byNight) {
        const typed = Math.floor(+$('f-n').value || 1);
        const n = Math.min(p.nights_left, Math.max(1, typed));
        if (typed > p.nights_left) { $('f-n').value = n; warn = moreHint; }
        $('f-a').value = n === p.nights_left ? p.balance : Math.round(per * n * 100) / 100;
      }
      showCalc();
      $('phReq').textContent = $('f-m').value === 'Transferencia' ? '(obligatoria para transferencia)' : $('f-m').value === 'PayPal' ? '(recomendada: captura del pago de PayPal)' : '(opcional)';
    };
    if (byNight) {
      $('f-n').oninput = () => { warn = ''; upd(); };
      $('nm').onclick = () => { warn = ''; const n = Math.floor(+$('f-n').value || 1); if (n <= 1) { warn = 'Lo mínimo es 1 noche.'; showCalc(); return; } $('f-n').value = n - 1; upd(); };
      $('np').onclick = () => { warn = ''; const n = Math.floor(+$('f-n').value || 0); if (n >= p.nights_left) { warn = moreHint; showCalc(); return; } $('f-n').value = n + 1; upd(); };
    }
    $('f-a').oninput = () => { warn = ''; showCalc(); };
    $('f-m').onchange = upd;
    $('f-ph').onchange = () => { const f = $('f-ph').files[0]; if (f) { $('prev').src = URL.createObjectURL(f); $('prev').hidden = false; } };
    upd();
    $('c').onclick = closeSheet;
    $('ok').onclick = (e) => act(e.target, async () => {
      if ($('f-m').value === 'Transferencia' && !$('f-ph').files[0]) throw new Error('Sube la foto del comprobante de la transferencia.');
      const fd = new FormData();
      fd.append('pay', $('f-m').value);
      fd.append('amount', $('f-a').value);
      if (byNight) fd.append('nights', $('f-n').value);
      const f = $('f-ph').files[0];
      if (f) fd.append('photo', await shrink(f, 2000));
      await api('POST', `/api/sales/${p.id}/payments`, fd);
    }, 'Pago registrado');
  });
}

const usdFmt = (v) => Number(v || 0).toLocaleString('es-HN', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
function saleRow(s, canVoid) {
  const v = !!s.voided_at;
  const pend = s.pay === 'Pendiente';
  const tag = pend ? (s.settled_at ? ' <span class="tag t-ok">Pagado</span>' : ' <span class="tag t-warn">Pendiente</span>') : '';
  const acts = [s.proof_key ? `<button class="mini" data-proof="${s.id}">Comprobante</button>` : '', canVoid && !v && ['Efectivo', 'Tarjeta', 'Transferencia', 'PayPal', 'Orden de compra'].includes(s.pay) ? `<button class="mini" data-repay="${s.id}" data-cur="${esc(s.pay)}">Cambiar pago</button>` : '', canVoid && !v ? `<button class="mini" data-void="${s.id}">Anular</button>` : ''].join('');
  return `<li class="${v ? 'void' : ''} ${pend ? 'is-pend' : ''}"><div class="d">${esc(s.concept)}${tag}<small>${hnTime(s.ts)} · ${esc(s.pay)}${s.usd_amount != null ? ` US$ ${usdFmt(s.usd_amount)} × ${s.fx_rate}${s.fx_status === 0 ? ' (estimada)' : ''}` : ''}${s.po ? ' #' + esc(s.po) : ''}${s.kind === 'abono' && s.paid_nights ? ` · ${s.paid_nights} noche${s.paid_nights > 1 ? 's' : ''}` : ''} · ${esc(s.by_name || '—')}${v ? ` · anulado por ${esc(s.voided_by_name || '')}: ${esc(s.void_reason || '')}` : ''}</small></div>
    <span class="m">${fmt(s.amount)}</span><span class="acts">${acts}</span></li>`;
}
function bindVoid(h) {
  app.querySelectorAll('[data-repay]').forEach((b) => { b.onclick = () => repaySheet(h, b.dataset.repay, b.dataset.cur); });
  app.querySelectorAll('[data-void]').forEach((b) => {
    b.onclick = () => sheet(`<h3>Anular movimiento</h3><p class="hint">Queda tachado en el registro con tu nombre y el motivo. No se borra.</p>
      <label>Motivo<input id="f-r" placeholder="Ej. cobro duplicado"></label><div class="err" id="err"></div>
      <div class="row"><button class="btn ghost" id="c">Cancelar</button><button class="btn warn" id="ok">Anular</button></div>`, () => {
      $('c').onclick = closeSheet;
      $('ok').onclick = (e) => act(e.target, () => api('POST', `/api/sales/${b.dataset.void}/void`, { reason: $('f-r').value }), 'Movimiento anulado');
    });
  });
}

// Tipos de habitación y tarifas (clientes vs. empresas de crédito)
const roomTypes = (h) => [...new Set([...Object.keys(h.rates || {}), ...Object.keys(h.company_rates || {})])];
const isCredit = (h, co) => !!co && (h.companies || []).some((x) => x.toLowerCase() === String(co).trim().toLowerCase());
const typeRate = (h, t, credit) => {
  const v = credit ? h.company_rates?.[t] : h.rates?.[t];
  return Number.isFinite(v) ? v : null;
};

// ---------------- Calendario de estadía ----------------
// Marca los días que se queda el huésped. mode 'end': la entrada es fija y se toca el día de salida.
// mode 'range': se toca el día de entrada y luego el de salida (para reservas de días anteriores).
const MONTH_NAMES = ['Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio', 'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'];
function stayCalendar(el, { start, end, mode = 'end', maxStart = null, maxNights = 120, onChange }) {
  let s = start; let e = end; let picking = 'end';
  let view = s.slice(0, 7);
  const today = hnDate();
  const shiftMonth = (ym, k) => { const [y, m] = ym.split('-').map(Number); const d = new Date(Date.UTC(y, m - 1 + k, 1)); return d.toISOString().slice(0, 7); };
  const nightsOf = (a, b) => Math.round((parseD(b) - parseD(a)) / 86400000);
  const draw = () => {
    const first = `${view}-01`;
    const offset = (parseD(first).getUTCDay() + 6) % 7;
    const days = new Date(Date.UTC(+view.slice(0, 4), +view.slice(5, 7), 0)).getUTCDate();
    const cells = [];
    for (let i = 0; i < offset; i++) cells.push('<span class="cd blank"></span>');
    for (let d = 1; d <= days; d++) {
      const iso = `${view}-${String(d).padStart(2, '0')}`;
      let off = false;
      if (mode === 'end') off = iso <= s || nightsOf(s, iso) > maxNights;
      else off = (iso > s && nightsOf(s, iso) > maxNights) || (iso <= s && maxStart && iso > maxStart);
      const cls = ['cd', iso === s ? 'st' : '', iso === e ? 'en' : '', iso > s && iso < e ? 'in' : '', iso === today ? 'td' : '', off && iso !== s && iso !== e ? 'off' : ''].join(' ');
      const tag = iso === s ? '<i>Entra</i>' : iso === e ? '<i>Sale</i>' : '';
      cells.push(`<button type="button" class="${cls}" data-day="${iso}" ${off && iso !== s && iso !== e ? 'disabled' : ''} aria-label="${hnDay(parseD(iso))}${tag ? ', ' + tag.replace(/<\/?i>/g, '') : ''}">${d}${tag}</button>`);
    }
    const n = nightsOf(s, e);
    el.innerHTML = `<div class="cal">
      <div class="cal-head"><button type="button" class="mini" data-mv="-1" aria-label="Mes anterior">‹</button><b>${MONTH_NAMES[+view.slice(5, 7) - 1]} ${view.slice(0, 4)}</b><button type="button" class="mini" data-mv="1" aria-label="Mes siguiente">›</button></div>
      <div class="cal-grid">${['L', 'M', 'M', 'J', 'V', 'S', 'D'].map((w) => `<span class="cw">${w}</span>`).join('')}${cells.join('')}</div>
      <p class="hint cal-foot">${mode === 'range' && picking === 'end' ? 'Ahora toca el día de salida.' : mode === 'range' ? 'Toca el día de entrada y luego el de salida.' : 'Toca el día en que se va.'} <b>${n} noche${n === 1 ? '' : 's'}</b> · del ${hnShort(parseD(s))} al ${hnShort(parseD(e))}</p>
    </div>`;
  };
  el.addEventListener('click', (ev) => {
    const mv = ev.target.closest('[data-mv]');
    if (mv) { view = shiftMonth(view, +mv.dataset.mv); draw(); return; }
    const b = ev.target.closest('[data-day]');
    if (!b || b.disabled) return;
    const d = b.dataset.day;
    if (mode === 'end') { if (d > s) e = d; }
    else if (picking === 'start' && d > s && maxStart && d > maxStart) { e = d; } // solo cambia la salida
    else if (picking === 'start' || d <= s) {
      if (maxStart && d > maxStart) return;
      s = d; e = addDays(d, 1); picking = 'end';
    } else { e = d; picking = 'start'; }
    draw(); onChange?.(s, e);
  });
  draw();
  return {
    set(ns, ne) { s = ns; e = ne; if (e.slice(0, 7) !== view && s.slice(0, 7) !== view) view = s.slice(0, 7); draw(); },
  };
}

function roomSheet(h, r) {
  const issueBtn = '<button class="btn ghost" id="issue">Reportar un problema</button>' + (h.clean_photos ? (r.status === 'libre' ? '<button class="btn ghost" id="revr">Revisar habitación (fotos)</button>' : '') + '<button class="btn ghost" id="cleanv">Fotos de limpieza y revisiones</button>' : '');
  if (r.status === 'libre') {
    const hourOK = !!h.allow_hourly;
    sheet(`<h3>Entrada · Hab. ${esc(r.number)}</h3>
      ${stayAgainBtn(h, r)}
      <label>Nombre del huésped<input id="f-g" autocomplete="off" placeholder="Escribe para buscar clientes conocidos"></label>
      <div class="sugg" id="f-g-s"></div>
      <label>Teléfono<input id="f-ph" type="tel" inputmode="tel" autocomplete="off" placeholder="Opcional"></label>
      <label>Empresa (si es a crédito o por convenio)<input id="f-co" list="companies" autocomplete="off" placeholder="Opcional">
        <datalist id="companies">${(h.companies || []).map((c) => `<option value="${esc(c)}">`).join('')}</datalist></label>
      ${hourOK ? `<div class="seg" role="group" aria-label="Tipo"><button type="button" id="ty-n" aria-pressed="true">Por noche</button><button type="button" id="ty-h" aria-pressed="false">Por hora</button></div>` : ''}
      <div id="g-n" class="stack">
        ${roomTypes(h).length ? `<div class="seg types" role="group" aria-label="Tipo de habitación">${roomTypes(h).map((t, i) => `<button type="button" data-type="${esc(t)}" aria-pressed="${i === 0}">${esc(t)}<small data-tprice="${esc(t)}"></small></button>`).join('')}</div>` : ''}
        <div class="seg stay" role="group" aria-label="Duración">${[[1, '1 noche'], [2, '2'], [3, '3'], [7, '1 semana'], [30, '1 mes']].map(([n, l]) => `<button type="button" data-nights="${n}" aria-pressed="${n === 1}">${l}</button>`).join('')}</div>
        <label>Noches<input id="f-n" type="number" min="1" max="120" value="1" inputmode="numeric"></label>
        <input id="f-out" type="hidden" value="${addDays(hnDate(), 1)}">
        <p class="hint" style="margin:0">¿Entró otro día y no se registró? Toca en el calendario el día que entró y luego el de salida.</p>
        <div id="cal"></div>
        <label>Precio por noche (L)<input id="f-p" type="number" min="0" step="any" inputmode="decimal" value="${LS.get('ch-rate-' + h.id, '')}"></label>
        <p class="hint" id="rateHint"></p>
        ${h.tax_isv || h.tax_tourism ? `<p class="hint">Precio con ISV ${h.tax_isv}% y Turismo ${h.tax_tourism}% incluidos.</p>` : ''}
      </div>
      <div class="row" id="g-h" hidden><label>Horas<input id="f-h" type="number" min="1" value="${LS.get('ch-hours', 3)}" inputmode="numeric"></label>
        <label>Monto a cobrar (L)<input id="f-hm" type="number" min="0" step="any" inputmode="decimal" value="${LS.get('ch-hamt', '')}"></label></div>
      ${payFields(h)}
      ${h.guest_docs ? idCaptureFields() : ''}
      <div class="calc" id="calc"></div><div class="err" id="err"></div>
      <div class="row"><button class="btn ghost" id="c">Cancelar</button><button class="btn" id="ok">Registrar entrada</button></div>
      ${dirtyBtn(h)}
      ${issueBtn}`, () => {
      bindDirty(h, r);
      if (h.guest_docs) bindIdCapture();
      let hourly = false;
      let roomType = roomTypes(h)[0] || null;
      // Varios días: noches, fecha de salida y atajos se mantienen sincronizados
      const today = hnDate();
      const syncChips = () => $('sheetHost').querySelectorAll('[data-nights]').forEach((b) => b.setAttribute('aria-pressed', String(+b.dataset.nights === +$('f-n').value)));
      // El día de entrada es hoy; si el huésped entró antes y no se registró, se toca ese día en el calendario.
      let startD = today;
      const cal = stayCalendar($('cal'), {
        start: today, end: addDays(today, 1), mode: 'range', maxStart: today, maxNights: 120,
        onChange: (st, en) => { startD = st; const n = Math.round((parseD(en) - parseD(st)) / 86400000); $('f-n').value = n; $('f-out').value = en; syncChips(); upd(); },
      });
      const setNights = (n) => {
        n = Math.min(120, Math.max(1, Math.floor(+n || 1)));
        $('f-n').value = n; $('f-out').value = addDays(startD, n); cal.set(startD, addDays(startD, n)); syncChips(); upd();
      };
      $('sheetHost').querySelectorAll('[data-nights]').forEach((b) => { b.onclick = () => setNights(b.dataset.nights); });
      // Precio según tipo: tarifa de empresa si es empresa de crédito; si no, tarifa de clientes; si no hay, el último usado para ese tipo.
      const applyRate = (fromTypeClick) => {
        const credit = isCredit(h, $('f-co').value);
        const hidePrice = credit && !has(h.id, 'contabilidad'); // recepción no ve precios de empresas
        $('f-p').closest('label').hidden = hidePrice;
        $('sheetHost').querySelectorAll('[data-tprice]').forEach((el) => {
          const v = typeRate(h, el.dataset.tprice, credit);
          el.textContent = v !== null ? fmt(v) : '';
        });
        const v = roomType ? typeRate(h, roomType, credit) : null;
        if (v !== null) $('f-p').value = v;
        else if (fromTypeClick) $('f-p').value = LS.get(`ch-rate-${h.id}-${roomType}`, $('f-p').value);
        const tax = h.tax_isv || h.tax_tourism ? ` Impuestos incluidos (ISV ${h.tax_isv}% y Turismo ${h.tax_tourism}%).` : '';
        $('rateHint').textContent = (hidePrice ? 'Empresa de crédito: el sistema aplica su tarifa.' : credit ? `Tarifa de empresa de crédito.` : (v !== null ? 'Tarifa de clientes.' : 'Cliente: escribe el precio acordado.')) + tax;
        upd();
      };
      $('sheetHost').querySelectorAll('[data-type]').forEach((t) => {
        t.onclick = () => {
          roomType = t.dataset.type;
          $('sheetHost').querySelectorAll('[data-type]').forEach((x) => x.setAttribute('aria-pressed', x === t));
          applyRate(true);
        };
      });
      // Si es empresa de crédito: tarifa de empresa y pago pendiente
      guestPicker(h, 'f-g', 'f-ph', 'f-co');
      $('f-co').oninput = () => applyRate(false);
      $('f-co').onchange = () => {
        if (isCredit(h, $('f-co').value) && $('f-pay').value === 'Efectivo') { $('f-pay').value = 'Pendiente'; $('f-pay').dispatchEvent(new Event('change')); }
        applyRate(false);
      };
      setTimeout(() => applyRate(true), 0);
      const upd = () => {
        if (hourly) {
          const hrs = Math.max(1, +$('f-h').value || 1);
          $('calc').textContent = `Total: ${fmt(+$('f-hm').value || 0)} · Hasta las ${hnTime(Date.now() + hrs * 3600000)} · la salida se registra a mano`;
        } else {
          const n = Math.max(1, +$('f-n').value || 1);
          const hidden = $('f-p').closest('label').hidden;
          const past = typeof startD !== 'undefined' && startD < hnDate();
          $('calc').innerHTML = `${past ? `Entró el <b>${hnDay(parseD(startD))}</b> · ` : ''}${n} noche${n > 1 ? 's' : ''} · sale ${hnDay(parseD(addDays(past ? startD : hnDate(), n)))}, ${h.checkout_time}${hidden ? ' · tarifa de empresa' : ` · <b>Total ${fmt(n * (+$('f-p').value || 0))}</b>`}`;
          if (past && addDays(startD, n) <= hnDate()) $('calc').innerHTML += '<br><b>La salida debe ser después de hoy</b> (el huésped sigue aquí). Para reservas ya terminadas usa Contabilidad.';
        }
      };
      const setType = (x) => { hourly = x; $('g-n').hidden = x; $('g-h').hidden = !x; $('ty-n').setAttribute('aria-pressed', !x); $('ty-h').setAttribute('aria-pressed', x); upd(); };
      if (hourOK) { $('ty-n').onclick = () => setType(false); $('ty-h').onclick = () => setType(true); }
      ['f-p', 'f-h', 'f-hm'].forEach((id) => { $(id).oninput = upd; });
      $('f-n').oninput = () => { const n = Math.floor(+$('f-n').value || 0); if (n >= 1) { const m = Math.min(120, n); $('f-out').value = addDays(startD, m); cal.set(startD, addDays(startD, m)); syncChips(); } upd(); };
      upd(); bindPay();
      if ($('again')) $('again').onclick = () => extendAgainSheet(h, r);
      $('c').onclick = closeSheet;
      $('issue').onclick = () => issueSheet(h, r);
      if ($('cleanv')) $('cleanv').onclick = () => cleaningsViewer(h, r, () => roomSheet(h, r)).catch((e) => toast(e.message));
      if ($('revr')) $('revr').onclick = () => cleanFinishSheet(h, r, 'revision');
      $('ok').onclick = (e) => act(e.target, async () => {
        const b = { room_id: r.id, guest: $('f-g').value, guest_id: $('f-g').dataset.gid || undefined, phone: $('f-ph').value.trim() || undefined, company: $('f-co').value.trim() || undefined, ...payBody() };
        if (hourly) { Object.assign(b, { kind: 'hora', hours: +$('f-h').value, amount: +$('f-hm').value }); LS.set('ch-hours', +$('f-h').value); LS.set('ch-hamt', +$('f-hm').value); }
        else {
          const hidePrice = $('f-p').closest('label').hidden;
          if (!hidePrice && !(+$('f-p').value > 0)) throw new Error('Escribe el precio por noche.');
          Object.assign(b, { kind: 'noche', nights: +$('f-n').value, rate: hidePrice ? undefined : +$('f-p').value, room_type: roomType || undefined });
          LS.set('ch-rate-' + h.id, +$('f-p').value);
          if (roomType && !isCredit(h, $('f-co').value)) LS.set(`ch-rate-${h.id}-${roomType}`, +$('f-p').value);
        }
        if (!hourly && startD < hnDate()) {
          // Entró días atrás: se registra desde ese día (las noches y el cobro cuentan desde la entrada real)
          if (addDays(startD, +$('f-n').value) <= hnDate()) throw new Error('La salida debe ser después de hoy. Para reservas ya terminadas usa Contabilidad → Registrar reserva de días anteriores.');
          Object.assign(b, { date: startD });
          const res = await api('POST', `/api/hotels/${h.id}/past-stay`, b);
          if (h.guest_docs) await afterCheckinDocs(h, r, res.stay_id, b.guest);
          return res;
        }
        const res = await api('POST', `/api/hotels/${h.id}/checkin`, b);
        if (h.guest_docs) await afterCheckinDocs(h, r, res.stay_id, b.guest);
      }, `Entrada registrada en la ${r.number}`);
    });
  } else if (r.status === 'ocupada') {
    const isH = r.kind === 'hora';
    sheet(`<h3>Hab. ${esc(r.number)}${isH ? ' · por hora' : ''}</h3>
      <p><b>${esc(r.guest)}</b></p>
      <p class="hint">Entró ${hnShort(r.check_in_at)} ${hnTime(r.check_in_at)} · ${isH ? 'Hasta las ' + hnTime(r.due_out_at) + ' (salida manual)' : 'Salida automática ' + hnDay(r.due_out_at) + ', ' + hnTime(r.due_out_at)}${r.pay === 'Pendiente' ? ' · Pago pendiente' : r.pay ? ' · Pagó con ' + esc(r.pay) : ''}</p>
      ${h.guest_docs ? docsBox(r) : ''}
      ${accountBox(r)}
      ${r.pending_balance > 0 ? `<button class="btn" id="payNow">Debe ${fmt(r.pending_balance)} · Registrar pago</button>` : ''}
      ${extendForm(h, r, isH)}
      <div class="err" id="err"></div>
      <button class="btn" id="ext">${isH ? 'Cobrar y agregar' : 'Cobrar y extender'}</button>
      <button class="btn ghost" id="edit">Editar fechas o forma de pago</button>
      <button class="btn warn" id="out">Registrar salida ahora</button>
      <button class="btn danger-ghost" id="cancel">Cancelar reserva</button>
      <div class="row"><button class="btn ghost" id="c">Cerrar</button></div>
      ${issueBtn}`, () => {
      bindExtend(h, r, isH, r.due_out_at, r.stay_id, isH ? 'Tiempo agregado' : 'Estadía extendida');
      $('edit').onclick = () => editStaySheet(h, r);
      if (h.guest_docs) bindDocsBox(h, r);
      $('cancel').onclick = () => cancelStaySheet(h, r);
      $('c').onclick = closeSheet;
      $('issue').onclick = () => issueSheet(h, r);
      if ($('cleanv')) $('cleanv').onclick = () => cleaningsViewer(h, r, () => roomSheet(h, r)).catch((e) => toast(e.message));
      if ($('revr')) $('revr').onclick = () => cleanFinishSheet(h, r, 'revision');
      if ($('payNow')) $('payNow').onclick = async () => {
        const list = await api('GET', `/api/hotels/${h.id}/pending`);
        const p = list.find((x) => x.stay_id === r.stay_id);
        if (p) paySheet(h, p); else toast('No encontré la cuenta pendiente.');
      };
      $('out').onclick = (e) => act(e.target, () => api('POST', `/api/stays/${r.stay_id}/checkout`), `Hab. ${r.number} enviada a limpieza`);
    });
  } else {
    const msg = {
      por_limpiar: 'Esperando a limpieza. El personal de limpieza ya recibió el aviso.',
      limpiando: `Se está limpiando${r.cleaning_by ? ' (' + esc(r.cleaning_by) + ')' : ''}.`,
      bloqueada: 'Bloqueada por un problema reportado. Se libera cuando el problema se marque como resuelto.',
    }[r.status];
    sheet(`<h3>Hab. ${esc(r.number)} · ${statusLabel[r.status]}</h3><p class="hint">${msg}</p>
      ${r.open_issues ? `<a class="btn ghost" href="#/hotel/${h.id}/problemas">Ver problemas (${r.open_issues})</a>` : ''}
      ${has(h.id, 'limpieza') && h.cleaning !== 0 && r.status !== 'bloqueada' ? `<button class="btn" id="cl">${r.status === 'limpiando' ? 'Marcar limpia' : 'Empezar limpieza'}</button>` : ''}
      ${stayAgainBtn(h, r)}
      ${r.status === 'limpiando' ? dirtyBtn(h, 'Volver a "por limpiar"') : ''}
      <div class="err" id="err"></div>
      <div class="row"><button class="btn ghost" id="c">Cerrar</button></div>${issueBtn}`, () => {
      $('c').onclick = closeSheet;
      bindDirty(h, r);
      if ($('again')) $('again').onclick = () => extendAgainSheet(h, r);
      $('issue').onclick = () => issueSheet(h, r);
      if ($('cleanv')) $('cleanv').onclick = () => cleaningsViewer(h, r, () => roomSheet(h, r)).catch((e) => toast(e.message));
      if ($('revr')) $('revr').onclick = () => cleanFinishSheet(h, r, 'revision');
      if ($('cl')) $('cl').onclick = (e) => act(e.target, () => api('POST', `/api/rooms/${r.id}/clean/${r.status === 'limpiando' ? 'finish' : 'start'}`), 'Listo');
    });
  }
}

// ---- Extender estadía (también cuando el huésped decide quedarse después de la salida de hoy) ----
function extendForm(h, r, isH, credit = r.credit, rate = r.rate) {
  if (isH) return `<h3 style="font-size:17px;margin-top:6px">Agregar tiempo</h3>
    <div class="row"><label>Horas extra<input id="f-x" type="number" min="1" value="1" inputmode="numeric"></label><label>Monto (L)<input id="f-xm" type="number" min="0" step="any" inputmode="decimal"></label></div>
    ${payFields(h)}`;
  const price = rate ?? h.default_rate;
  return `<h3 style="font-size:17px;margin-top:6px">Extender estadía</h3>
    <div class="seg stay" role="group" aria-label="Noches extra">${[[1, '+1 noche'], [2, '+2'], [3, '+3'], [7, '+1 semana']].map(([n, l]) => `<button type="button" data-xn="${n}" aria-pressed="${n === 1}">${l}</button>`).join('')}</div>
    <div class="row"><label>Noches extra<input id="f-x" type="number" min="1" max="120" value="1" inputmode="numeric"></label>${credit ? '' : `<label>Precio por noche (L)<input id="f-xm" type="number" min="0" step="any" inputmode="decimal" value="${price ?? ''}"></label>`}</div>
    <div id="calx"></div>
    <p class="hint" id="xcalc"></p>
    ${credit ? '<p class="hint">Empresa de crédito: el sistema aplica su tarifa.</p>' : ''}
    ${payFields(h)}`;
}

function bindExtend(h, r, isH, dueAt, stayId, okMsg) {
  bindPay();
  if (!isH) {
    // Desde la salida actual (o desde hoy si ya pasó), se marcan las noches extra
    const from = hnDate(dueAt) < hnDate() ? hnDate() : hnDate(dueAt);
    const calc = () => {
      const n = Math.max(1, Math.floor(+$('f-x').value || 1));
      const pr = $('f-xm') ? +$('f-xm').value || 0 : 0;
      $('xcalc').innerHTML = `Nueva salida: <b>${hnDay(parseD(addDays(from, n)))}, ${h.checkout_time}</b>${$('f-xm') ? ` · Total ${fmt(n * pr)}` : ''}`;
      $('sheetHost').querySelectorAll('[data-xn]').forEach((b) => b.setAttribute('aria-pressed', String(+b.dataset.xn === n)));
    };
    const calx = stayCalendar($('calx'), {
      start: from, end: addDays(from, 1),
      onChange: (st, en) => { $('f-x').value = Math.round((parseD(en) - parseD(st)) / 86400000); calc(); },
    });
    const setN = (n) => { $('f-x').value = n; calx.set(from, addDays(from, n)); calc(); };
    $('sheetHost').querySelectorAll('[data-xn]').forEach((b) => { b.onclick = () => setN(+b.dataset.xn); });
    $('f-x').oninput = () => { const n = Math.floor(+$('f-x').value || 0); if (n >= 1) { calx.set(from, addDays(from, Math.min(120, n))); calc(); } };
    if ($('f-xm')) $('f-xm').oninput = calc;
    calc();
  }
  $('ext').onclick = (e) => act(e.target, () => {
    if (!isH && $('f-xm') && !(+$('f-xm').value > 0)) throw new Error('Escribe el precio por noche.');
    return api('POST', `/api/stays/${stayId}/extend`,
      isH ? { hours: +$('f-x').value, amount: +$('f-xm').value, ...payBody() } : { nights: +$('f-x').value, rate: $('f-xm') ? +$('f-xm').value : undefined, ...payBody() });
  }, okMsg);
}

function stayAgainBtn(h, r) {
  if (!r.last_stay || !has(h.id, 'recepcion')) return '';
  return `<button class="btn" id="again">${esc(r.last_stay.guest)} se queda más noches</button>
    <p class="hint">Salió hoy (${hnTime(r.last_stay.checked_out_at)}). Si sigue en la habitación, extiende su estadía aquí.</p>`;
}

function extendAgainSheet(h, r) {
  const ls = r.last_stay;
  sheet(`<h3>Hab. ${esc(r.number)} · extender</h3>
    <p><b>${esc(ls.guest)}</b></p>
    <p class="hint">La habitación vuelve a quedar ocupada y se cancela la limpieza pendiente.</p>
    ${extendForm(h, r, false, ls.credit, ls.rate)}
    <div class="err" id="err"></div>
    <button class="btn" id="ext">Cobrar y extender</button>
    <div class="row"><button class="btn ghost" id="c">Cerrar</button></div>`, () => {
    $('c').onclick = closeSheet;
    bindExtend(h, r, false, ls.checked_out_at, ls.id, `${ls.guest} sigue en la ${r.number}`);
  });
}

// ---- Editar una estadía en curso: fechas (calendario) y forma de pago ----
const EDIT_PAY = (h) => [...(me.pay_now || ['Efectivo', 'Tarjeta', 'Transferencia', 'PayPal']), ...(h.allow_po ? ['Orden de compra'] : [])];
function payPicker(h, current, withPending = false) {
  const opts = [...EDIT_PAY(h), ...(withPending ? ['Pendiente'] : [])];
  return `<label>Forma de pago<select id="f-ep">${opts.map((m) => `<option ${m === current ? 'selected' : ''}>${esc(m)}</option>`).join('')}</select></label>
    <label id="g-epo" ${current === 'Orden de compra' ? '' : 'hidden'}>Número de orden de compra<input id="f-epo" autocomplete="off"></label>
    <label id="g-eusd" ${current === 'PayPal' ? '' : 'hidden'}>Total cobrado en dólares (US$)<input id="f-eusd" type="number" min="0" step="any" inputmode="decimal" placeholder="Ej. 120"></label>
    <p class="note" id="n-eusd" ${current === 'PayPal' ? '' : 'hidden'}>Los lempiras salen de la tasa del día siguiente a la reserva.</p>`;
}
function bindPayPicker() {
  $('f-ep').onchange = () => {
    $('g-epo').hidden = $('f-ep').value !== 'Orden de compra';
    $('g-eusd').hidden = $('n-eusd').hidden = $('f-ep').value !== 'PayPal';
  };
}
function pickerBody(current) {
  const pay = $('f-ep').value;
  const b = { pay, po: $('f-epo').value };
  if (pay === 'PayPal') {
    if (+$('f-eusd').value > 0) b.usd = +$('f-eusd').value;
    else if (current !== 'PayPal') throw new Error('Escribe cuántos dólares pagó por PayPal.');
  }
  return b;
}
// Abre la corrección de una reserva por su id (en curso o ya terminada).
async function editStayById(h, stayId, back) {
  try { const r = await api('GET', `/api/stays/${stayId}`); editStaySheet(h, r, back); } catch (e) { toast(e.message); }
}
function editStaySheet(h, r, back) {
  const isH = r.kind === 'hora';
  const fin = !!r.finished;
  const canPay = r.pay && EDIT_PAY(h).includes(r.pay);
  const s0 = hnDate(r.check_in_at), e0 = hnDate(r.due_out_at);
  const today = hnDate();
  const showRate = !isH && r.rate != null;
  sheet(`<h3>${fin ? 'Corregir reserva' : 'Editar'} · Hab. ${esc(r.number)}</h3>
    ${fin ? '<p class="hint">Esta reserva ya terminó. Corrige las fechas, el precio o el nombre: el cobro se ajusta solo y queda registrado quién lo cambió.</p>' : ''}
    <label>Nombre del huésped<input id="f-eg" maxlength="120" value="${esc(r.guest)}"></label>
    ${isH ? '' : `<p class="hint">Toca el día de entrada y luego el de salida. Si cambian las noches, el cobro se ajusta solo.</p><div id="cale"></div><p class="hint" id="ecalc"></p>`}
    ${showRate ? `<label>Precio por noche (L)<input id="f-er" type="number" min="1" step="any" inputmode="decimal" value="${r.rate}"></label>` : ''}
    ${canPay ? payPicker(h, r.pay, true) + '<p class="hint">Elige <b>Pendiente</b> si todavía no ha pagado: sale de la caja y luego se cobra con "Registrar pago".</p>' : r.pay === 'Pendiente' ? '<p class="hint">Pago pendiente: cuando pague, usa "Registrar pago" en la habitación.</p>' : ''}
    <div class="err" id="err"></div>
    <div class="row"><button class="btn ghost" id="c">Cancelar</button><button class="btn" id="ok">Guardar cambios</button></div>`, () => {
    $('c').onclick = () => (back ? back() : r.id ? roomSheet(h, r) : closeSheet());
    if (canPay) bindPayPicker();
    let st = s0, en = e0;
    if (!isH) {
      const old = Math.round((parseD(e0) - parseD(s0)) / 86400000);
      const calc = () => {
        const n = Math.round((parseD(en) - parseD(st)) / 86400000);
        const rate = showRate ? (+$('f-er').value || r.rate) : r.rate;
        const total = rate && !(r.credit && !showRate) ? ` · total ${fmt(n * rate)}` : '';
        $('ecalc').innerHTML = `Entra <b>${hnShort(parseD(st))}</b> · sale <b>${hnDay(parseD(en))}, ${h.checkout_time}</b> · ${n} noche${n === 1 ? '' : 's'}${n !== old ? ` (antes ${old})` : ''}${total}`;
        if (!fin && en < today) $('ecalc').innerHTML += '<br><b>La salida no puede ser antes de hoy.</b>';
        if (fin && en > today) $('ecalc').innerHTML += '<br><b>Esta reserva ya terminó: la salida no puede ser después de hoy.</b>';
      };
      stayCalendar($('cale'), { start: s0, end: e0, mode: 'range', maxStart: today, maxNights: 366, onChange: (a, b) => { st = a; en = b; calc(); } });
      if (showRate) $('f-er').oninput = calc;
      calc();
    }
    $('ok').onclick = (e) => act(e.target, async () => {
      const b = {};
      if (!isH && (st !== s0 || en !== e0)) {
        if (!fin && en < today) throw new Error('La salida no puede ser antes de hoy. Si ya se fue, registra la salida.');
        if (fin && en > today) throw new Error('Esta reserva ya terminó: la salida no puede ser después de hoy.');
        Object.assign(b, { start: st, end: en });
      }
      const g = $('f-eg').value.trim();
      if (g && g !== r.guest) b.guest = g;
      if (showRate && +$('f-er').value && +$('f-er').value !== r.rate) b.rate = +$('f-er').value;
      if (canPay && ($('f-ep').value !== r.pay || +$('f-eusd').value > 0)) Object.assign(b, pickerBody(r.pay));
      if (!Object.keys(b).length) throw new Error('No cambiaste nada.');
      await api('PATCH', `/api/stays/${r.stay_id}`, b);
    }, 'Cambios guardados');
  });
}
function repaySheet(h, saleId, current) {
  sheet(`<h3>Cambiar forma de pago</h3><p class="hint">Queda registrado quién lo cambió.</p>
    ${payPicker(h, current)}<div class="err" id="err"></div>
    <div class="row"><button class="btn ghost" id="c">Cancelar</button><button class="btn" id="ok">Guardar</button></div>`, () => {
    bindPayPicker();
    $('c').onclick = closeSheet;
    $('ok').onclick = (e) => act(e.target, () => api('PATCH', `/api/sales/${saleId}`, pickerBody(current)), 'Forma de pago cambiada');
  });
}

// ---- PayPal en dólares (Contabilidad) ----
const FX_STATUS = { 0: ['t-warn', 'Estimada'], 1: ['t-info', 'Tasa día siguiente'], 2: ['t-ok', 'Lo que cayó'] };
function paypalPanel(pp) {
  if (!pp || !pp.items.length) return '';
  return `<section class="panel"><div class="sec-head"><h2>PayPal</h2><b style="font-family:var(--display);font-size:20px">US$ ${usdFmt(pp.usd)}</b></div>
    <p class="hint" style="margin-top:-6px">En lempiras: <b>${fmt(pp.lempiras)}</b>${pp.rate_now ? ` · Tasa más reciente: L ${pp.rate_now.rate} (${hnShort(parseD(pp.rate_now.date))})` : ''}.
    Cada reserva se pasa a lempiras con la tasa del día siguiente. Si cayó otro monto, toca <b>Ajustar</b>.</p>
    ${pp.estimated ? `<div class="alerts"><span class="tag t-warn">${pp.estimated} con tasa estimada: se actualiza sola mañana</span></div>` : ''}
    ${pp.without_usd ? `<div class="alerts"><span class="tag t-bad">${pp.without_usd} sin monto en dólares</span></div>` : ''}
    <ul class="list">${pp.items.map((x) => {
      const st = x.usd_amount == null ? ['t-bad', 'Falta US$'] : FX_STATUS[x.fx_status];
      return `<li><div class="d">${esc(x.concept)} <span class="tag ${st[0]}">${st[1]}</span><small>${hnShort(parseD(x.local_date))}${x.usd_amount != null ? ` · US$ ${usdFmt(x.usd_amount)} × ${x.fx_rate} (tasa del ${hnShort(parseD(x.fx_date))})` : ''}</small></div>
        <span class="m">${fmt(x.amount)}</span><span class="acts"><button class="mini" data-pp="${x.id}">Ajustar</button></span></li>`;
    }).join('')}</ul></section>`;
}
function bindPaypal(pp) {
  app.querySelectorAll('[data-pp]').forEach((b) => {
    b.onclick = () => {
      const x = pp.items.find((i) => i.id === +b.dataset.pp);
      sheet(`<h3>PayPal · ${esc(x.concept)}</h3>
        <p class="hint">Reserva del ${hnShort(parseD(x.local_date))}. El dinero cae con la tasa del ${hnShort(parseD(addDays(x.local_date, 1)))}.</p>
        <label>Monto en dólares (US$)<input id="f-u" type="number" min="0" step="any" inputmode="decimal" value="${x.usd_amount ?? ''}"></label>
        <label>Lempiras que cayeron (opcional)<input id="f-l" type="number" min="0" step="any" inputmode="decimal" placeholder="Déjalo vacío para usar la tasa del día siguiente"></label>
        <p class="hint" id="f-calc"></p>
        <div class="err" id="err"></div>
        <div class="row"><button class="btn ghost" id="c">Cancelar</button><button class="btn" id="ok">Guardar</button></div>`, () => {
        const calc = () => {
          const u = +$('f-u').value || 0, l = +$('f-l').value || 0;
          $('f-calc').textContent = u && l ? `Tasa real: L ${(l / u).toFixed(4)} por dólar` : u && x.fx_rate ? `Con la tasa ${x.fx_rate}: ${fmt(u * x.fx_rate)}` : '';
        };
        $('f-u').oninput = $('f-l').oninput = calc; calc();
        $('c').onclick = closeSheet;
        $('ok').onclick = (e) => act(e.target, () => {
          if (!(+$('f-u').value > 0)) throw new Error('Escribe el monto en dólares.');
          return api('POST', `/api/sales/${x.id}/usd`, { usd: +$('f-u').value, lempiras: $('f-l').value || undefined });
        }, 'PayPal actualizado');
      });
    };
  });
}

// ---- Cancelar una reserva (registrada por error o el cliente no se quedó) ----
function cancelStaySheet(h, r) {
  const today = hnDate();
  const canAll = has(h.id, 'contabilidad');
  const blocked = !canAll && hnDate(r.check_in_at) !== today;
  sheet(`<h3>Cancelar reserva · Hab. ${esc(r.number)}</h3>
    <p><b>${esc(r.guest)}</b> · entró ${hnShort(r.check_in_at)} ${hnTime(r.check_in_at)}</p>
    ${blocked ? '<p class="note">Esta reserva entró en un día anterior: solo contabilidad o gerencia la pueden cancelar.</p>' : `
    <p class="hint">Se anulan todos sus cobros (no suman a la caja ni a contabilidad) y la habitación queda <b>libre</b>. Queda registrado quién la canceló y por qué.</p>
    <label>Motivo<input id="f-why" placeholder="Ej. el cliente canceló, se registró por error" autocomplete="off"></label>`}
    <div class="err" id="err"></div>
    <div class="row"><button class="btn ghost" id="c">Volver</button>${blocked ? '' : '<button class="btn danger" id="ok">Cancelar reserva</button>'}</div>`, () => {
    $('c').onclick = () => roomSheet(h, r);
    if ($('ok')) $('ok').onclick = (e) => act(e.target, () => {
      if (!$('f-why').value.trim()) throw new Error('Escribe el motivo de la cancelación.');
      return api('POST', `/api/stays/${r.stay_id}/cancel`, { reason: $('f-why').value.trim() });
    }, `Reserva cancelada · Hab. ${r.number} libre`);
  });
}

// ---- Marcar sucia (se marcó limpia por error) ----
function dirtyBtn(h, label = 'Marcar como sucia') {
  if (h.cleaning === 0 || !(has(h.id, 'recepcion') || has(h.id, 'limpieza'))) return '';
  return `<button class="btn ghost" id="dirty">${label}</button>`;
}
function bindDirty(h, r) {
  if ($('dirty')) $('dirty').onclick = (e) => act(e.target, () => api('POST', `/api/rooms/${r.id}/dirty`), `Hab. ${r.number} por limpiar · se avisó a limpieza`);
}

// ---- Cuenta del huésped a la fecha: noches que lleva vs. lo pagado ----
function accountBox(r) {
  if (r.kind !== 'noche' || r.stay_total == null || !r.nights) return '';
  const so = r.nights_so_far || 0;
  const perNight = r.stay_total / r.nights;
  const dueToday = Math.round(so * perNight * 100) / 100;
  const diff = Math.round((r.paid_total - dueToday) * 100) / 100;
  const paidNights = perNight ? Math.floor((r.paid_total + 0.01) / perNight) : 0;
  return `<div class="acct">
    <div><span>Lleva</span><b>${so} de ${r.nights} noche${r.nights === 1 ? '' : 's'}</b><small>${fmt(dueToday)} a hoy</small></div>
    <div><span>Pagado</span><b>${fmt(r.paid_total)}</b><small>${paidNights} noche${paidNights === 1 ? '' : 's'} de ${fmt(r.stay_total)}</small></div>
    <div class="${diff < -0.009 ? 'owe' : 'ok'}"><span>${diff < -0.009 ? 'Debe a hoy' : 'Al día'}</span><b>${fmt(Math.abs(diff < -0.009 ? diff : r.stay_total - r.paid_total))}</b><small>${diff < -0.009 ? 'por noches ya pasadas' : r.stay_total - r.paid_total > 0.009 ? 'falta por noches que vienen' : 'todo pagado'}</small></div>
  </div>`;
}

// ---------------- Cédula y firma del huésped (soportes de la reserva) ----------------
function idCaptureFields(prefix = 'id') {
  return `<div class="stack docs-cap"><h3 style="font-size:17px">Cédula del huésped</h3>
    <div class="capgrid">${[['f', 'Frente'], ['r', 'Reverso']].map(([k, l]) => `
      <label class="capbox" id="${prefix}-${k}-box"><input type="file" id="${prefix}-${k}" accept="image/*" capture="environment" hidden>
        <img id="${prefix}-${k}-img" alt="" hidden><span>${icon('camera')}<b>${l}</b><small>Tomar foto</small></span></label>`).join('')}</div>
    <p class="hint">Toma la foto de la cédula (o pasaporte) con buena luz. Queda guardada como soporte de esta reserva.</p></div>`;
}
function bindIdCapture(prefix = 'id') {
  for (const k of ['f', 'r']) {
    $(`${prefix}-${k}`).onchange = () => {
      const f = $(`${prefix}-${k}`).files[0];
      if (!f) return;
      const img = $(`${prefix}-${k}-img`); img.src = URL.createObjectURL(f); img.hidden = false;
      $(`${prefix}-${k}-box`).classList.add('has');
    };
  }
}
async function uploadDoc(stayId, kind, file) {
  const fd = new FormData();
  fd.append('kind', kind);
  fd.append('file', kind === 'firma' ? file : await shrink(file, 1800));
  return api('POST', `/api/stays/${stayId}/docs`, fd);
}
async function uploadIdPhotos(stayId, prefix = 'id') {
  let n = 0;
  for (const [k, kind] of [['f', 'cedula_frente'], ['r', 'cedula_reverso']]) {
    const f = $(`${prefix}-${k}`)?.files[0];
    if (f) { await uploadDoc(stayId, kind, f); n++; }
  }
  return n;
}
// Después de registrar la entrada: sube la cédula y abre la firma del huésped
async function afterCheckinDocs(h, r, stayId, guest) {
  try { await uploadIdPhotos(stayId); } catch (e) { setTimeout(() => toast('La entrada quedó registrada, pero la cédula no se subió: agrégala desde la habitación.'), 2700); }
  act.next = () => signSheet(h, { ...r, stay_id: stayId, guest });
}
function docsBox(r) {
  return `<div class="acct docs">
    <div class="${r.id_docs ? 'ok' : 'owe'}"><span>Cédula</span><b>${r.id_docs ? `✓ ${r.id_docs} foto${r.id_docs === 1 ? '' : 's'}` : 'Falta'}</b><button class="mini" id="d-id">${r.id_docs ? 'Ver o cambiar' : 'Tomar foto'}</button></div>
    <div class="${r.signed ? 'ok' : 'owe'}"><span>Firma</span><b>${r.signed ? '✓ Firmada' : 'Falta'}</b><button class="mini" id="d-sign">${r.signed ? 'Ver' : 'Firmar ahora'}</button></div>
  </div>`;
}
function bindDocsBox(h, r) {
  $('d-id').onclick = () => idSheet(h, r);
  $('d-sign').onclick = () => (r.signed ? docsViewer(h, r) : signSheet(h, r));
}
async function idSheet(h, r) {
  const docs = await api('GET', `/api/stays/${r.stay_id}/docs`);
  sheet(`<h3>Cédula · Hab. ${esc(r.number)}</h3><p><b>${esc(r.guest)}</b></p>
    ${docs.filter((d) => d.kind !== 'firma').length ? `<div class="docs-view" id="dv"></div><p class="hint">Si tomas otra foto, reemplaza la anterior.</p>` : ''}
    ${idCaptureFields('ix')}
    <div class="err" id="err"></div>
    <div class="row"><button class="btn ghost" id="c">Volver</button><button class="btn" id="ok">Guardar fotos</button></div>`, () => {
    bindIdCapture('ix');
    $('c').onclick = () => roomSheet(h, r);
    loadDocImages($('dv'), docs.filter((d) => d.kind !== 'firma'));
    $('ok').onclick = (e) => act(e.target, async () => {
      if (!$('ix-f').files[0] && !$('ix-r').files[0]) throw new Error('Toma al menos una foto.');
      await uploadIdPhotos(r.stay_id, 'ix');
    }, 'Cédula guardada');
  });
}
async function loadDocImages(host, docs) {
  if (!host) return;
  host.innerHTML = docs.map((d) => `<figure><img data-doc="${d.id}" alt="${esc(d.label || '')}"><figcaption>${esc(d.label || '')}${d.created_by_name ? ' · ' + esc(d.created_by_name) : ''}</figcaption></figure>`).join('');
  for (const img of host.querySelectorAll('[data-doc]')) {
    try { const res = await api('GET', `/api/docs/${img.dataset.doc}`, undefined, { raw: true }); img.src = URL.createObjectURL(await res.blob()); }
    catch { img.alt = 'No se pudo cargar'; }
  }
}
async function docsViewer(h, r) {
  const docs = await api('GET', `/api/stays/${r.stay_id}/docs`);
  sheet(`<h3>Soportes · Hab. ${esc(r.number)}</h3><p><b>${esc(r.guest)}</b></p>
    <div class="docs-view" id="dv"></div>
    <div class="row"><button class="btn ghost" id="c">Volver</button><button class="btn ghost" id="again">Firmar de nuevo</button></div>`, () => {
    $('c').onclick = () => roomSheet(h, r);
    $('again').onclick = () => signSheet(h, r);
    loadDocImages($('dv'), docs);
  });
}
// Firma digital: el huésped firma con el dedo en la pantalla
function signSheet(h, r) {
  const nights = r.nights ? `${r.nights} noche${r.nights === 1 ? '' : 's'}` : '';
  sheet(`<h3>Firma del huésped</h3>
    <div class="sign-sum"><b>${esc(h.name)} · Hab. ${esc(r.number)}</b><br>${esc(r.guest || '')}${r.check_in_at ? ` · entrada ${hnShort(r.check_in_at)}` : ''}${r.due_out_at ? ` · salida ${hnShort(r.due_out_at)} ${hnTime(r.due_out_at)}` : ''}${nights ? ' · ' + nights : ''}</div>
    <p class="hint">Con mi firma confirmo mis datos y acepto las condiciones de hospedaje (salida a las ${esc(h.checkout_time)}).</p>
    <div class="sigpad"><canvas id="sig"></canvas><span class="sig-line">Firme aquí</span></div>
    <div class="err" id="err"></div>
    <div class="row"><button class="btn ghost" id="clr">Borrar</button><button class="btn" id="ok">Guardar firma</button></div>
    <button class="btn ghost" id="later">Firmar después</button>`, () => {
    const cv = $('sig'), ctx = cv.getContext('2d');
    const dpr = Math.max(1, window.devicePixelRatio || 1);
    const size = () => { const w = cv.clientWidth, hh = cv.clientHeight; cv.width = w * dpr; cv.height = hh * dpr; ctx.setTransform(dpr, 0, 0, dpr, 0, 0); ctx.fillStyle = '#fff'; ctx.fillRect(0, 0, w, hh); ctx.lineWidth = 2.6; ctx.lineCap = 'round'; ctx.lineJoin = 'round'; ctx.strokeStyle = '#111'; };
    size();
    let drawing = false, last = null, inked = 0;
    const pt = (e) => { const b = cv.getBoundingClientRect(); return [e.clientX - b.left, e.clientY - b.top]; };
    cv.addEventListener('pointerdown', (e) => { drawing = true; last = pt(e); cv.setPointerCapture(e.pointerId); e.preventDefault(); });
    cv.addEventListener('pointermove', (e) => {
      if (!drawing) return;
      const p = pt(e); ctx.beginPath(); ctx.moveTo(last[0], last[1]); ctx.lineTo(p[0], p[1]); ctx.stroke();
      inked += Math.hypot(p[0] - last[0], p[1] - last[1]); last = p; e.preventDefault();
    });
    const stop = () => { drawing = false; };
    cv.addEventListener('pointerup', stop); cv.addEventListener('pointercancel', stop);
    $('clr').onclick = () => { inked = 0; size(); };
    $('later').onclick = () => { closeSheet(); toast('Puedes pedir la firma luego desde la habitación.'); };
    $('ok').onclick = (e) => act(e.target, async () => {
      if (inked < 40) throw new Error('Pide al huésped que firme en el recuadro.');
      const blob = await new Promise((res) => cv.toBlob(res, 'image/png'));
      await uploadDoc(r.stay_id, 'firma', new File([blob], 'firma.png', { type: 'image/png' }));
    }, 'Firma guardada');
  });
}

function extraSheet(h) {
  sheet(`<h3>Otro ingreso</h3>
    <label>Concepto<input id="f-c" placeholder="Desayuno, lavandería, bebidas…" autocomplete="off"></label>
    <label>Monto (L)<input id="f-m" type="number" min="0" step="any" inputmode="decimal"></label>
    ${payFields(h)}<div class="err" id="err"></div>
    <div class="row"><button class="btn ghost" id="c">Cancelar</button><button class="btn" id="ok">Registrar ingreso</button></div>`, () => {
    bindPay(); $('c').onclick = closeSheet;
    $('ok').onclick = (e) => act(e.target, () => api('POST', `/api/hotels/${h.id}/sales`, { concept: $('f-c').value, amount: +$('f-m').value, ...payBody() }), 'Ingreso registrado');
  });
}

function issueSheet(h, r) {
  sheet(`<h3>Problema en hab. ${esc(r.number)}</h3>
    <label>¿Qué pasa?<textarea id="f-d" placeholder="Ej. no sale agua caliente, foco quemado, mancha en el colchón"></textarea></label>
    <label>Foto (opcional)<input id="f-ph" type="file" accept="image/*" capture="environment"></label>
    <img id="prev" class="photo" alt="" hidden>
    <label class="check"><input id="f-b" type="checkbox"> No se puede usar la habitación hasta resolverlo</label>
    <div class="err" id="err"></div>
    <div class="row"><button class="btn ghost" id="c">Cancelar</button><button class="btn" id="ok">Reportar</button></div>`, () => {
    $('c').onclick = closeSheet;
    $('f-ph').onchange = () => { const f = $('f-ph').files[0]; if (f) { $('prev').src = URL.createObjectURL(f); $('prev').hidden = false; } };
    $('ok').onclick = (e) => act(e.target, async () => {
      const fd = new FormData();
      fd.append('description', $('f-d').value);
      fd.append('blocks', $('f-b').checked ? '1' : '0');
      const f = $('f-ph').files[0];
      if (f) fd.append('photo', await shrink(f));
      await api('POST', `/api/rooms/${r.id}/issues`, fd);
    }, 'Problema reportado');
  });
}
// Reduce la foto antes de subirla (ahorra datos y espacio).
async function shrink(file, max = 1600) {
  try {
    const bmp = await createImageBitmap(file);
    const k = Math.min(1, max / Math.max(bmp.width, bmp.height));
    const c = document.createElement('canvas');
    c.width = Math.round(bmp.width * k); c.height = Math.round(bmp.height * k);
    c.getContext('2d').drawImage(bmp, 0, 0, c.width, c.height);
    const blob = await new Promise((res) => c.toBlob(res, 'image/jpeg', 0.82));
    return blob ? new File([blob], 'foto.jpg', { type: 'image/jpeg' }) : file;
  } catch { return file; }
}

// ================= COTIZACIONES (contabilidad y gerencia) =================
const quoteInfo = (h) => { try { return JSON.parse(h.quote_info || '{}'); } catch { return {}; } };
const Q_STATUS = { enviada: ['t-info', 'Enviada'], aceptada: ['t-ok', 'Aceptada'], rechazada: ['t-bad', 'Rechazada'] };
async function viewCotizaciones(h) {
  const [list, invs] = await Promise.all([api('GET', `/api/hotels/${h.id}/quotes`), api('GET', `/api/hotels/${h.id}/invoices`).catch(() => [])]);
  app.innerHTML = header({ hotel: h, view: 'cotizaciones' }) + `
    <div class="sec-head"><h1 class="page-title">Cotizaciones</h1>${me.user.is_owner ? '<button class="btn ghost small" id="qacc">Cuentas para transferir</button>' : ''}</div>
    ${me.user.is_owner && !(quoteInfo(h).accounts || []).length ? '<div class="banner info">Agrega la cuenta para transferencias y saldrá en cada PDF. <button class="mini" id="qacc2">Agregar</button></div>' : ''}
    <button class="btn" id="newq">+ Nueva cotización</button>
    <button class="btn ghost" id="invd">${icon('doc')} Facturas de crédito del mes</button>
    <section class="panel">${list.length ? `<ul class="list">${list.map((q) => {
      const st = q.expired ? ['t-warn', 'Vencida'] : Q_STATUS[q.status];
      const rooms = q.items.reduce((a, it) => a + it.qty, 0);
      return `<li class="tap" data-q="${q.id}"><div class="d"><b>${esc(q.number)}</b> <span class="tag ${st[0]}">${st[1]}</span>
        <small>${esc(q.client_name)}</small>
        <small>${hnShort(q.created_at)} · ${rooms} hab. · ${q.check_in ? `${hnShort(parseD(q.check_in))} → ${hnShort(parseD(q.check_out))} · ${q.nights} noche${q.nights === 1 ? '' : 's'}` : 'precio por noche'}</small></div>
        <span class="m">${fmt(q.total)}</span></li>`;
    }).join('')}</ul>` : '<p class="hint">Todavía no hay cotizaciones.</p>'}</section>
    ${invs.length ? `<h2>Facturas archivadas</h2><section class="panel"><ul class="list">${invs.map((v) => `<li class="tap" data-iv="${v.id}"><div class="d"><b>N.º ${String(v.number).padStart(6, '0')} · ${esc(v.client)}</b>${v.guest ? `<small>${esc(v.guest)}</small>` : ''}
      <small>${ddmmyy(v.period_from)} al ${ddmmyy(v.period_to)} · ${v.lines.length} línea${v.lines.length === 1 ? '' : 's'} · archivada ${hnShort(v.created_at)}</small></div><span class="m">${fmt(v.total)}</span></li>`).join('')}</ul></section>` : ''}`;
  app.querySelectorAll('[data-iv]').forEach((li) => { li.onclick = () => invoiceActions(h, invs.find((v) => v.id === +li.dataset.iv)); });
  $('newq').onclick = () => quoteSheet(h);
  $('invd').onclick = () => invoiceDraftsSheet(h).catch((e) => toast(e.message));
  if ($('qacc')) $('qacc').onclick = () => accountsSheet(h);
  if ($('qacc2')) $('qacc2').onclick = () => accountsSheet(h);
  app.querySelectorAll('[data-q]').forEach((li) => { li.onclick = () => quoteActions(h, list.find((q) => q.id === +li.dataset.q)); });
}
function accountsSheet(h) {
  const info = quoteInfo(h);
  const acc = [...(info.accounts || [])];
  if (!acc.length) acc.push({});
  const row = (a, i) => `<div class="panel acc" data-acc="${i}">
    <div class="row"><label>Banco<input data-f="bank" value="${esc(a.bank || '')}" placeholder="Ej. BAC Credomatic" autocomplete="off"></label>
    <label>Tipo de cuenta<select data-f="type">${['Ahorro', 'Cheques', 'Monetaria'].map((t) => `<option ${a.type === t ? 'selected' : ''}>${t}</option>`).join('')}</select></label></div>
    <label>Número de cuenta<input data-f="number" value="${esc(a.number || '')}" inputmode="numeric" autocomplete="off"></label>
    <label>A nombre de<input data-f="holder" value="${esc(a.holder || '')}" placeholder="Titular de la cuenta" autocomplete="off"></label>
    <button type="button" class="mini" data-del="${i}">Quitar esta cuenta</button></div>`;
  const draw = () => sheet(`<h3>Cuentas para transferir</h3>
    <p class="hint">Salen en el recuadro "Formas de pago" de cada cotización en PDF. Solo gerencia las cambia.</p>
    <div id="accs" class="stack">${acc.map(row).join('')}</div>
    ${acc.length < 4 ? '<button class="btn ghost" id="add">+ Agregar otra cuenta</button>' : ''}
    <div class="err" id="err"></div>
    <div class="row"><button class="btn ghost" id="c">Cancelar</button><button class="btn" id="ok">Guardar</button></div>`, () => {
    const read = () => [...$('sheetHost').querySelectorAll('[data-acc]')].map((el) => Object.fromEntries([...el.querySelectorAll('[data-f]')].map((i) => [i.dataset.f, i.value.trim()])));
    $('c').onclick = closeSheet;
    if ($('add')) $('add').onclick = () => { const cur = read(); acc.length = 0; acc.push(...cur, {}); draw(); };
    $('sheetHost').querySelectorAll('[data-del]').forEach((b) => { b.onclick = () => { const cur = read(); cur.splice(+b.dataset.del, 1); acc.length = 0; acc.push(...cur); if (!acc.length) acc.push({}); draw(); }; });
    $('ok').onclick = (e) => act(e.target, async () => {
      const list = read().filter((a) => a.bank || a.number);
      const res = await api('POST', `/api/hotels/${h.id}/quote-accounts`, { accounts: list });
      h.quote_info = JSON.stringify({ ...quoteInfo(h), accounts: res.accounts });
    }, 'Cuentas guardadas');
  });
  draw();
}

function quoteActions(h, q) {
  sheet(`<h3>${esc(q.number)}</h3><p><b>${esc(q.client_name)}</b>${q.client_rtn ? ` · RTN ${esc(q.client_rtn)}` : ''}</p>
    <p class="hint">Total ${fmt(q.total)} · válida hasta ${hnShort(parseD(q.valid_until))}${q.created_by_name ? ' · hizo ' + esc(q.created_by_name) : ''}</p>
    <button class="btn" id="pdf">${icon('doc')} Descargar o compartir PDF</button>
    <div class="seg" role="group" aria-label="Estado">${Object.entries(Q_STATUS).map(([k, [, l]]) => `<button type="button" data-qs="${k}" aria-pressed="${q.status === k}">${l}</button>`).join('')}</div>
    <button class="btn ghost" id="dup">Hacer otra parecida</button>
    <div class="err" id="err"></div>
    <div class="row"><button class="btn ghost" id="c">Cerrar</button></div>`, () => {
    $('c').onclick = closeSheet;
    $('pdf').onclick = async (e) => { e.target.disabled = true; try { await shareQuotePdf(h, q); } catch (er) { $('err').textContent = er.message; } e.target.disabled = false; };
    $('dup').onclick = () => quoteSheet(h, q);
    $('sheetHost').querySelectorAll('[data-qs]').forEach((b) => {
      b.onclick = (e) => act(e.target, () => api('POST', `/api/quotes/${q.id}/status`, { status: b.dataset.qs }), 'Estado actualizado');
    });
  });
}
function quoteSheet(h, base) {
  const info = quoteInfo(h);
  const types = roomTypes(h).length ? roomTypes(h) : Object.keys(info.prices || {});
  const qty = Object.fromEntries(types.map((t) => [t, base ? (base.items.find((i) => i.type === t)?.qty || 0) : 0]));
  const price = Object.fromEntries(types.map((t) => [t, base?.items.find((i) => i.type === t)?.price ?? info.prices?.[t] ?? '']));
  const desc = Object.fromEntries(types.map((t) => [t, base?.items.find((i) => i.type === t)?.desc || '']));
  const today = hnDate();
  sheet(`<h3>Nueva cotización</h3>${base ? `<p class="hint">Copia de ${esc(base.number)}: solo habitaciones, precios y descripciones. Los datos del cliente y el motivo van en blanco.</p>` : ''}
    <label>Cliente o empresa<input id="q-n" value="" autocomplete="off"></label>
    <div class="row"><label>RTN<input id="q-rtn" value="" inputmode="numeric" autocomplete="off"></label><label>Contacto<input id="q-ct" value="" autocomplete="off"></label></div>
    <div class="row"><label>Teléfono<input id="q-ph" type="tel" inputmode="tel" value=""></label><label>Correo<input id="q-em" type="email" inputmode="email" value="" autocomplete="off"></label></div>
    <h3 style="font-size:17px">Habitaciones</h3>
    <ul class="list qitems">${types.map((t) => `<li><div class="d"><b>${esc(t)}</b>
      <label class="qprice">Precio/noche (L)<input type="number" min="0" step="any" inputmode="decimal" data-qp="${esc(t)}" value="${price[t]}"></label></div>
      <div class="stepper"><button type="button" data-qm="${esc(t)}" aria-label="Menos">−</button><input type="number" min="0" max="50" inputmode="numeric" data-qq="${esc(t)}" value="${qty[t]}"><button type="button" data-qa="${esc(t)}" aria-label="Más">+</button></div>
      <label class="qdesc">Descripción (opcional)<textarea rows="2" data-qd="${esc(t)}" maxlength="240" placeholder="Ej. Incluye desayuno, WiFi y aire acondicionado">${esc(desc[t])}</textarea></label></li>`).join('')}</ul>
    <h3 style="font-size:17px">Fechas</h3>
    <div class="seg" role="group" aria-label="Fechas"><button type="button" id="qd-0" aria-pressed="true">Precio por noche</button><button type="button" id="qd-1" aria-pressed="false">Con fechas</button></div>
    <div id="qcalw" hidden><div id="qcal"></div></div>
    <div class="calc" id="qcalc"></div>
    <details><summary>Notas y condiciones</summary>
      <label>Nota para el cliente (opcional)<input id="q-no" value="" placeholder="Ej. Visita de personal técnico"></label>
      <label>Condiciones<textarea id="q-cd" rows="6">${esc(info.conditions || '')}</textarea></label></details>
    <div class="err" id="err"></div>
    <div class="row"><button class="btn ghost" id="c">Cancelar</button><button class="btn" id="ok">Crear y generar PDF</button></div>`, () => {
    $('c').onclick = closeSheet;
    let withDates = false, st = addDays(today, 1), en = addDays(today, 2);
    stayCalendar($('qcal'), { start: st, end: en, mode: 'range', maxNights: 365, onChange: (a, b) => { st = a; en = b; calc(); } });
    const items = () => types.map((t) => ({ type: t, qty: Math.max(0, Math.floor(+$('sheetHost').querySelector(`[data-qq="${t}"]`).value || 0)), price: +$('sheetHost').querySelector(`[data-qp="${t}"]`).value || 0, desc: $('sheetHost').querySelector(`[data-qd="${t}"]`).value.trim() || undefined })).filter((i) => i.qty > 0);
    const calc = () => {
      const its = items(); const per = its.reduce((a, i) => a + i.qty * i.price, 0);
      const n = withDates ? Math.round((parseD(en) - parseD(st)) / 86400000) : 1;
      const rooms = its.reduce((a, i) => a + i.qty, 0);
      $('qcalc').innerHTML = its.length ? `${rooms} habitación${rooms === 1 ? '' : 'es'} · ${fmt(per)} por noche${withDates ? ` · ${n} noche${n === 1 ? '' : 's'} · <b>Total ${fmt(per * n)}</b>` : ''}` : 'Agrega habitaciones con + .';
    };
    const setD = (v) => { withDates = v; $('qd-0').setAttribute('aria-pressed', String(!v)); $('qd-1').setAttribute('aria-pressed', String(v)); $('qcalw').hidden = !v; calc(); };
    $('qd-0').onclick = () => setD(false); $('qd-1').onclick = () => setD(true);
    $('sheetHost').querySelectorAll('[data-qm],[data-qa]').forEach((b) => {
      b.onclick = () => { const t = b.dataset.qm || b.dataset.qa; const i = $('sheetHost').querySelector(`[data-qq="${t}"]`); i.value = Math.max(0, Math.min(50, (+i.value || 0) + (b.dataset.qa ? 1 : -1))); calc(); };
    });
    $('sheetHost').querySelectorAll('[data-qq],[data-qp]').forEach((i) => { i.oninput = calc; });
    calc();
    $('ok').onclick = (e) => act(e.target, async () => {
      const its = items();
      if (!$('q-n').value.trim()) throw new Error('Escribe el cliente o la empresa.');
      if (!its.length) throw new Error('Agrega al menos una habitación.');
      if (its.some((i) => !(i.price > 0))) throw new Error('Escribe el precio por noche de cada tipo de habitación.');
      const body = { client_name: $('q-n').value, client_rtn: $('q-rtn').value, contact: $('q-ct').value, phone: $('q-ph').value, email: $('q-em').value, items: its, notes: $('q-no').value, conditions: $('q-cd').value };
      if (withDates) Object.assign(body, { check_in: st, check_out: en });
      const res = await api('POST', `/api/hotels/${h.id}/quotes`, body);
      const q = { ...body, id: res.id, number: res.number, total: res.total, valid_until: res.valid_until, created_at: Date.now(), nights: withDates ? Math.round((parseD(en) - parseD(st)) / 86400000) : 1, created_by_name: me.user.name, status: 'enviada' };
      act.next = () => quoteActions(h, q);
      shareQuotePdf(h, q).catch(() => {});
    }, 'Cotización creada');
  });
}

// ---- PDF de la cotización: se dibuja en alta resolución y se empaqueta como PDF (sin librerías) ----
const MES = ['enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'];
const DIAS = ['domingo', 'lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado'];
const longDate = (iso, withDay) => { const d = parseD(iso); return `${withDay ? DIAS[d.getUTCDay()] + ' ' : ''}${d.getUTCDate()} de ${MES[d.getUTCMonth()]} de ${d.getUTCFullYear()}`; };
function numeroEnLetras(n) {
  const U = ['', 'uno', 'dos', 'tres', 'cuatro', 'cinco', 'seis', 'siete', 'ocho', 'nueve', 'diez', 'once', 'doce', 'trece', 'catorce', 'quince', 'dieciséis', 'diecisiete', 'dieciocho', 'diecinueve', 'veinte', 'veintiuno', 'veintidós', 'veintitrés', 'veinticuatro', 'veinticinco', 'veintiséis', 'veintisiete', 'veintiocho', 'veintinueve'];
  const D = ['', '', '', 'treinta', 'cuarenta', 'cincuenta', 'sesenta', 'setenta', 'ochenta', 'noventa'];
  const C = ['', 'ciento', 'doscientos', 'trescientos', 'cuatrocientos', 'quinientos', 'seiscientos', 'setecientos', 'ochocientos', 'novecientos'];
  const tri = (x) => { if (x === 100) return 'cien'; const c = Math.floor(x / 100), r = x % 100; let s = C[c]; if (r) s += (s ? ' ' : '') + (r < 30 ? U[r] : D[Math.floor(r / 10)] + (r % 10 ? ' y ' + U[r % 10] : '')); return s; };
  const ent = Math.floor(n), cents = Math.round((n - ent) * 100);
  if (ent === 0) return 'cero';
  const mill = Math.floor(ent / 1e6), miles = Math.floor((ent % 1e6) / 1000), rest = ent % 1000;
  let s = '';
  if (mill) s += mill === 1 ? 'un millón' : tri(mill).replace(/uno$/, 'un') + ' millones';
  if (miles) s += (s ? ' ' : '') + (miles === 1 ? 'mil' : tri(miles).replace(/uno$/, 'un') + ' mil');
  if (rest) s += (s ? ' ' : '') + tri(rest);
  return s + (cents ? ` con ${String(cents).padStart(2, '0')}/100` : '');
}
const LOGO_SVG = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 300 130" width="600" height="260"><rect width="300" height="130" rx="4" fill="#1c1a18"/><rect x="7" y="7" width="286" height="116" rx="2" fill="none" stroke="#e9e4d6" stroke-width="1.6"/><g fill="none" stroke="#e9e4d6" stroke-width="1.6" stroke-linecap="round"><circle cx="150" cy="27" r="4.2"/><path d="M145.5 27 C 138 18, 126 19, 122 26 C 119 31, 112 31, 109 27 C 104 21, 92 22, 86 29"/><path d="M154.5 27 C 162 18, 174 19, 178 26 C 181 31, 188 31, 191 27 C 196 21, 208 22, 214 29"/><path d="M122 26 C 125 22, 131 23, 130 27"/><path d="M178 26 C 175 22, 169 23, 170 27"/></g><circle cx="82" cy="30" r="1.8" fill="#e9e4d6"/><circle cx="218" cy="30" r="1.8" fill="#e9e4d6"/><line x1="50" y1="38" x2="250" y2="38" stroke="#e9e4d6" stroke-width="1.6"/><text x="150" y="76" text-anchor="middle" font-family="Georgia, 'Times New Roman', serif" font-size="38" font-weight="700" letter-spacing="5" fill="#e9e4d6">HOSTAL</text><line x1="50" y1="86" x2="250" y2="86" stroke="#e9e4d6" stroke-width="1.6"/><text x="150" y="106" text-anchor="middle" font-family="Georgia, 'Times New Roman', serif" font-size="13.5" letter-spacing="9" fill="#e9e4d6">PRADO ALTO</text></svg>`;
const loadImg = (src) => new Promise((res, rej) => { const i = new Image(); i.onload = () => res(i); i.onerror = rej; i.src = src; });
if (!CanvasRenderingContext2D.prototype.roundRect) {
  CanvasRenderingContext2D.prototype.roundRect = function (x, y, w, h, r) { this.moveTo(x + r, y); this.arcTo(x + w, y, x + w, y + h, r); this.arcTo(x + w, y + h, x, y + h, r); this.arcTo(x, y + h, x, y, r); this.arcTo(x, y, x + w, y, r); this.closePath(); };
}
async function quoteCanvas(h, q) {
  const info = quoteInfo(h);
  const DPI = 200, MM = DPI / 25.4, W = Math.round(8.5 * DPI), H = Math.round(11 * DPI);
  const c = document.createElement('canvas'); c.width = W; c.height = H;
  const g = c.getContext('2d');
  const F = 'Helvetica, Arial, sans-serif', INK = '#1c1a18', MUT = '#6b655b', LINE = '#d9d3c4', SOFT = '#efebe1';
  const x = (mm) => mm * MM, pt = (p) => p * DPI / 72;
  const font = (size, w = 400) => { g.font = `${w} ${pt(size)}px ${F}`; };
  const text = (t, xm, ym, { size = 10, w = 400, color = INK, align = 'left', max } = {}) => { font(size, w); g.fillStyle = color; g.textAlign = align; g.textBaseline = 'alphabetic'; g.fillText(String(t ?? ''), x(xm), x(ym), max ? x(max) : undefined); };
  const rrect = (xm, ym, wm, hm, r, fill, stroke) => { g.beginPath(); g.roundRect(x(xm), x(ym), x(wm), x(hm), x(r)); if (fill) { g.fillStyle = fill; g.fill(); } if (stroke) { g.strokeStyle = stroke; g.lineWidth = x(0.3); g.stroke(); } };
  const wrap = (t, maxmm, size, w = 400) => { font(size, w); const out = []; for (const para of String(t || '').split('\n')) { let line = ''; for (const word of para.split(' ')) { const tryL = line ? line + ' ' + word : word; if (g.measureText(tryL).width > x(maxmm) && line) { out.push(line); line = word; } else line = tryL; } out.push(line); } return out; };
  g.fillStyle = '#fff'; g.fillRect(0, 0, W, H);
  const L = 14, R = 215.9 - 14, CW = R - L;
  // Encabezado
  try { g.drawImage(await loadImg('data:image/svg+xml;charset=utf-8,' + encodeURIComponent(LOGO_SVG)), x(L), x(13), x(44), x(19)); } catch { /* sin logo */ }
  text(h.name.toUpperCase(), L + 48, 17.5, { size: 13.5, w: 700 });
  [info.owner, info.address, info.city, [info.phone && 'Cel. ' + info.phone, info.email].filter(Boolean).join(' · ')].filter(Boolean).forEach((l, i) => text(l, L + 48, 22 + i * 3.7, { size: 7.8, color: MUT }));
  if (info.rtn) text('R.T.N. ' + info.rtn, L + 48, 22 + 4 * 3.7, { size: 7.8, w: 700 });
  rrect(R - 46, 12, 46, 8.5, 1.5, INK); text('COTIZACIÓN', R - 23, 17.9, { size: 11.5, w: 700, color: '#fff', align: 'center' });
  [['N.º', q.number], ['Fecha', longDate(hnDate(q.created_at || Date.now()))], ['Válida hasta', longDate(q.valid_until)], ['Preparada por', q.created_by_name || me.user.name]]
    .forEach(([k, v], i) => { text(k, R - 46, 25.5 + i * 4, { size: 7.8, color: MUT }); text(v, R, 25.5 + i * 4, { size: 7.8, w: k === 'N.º' ? 700 : 400, align: 'right' }); });
  g.fillStyle = INK; g.fillRect(x(L), x(42), x(CW), x(0.9));
  // Recuadros: cliente y estadía
  const box = (bx, title, rows) => {
    rrect(bx, 47, CW / 2 - 2.5, 34, 2.5, '#fff', LINE);
    g.save(); g.beginPath(); g.roundRect(x(bx), x(47), x(CW / 2 - 2.5), x(34), x(2.5)); g.clip(); g.fillStyle = SOFT; g.fillRect(x(bx), x(47), x(CW / 2 - 2.5), x(6.5)); g.restore();
    text(title, bx + 3.5, 51.6, { size: 7.8, w: 700 });
    rows.forEach(([k, v], i) => { text(k, bx + 3.5, 58.5 + i * 4.6, { size: 8.4, color: MUT }); text(v || '—', bx + 27, 58.5 + i * 4.6, { size: 8.4, w: 700, max: CW / 2 - 33 }); });
  };
  const its = q.items || [];
  const rooms = its.reduce((a, i) => a + i.qty, 0);
  const roomsTxt = `${rooms} (${its.map((i) => `${i.qty} ${i.type.toLowerCase()}${i.qty === 1 ? '' : 's'}`).join(', ')})`;
  box(L, 'CLIENTE', [['Empresa', q.client_name], ['RTN', q.client_rtn], ['Contacto', q.contact], ['Teléfono', q.phone], ['Correo', q.email]]);
  box(L + CW / 2 + 2.5, 'ESTADÍA', q.check_in
    ? [['Entrada', longDate(q.check_in, true) + ', 2:00 p. m.'], ['Salida', longDate(q.check_out, true) + ', 11:00 a. m.'], ['Noches', String(q.nights)], ['Habitaciones', roomsTxt], ['Motivo', q.notes]]
    : [['Entrada', 'Por definir'], ['Salida', 'Por definir'], ['Noches', 'Precio por noche'], ['Habitaciones', roomsTxt], ['Motivo', q.notes]]);
  // Tabla
  let y = 87;
  const cols = [[L, 8, 'center', '#'], [L + 8, 76, 'left', 'Descripción'], [L + 84, 18, 'center', 'Hab.'], [L + 102, 18, 'center', 'Noches'], [L + 120, 29, 'right', 'Precio/noche'], [L + 149, CW - 149, 'right', 'Subtotal']];
  rrect(L, y, CW, 8, 1.5, INK);
  cols.forEach(([cx, cw, al, t]) => text(t, al === 'center' ? cx + cw / 2 : al === 'right' ? cx + cw - 2.5 : cx + 2.5, y + 5.4, { size: 8.2, w: 700, color: '#fff', align: al }));
  y += 8;
  const money2 = (v) => 'L ' + Number(v).toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
  its.forEach((it, i) => {
    const sub = it.desc || '';
    const subL = sub ? wrap(sub, 72, 7.4) : [];
    const rh = Math.max(11, 7.5 + subL.length * 3.3 + 2);
    if (i % 2) { g.fillStyle = '#faf8f3'; g.fillRect(x(L), x(y), x(CW), x(rh)); }
    const vals = [String(i + 1), '', String(it.qty), String(q.nights || 1), money2(it.price), money2(it.qty * it.price * (q.nights || 1))];
    cols.forEach(([cx, cw, al], k) => { if (k !== 1) text(vals[k], al === 'center' ? cx + cw / 2 : al === 'right' ? cx + cw - 2.5 : cx + 2.5, y + 6.8, { size: 8.8, align: al }); });
    text('Habitación ' + it.type, L + 10.5, y + 5.2, { size: 8.8, w: 700 });
    subL.forEach((l, j) => text(l, L + 10.5, y + 9 + j * 3.3, { size: 7.4, color: MUT }));
    y += rh; g.fillStyle = LINE; g.fillRect(x(L), x(y), x(CW), x(0.25));
  });
  // Condiciones + totales
  y += 6;
  const leftW = CW - 72;
  const condL = wrap((q.conditions || info.conditions || '').split('\n').map((l) => '• ' + l).join('\n'), leftW - 7, 7.8);
  const condH = 10 + condL.length * 3.6;
  rrect(L, y, leftW, condH, 2.5, '#fff', LINE);
  g.save(); g.beginPath(); g.roundRect(x(L), x(y), x(leftW), x(condH), x(2.5)); g.clip(); g.fillStyle = SOFT; g.fillRect(x(L), x(y), x(leftW), x(6.5)); g.restore();
  text('CONDICIONES', L + 3.5, y + 4.6, { size: 7.8, w: 700 });
  condL.forEach((l, i) => text(l, L + 3.5, y + 11 + i * 3.6, { size: 7.8 }));
  const py = y + condH + 4;
  const accTxt = (info.accounts || []).map((a) => `Transferencia: ${a.bank}${a.type ? ' · Cuenta de ' + a.type.toLowerCase() : ''} N.º ${a.number}${a.holder ? ' · A nombre de ' + a.holder : ''}`).join('\n');
  const payL = wrap([info.payment || '', accTxt].filter(Boolean).join('\n'), leftW - 7, 7.8);
  const payH = 10 + payL.length * 3.6;
  rrect(L, py, leftW, payH, 2.5, '#fff', LINE);
  g.save(); g.beginPath(); g.roundRect(x(L), x(py), x(leftW), x(payH), x(2.5)); g.clip(); g.fillStyle = SOFT; g.fillRect(x(L), x(py), x(leftW), x(6.5)); g.restore();
  text('FORMAS DE PAGO', L + 3.5, py + 4.6, { size: 7.8, w: 700 });
  payL.forEach((l, i) => text(l, L + 3.5, py + 11 + i * 3.6, { size: 7.8 }));
  const tx = L + leftW + 4, tw = R - tx, total = Number(q.total);
  const isv = (h.tax_isv ?? 15) / 100, tur = (h.tax_tourism ?? 4) / 100, base = total / (1 + isv + tur);
  rrect(tx, y, tw, 32, 2.5, '#fff', LINE);
  [['Subtotal sin impuestos', money2(base), 8.6, INK, 700], [`ISV ${Math.round(isv * 100)}%`, money2(base * isv), 7.8, MUT, 400], [`Impuesto de turismo ${Math.round(tur * 100)}%`, money2(base * tur), 7.8, MUT, 400]]
    .forEach(([k, v, sz, col, wt], i) => { text(k, tx + 3.5, y + 6.5 + i * 5.2, { size: sz, color: col }); text(v, R - 3.5, y + 6.5 + i * 5.2, { size: sz, color: col, w: wt, align: 'right' }); });
  g.save(); g.beginPath(); g.roundRect(x(tx), x(y), x(tw), x(32), x(2.5)); g.clip(); g.fillStyle = INK; g.fillRect(x(tx), x(y + 21), x(tw), x(11)); g.restore();
  text(q.check_in ? 'TOTAL' : 'TOTAL POR NOCHE', tx + 3.5, y + 28.2, { size: 10, w: 700, color: '#fff' });
  text(money2(total), R - 3.5, y + 28.2, { size: 12, w: 700, color: '#fff', align: 'right' });
  const words = wrap(`Son: ${numeroEnLetras(total)} lempiras${Number.isInteger(total) ? ' exactos' : ''}${q.check_in ? '' : ' por noche'}.`, tw, 7.6);
  words.forEach((l, i) => text(l, tx, y + 37 + i * 3.5, { size: 7.6, color: MUT }));
  // Firmas y pie
  const sy = Math.max(py + payH, y + 37 + words.length * 3.5) + 24;
  [[L + 8, 'Hostal Prado Alto', 'Firma y sello'], [L + CW / 2 + 8, 'Aceptado por el cliente', 'Nombre, firma y fecha']].forEach(([sx, a, b]) => {
    g.fillStyle = '#8a8378'; g.fillRect(x(sx), x(sy), x(CW / 2 - 16), x(0.3));
    text(a, sx + (CW / 2 - 16) / 2, sy + 4.5, { size: 7.8, color: MUT, align: 'center' }); text(b, sx + (CW / 2 - 16) / 2, sy + 8.2, { size: 7.8, color: MUT, align: 'center' });
  });
  text(`${h.name} · ${info.address ? info.address.split(',')[0] + ', ' : ''}${(info.city || '').split(',')[0]}${info.phone ? ' · Cel. ' + info.phone : ''} · Gracias por su preferencia`, 215.9 / 2, 279.4 - 10, { size: 7.2, color: MUT, align: 'center' });
  return c;
}
// ---- Borradores de factura de las cuentas pendientes (mismo formato que el talonario) ----
const FISCAL = {
  prado: { cai: '521C95-DD0CE0-EB0EE0-63BE03-09092D-31', prefix: '001-001-01-00', from: 2551, to: 3150, issued: '18/05/2026', limit: '18/05/2027' },
};
const ddmm = (iso) => `${iso.slice(8, 10)}/${iso.slice(5, 7)}`;
const ddmmyy = (iso) => `${iso.slice(8, 10)}/${iso.slice(5, 7)}/${iso.slice(0, 4)}`;
// Fechas como en el talonario: "del 7 al 8-12-26" (o "del 28-11 al 2-12-26" si cambia el mes)
const talDate = (iso) => `${+iso.slice(8, 10)}-${+iso.slice(5, 7)}-${iso.slice(2, 4)}`;
const talRange = (a, b) => (a.slice(0, 7) === b.slice(0, 7) ? `del ${+a.slice(8, 10)} al ${talDate(b)}` : `del ${+a.slice(8, 10)}-${+a.slice(5, 7)} al ${talDate(b)}`);
const plural = (t) => ({ Sencilla: 'Sencillas', Doble: 'Dobles', Triple: 'Triples' }[t] || (t ? t + 's' : ''));
// Una factura del talonario: "2 Habitaciones Dobles / del 7 al 8-12-26 (1 noche)" + los nombres de los huéspedes
function invoiceRows(v) {
  const L = v.lines || [];
  if (!L.length) return [];
  const n = v.qty || L.length, f = L[0];
  const nights = v.nights ?? f.nights;
  const names = v.guests || L.flatMap((l) => String(l.guest || '').split(/\s*,\s*|\s+y\s+/).filter(Boolean));
  const head = f.kind === 'hora'
    ? { qty: n, price: f.price, total: v.total, desc: `${n} Habitaci${n === 1 ? 'ón' : 'ones'} por hora` }
    : { qty: n, price: v.price ?? f.price, total: v.total, desc: `${n} Habitaci${n === 1 ? 'ón' : 'ones'} ${n === 1 ? (f.room_type || '') : plural(f.room_type)}`.trim() };
  const when = f.kind === 'hora' ? `el ${talDate(f.from)}` : `${talRange(v.from || f.from, v.to || f.to)} (${nights} noche${nights === 1 ? '' : 's'})`;
  return [head, { desc: when }, { desc: '' }, ...names.map((nm) => ({ desc: nm }))];
}
const invForPdf = (v) => ({ no: v.number ?? v.no, client: v.legal_name || v.client, rtn: v.client_rtn, po: v.po, date: v.date || hnDate(v.created_at || Date.now()), total: v.total, lines: invoiceRows({ ...v, from: v.from || v.period_from, to: v.to || v.period_to }) });
async function shareInvoices(h, arr, name) {
  const fis = FISCAL[h.id] || FISCAL.prado;
  const pages = []; for (const v of arr) pages.push(await invoiceCanvas(h, invForPdf(v), fis));
  await previewPdf(pages, name, arr.length === 1 ? `Factura N.º ${String(arr[0].number ?? arr[0].no).padStart(6, '0')}` : 'Facturas');
}
async function invoiceDraftsSheet(h, period) {
  const today = hnDate();
  // Los primeros días del mes se factura el mes anterior completo.
  const monthStart = +today.slice(8, 10) <= 5 ? addDays(today.slice(0, 8) + '01', -1).slice(0, 8) + '01' : today.slice(0, 8) + '01';
  const from = period?.from || monthStart, to = period?.to || today;
  const d = await api('GET', `/api/hotels/${h.id}/invoices/draft?from=${from}&to=${to}`);
  const invs = d.invoices;
  const fis = FISCAL[h.id] || FISCAL.prado;
  const firstDefault = d.next_number || +LS.get('ch-inv-first-' + h.id, 2669);
  let first = firstDefault;
  const draw = () => {
    invs.forEach((v, i) => { v.number = first + i; v.date = today; });
    sheet(`<h3>Facturas de crédito</h3>
      <p class="hint">Como en el talonario: una factura por tipo de habitación y fechas (del día X al día Y), con la cantidad de habitaciones, el precio por noche y los nombres de los huéspedes. Solo lo que sigue pendiente de pago. Con <b>Hasta</b> puedes extender una factura a noches que aún no pasan (ej. reservas hasta el 19).</p>
      <div class="row"><label>Desde<input type="date" id="inv-from" value="${from}"></label><label>Hasta<input type="date" id="inv-to" value="${to}"></label></div>
      <label>Primer número de factura<input type="number" id="inv-first" inputmode="numeric" value="${first}"></label>
      ${invs.length ? [...new Set(invs.map((v) => v.client))].map((cl) => {
        const mine = invs.map((v, i) => [v, i]).filter(([v]) => v.client === cl);
        return `<h2>${esc(cl)} <small class="hint">${mine.length} factura${mine.length === 1 ? '' : 's'} · ${fmt(mine.reduce((a, [v]) => a + v.total, 0))}${mine[0][0].client_rtn ? ' · RTN ' + esc(mine[0][0].client_rtn) : ' · RTN pendiente'}</small></h2>
        <section class="panel"><ul class="list">${mine.map(([v, i]) => { const r = invoiceRows(v); return `<li><div class="d"><b>N.º ${String(v.number).padStart(6, '0')} · ${esc(r[0].desc)}</b>
          <small>${esc(r[1].desc)} · ${fmt(v.price)} por noche${v.po ? ' · O.C. ' + esc(v.po) : ''}</small><small>${esc(v.guests.join(', '))}</small>
          ${v.kind !== 'hora' ? `<label class="inline">Hasta <input type="date" data-invto="${i}" value="${v.to}" min="${addDays(v.from, 1)}"></label>` : ''}</div>
          <span class="m">${fmt(v.total)}</span><button class="mini primary" data-inv="${i}">Ver</button></li>`; }).join('')}</ul></section>`;
      }).join('')
        + `<p class="hint">${invs.length} factura${invs.length === 1 ? '' : 's'} · Total a crédito: <b>${fmt(invs.reduce((a, v) => a + v.total, 0))}</b></p>
        <button class="btn" id="save">${icon('doc')} Archivar todas y sacar el PDF</button>` : '<p class="hint">Ninguna empresa tiene cuentas pendientes en ese periodo.</p>'}
      ${invs.some((v) => v.number < fis.from || v.number > fis.to) ? `<div class="banner">Algún número queda fuera del rango autorizado (${fis.from}–${fis.to}).</div>` : ''}
      <div class="err" id="err"></div>
      <div class="row"><button class="btn ghost" id="c">Cerrar</button></div>`, () => {
      $('c').onclick = closeSheet;
      $('inv-first').onchange = () => { first = Math.floor(+$('inv-first').value) || firstDefault; LS.set('ch-inv-first-' + h.id, first); draw(); };
      const rep = () => { const f = $('inv-from').value, t = $('inv-to').value; if (f && t) { invoiceDraftsSheet(h, { from: f, to: t }).catch((e) => toast(e.message)); } };
      $('inv-from').onchange = rep; $('inv-to').onchange = rep;
      // Extender o acortar una factura: cambia las noches de todas sus habitaciones y el total
      $('sheetHost').querySelectorAll('[data-invto]').forEach((inp) => {
        inp.onchange = () => {
          const v = invs[+inp.dataset.invto], t = inp.value;
          if (!t || t <= v.from) { inp.value = v.to; return; }
          const n = Math.round((parseD(t) - parseD(v.from)) / 86400000);
          v.lines.forEach((l) => { const paid = l.total - l.balance; l.to = t; l.nights = n; l.total = Math.round(l.price * n * 100) / 100; l.balance = Math.max(0, l.total - paid); });
          v.to = t; v.nights = n; v.total = Math.round(v.lines.reduce((a, l) => a + l.total, 0) * 100) / 100; v.balance = v.lines.reduce((a, l) => a + l.balance, 0);
          draw();
        };
      });
      $('sheetHost').querySelectorAll('[data-inv]').forEach((b) => {
        b.onclick = async () => { b.disabled = true; try { const v = invs[+b.dataset.inv]; await shareInvoices(h, [v], `Factura-${String(v.number).padStart(6, '0')}-${String(v.client).replace(/[^\p{L}\p{N}]+/gu, '-')}.pdf`); } catch (er) { $('err').textContent = er.message; } b.disabled = false; };
      });
      if ($('save')) $('save').onclick = (e) => act(e.target, async () => {
        await api('POST', `/api/hotels/${h.id}/invoices`, { invoices: invs.map((v) => ({ number: v.number, client: v.client, guest: v.guests.join(', '), po: v.po, client_rtn: v.client_rtn, is_company: true, from: v.from, to: v.to, lines: v.lines })) });
        LS.set('ch-inv-first-' + h.id, first + invs.length);
        shareInvoices(h, invs, `Facturas-${from}-al-${to}.pdf`).catch(() => {});
      }, 'Facturas archivadas');
    });
  };
  draw();
}
function invoiceActions(h, v) {
  sheet(`<h3>Factura N.º ${String(v.number).padStart(6, '0')}</h3><p><b>${esc(v.client)}</b>${v.guest ? ' · ' + esc(v.guest) : ''}${v.po ? ' · O.C. ' + esc(v.po) : ''}</p>
    <p class="hint">${ddmmyy(v.period_from)} al ${ddmmyy(v.period_to)} · ${fmt(v.total)} · archivada ${hnShort(v.created_at)}${v.created_by_name ? ' por ' + esc(v.created_by_name) : ''}</p>
    <ul class="list">${invoiceRows({ ...v, from: v.period_from, to: v.period_to }).filter((r) => r.desc).map((r) => `<li><div class="d"><small>${esc(r.desc)}</small></div><span class="m">${r.total != null ? fmt(r.total) : ''}</span></li>`).join('')}</ul>
    <button class="btn" id="pdf">${icon('doc')} Ver factura (PDF)</button>
    ${me.user.is_owner ? '<button class="btn ghost" id="del">Borrar del archivo</button>' : ''}
    <div class="err" id="err"></div><div class="row"><button class="btn ghost" id="c">Cerrar</button></div>`, () => {
    $('c').onclick = closeSheet;
    $('pdf').onclick = async (e) => { e.target.disabled = true; try { await shareInvoices(h, [{ ...v, date: hnDate(v.created_at) }], `Factura-${String(v.number).padStart(6, '0')}.pdf`); } catch (er) { $('err').textContent = er.message; } e.target.disabled = false; };
    if ($('del')) $('del').onclick = (e) => act(e.target, () => api('DELETE', `/api/invoices/${v.id}`), 'Factura borrada del archivo');
  });
}
async function invoiceCanvas(h, v, fis) {
  const info = quoteInfo(h);
  const DPI = 200, MM = DPI / 25.4, W = Math.round(8.5 * DPI), H = Math.round(11 * DPI);
  const c = document.createElement('canvas'); c.width = W; c.height = H;
  const g = c.getContext('2d');
  const F = 'Helvetica, Arial, sans-serif', INK = '#1c1a18', MUT = '#5f5a52', RED = '#c8102e';
  const x = (mm) => mm * MM, pt = (p) => p * DPI / 72;
  const text = (t, xm, ym, { size = 10, w = 400, color = INK, align = 'left', max, it } = {}) => { g.font = `${it ? 'italic ' : ''}${w} ${pt(size)}px ${F}`; g.fillStyle = color; g.textAlign = align; g.textBaseline = 'alphabetic'; g.fillText(String(t ?? ''), x(xm), x(ym), max ? x(max) : undefined); };
  const box = (xm, ym, wm, hm, r = 2) => { g.beginPath(); g.roundRect(x(xm), x(ym), x(wm), x(hm), x(r)); g.strokeStyle = INK; g.lineWidth = x(0.35); g.stroke(); };
  const hl = (x1, x2, ym, w = 0.25) => { g.fillStyle = INK; g.fillRect(x(x1), x(ym), x(x2 - x1), x(w)); };
  const vl = (xm, y1, y2) => { g.fillStyle = INK; g.fillRect(x(xm), x(y1), x(0.25), x(y2 - y1)); };
  const money2 = (n) => Number(n).toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
  g.fillStyle = '#fff'; g.fillRect(0, 0, W, H);
  const L = 16, R = 215.9 - 16, CW = R - L;
  // Marca de agua
  // Encabezado
  try { g.drawImage(await loadImg('data:image/svg+xml;charset=utf-8,' + encodeURIComponent(LOGO_SVG)), x(L), x(12), x(52), x(22.5)); } catch { /* sin logo */ }
  const hx = L + 52 + (CW - 52) / 2;
  text(h.name.toUpperCase(), hx, 19, { size: 17, w: 700, align: 'center', it: true });
  [[info.owner ? 'Prop. ' + String(info.owner).replace(/^Prop\.?\s*/i, '') : '', 7.4, 700],
    [[info.phone && 'Cel.: ' + info.phone, info.email && 'E-mail: ' + info.email].filter(Boolean).join(' - '), 7.4, 400],
    [info.address || '', 7.4, 400], [info.city || '', 7.4, 400], [info.rtn ? 'R.T.N. ' + info.rtn : '', 7.6, 700]]
    .filter(([t]) => t).forEach(([t, sz, w], i) => text(t, hx, 23.5 + i * 3.4, { size: sz, w, align: 'center', it: true }));
  // Datos del cliente
  let y = 41;
  box(L, y, CW, 38);
  const rowsY = [y + 6, y + 12.5, y + 19, y + 25.5, y + 32];
  rowsY.slice(0, 4).forEach((yy) => hl(L, R, yy + 1.6));
  const [d1, m1, a1] = [v.date.slice(8, 10), v.date.slice(5, 7), v.date.slice(2, 4)];
  text('Fecha:', L + 2, rowsY[0], { size: 8.4, w: 700, it: true }); text(`${d1}  /  ${m1}  /  ${a1}`, L + 14, rowsY[0], { size: 9.5 });
  vl(L + 86, y, y + 7.6);
  text('Contado', L + 88, rowsY[0], { size: 8.4, w: 700 }); box(L + 105, y + 1.6, 9, 4.6, 1);
  text('Crédito', L + 130, rowsY[0], { size: 8.4, w: 700 }); box(L + 147, y + 1.6, 9, 4.6, 1); text('X', L + 151.5, rowsY[0], { size: 9.5, w: 700, align: 'center' });
  text('Cliente:', L + 2, rowsY[1], { size: 8.4, w: 700, it: true }); text(v.client, L + 17, rowsY[1], { size: 9.5, max: CW - 20 });
  text('R.T.N.', L + 2, rowsY[2], { size: 8.4, w: 700, it: true }); if (v.rtn) text(v.rtn, L + 17, rowsY[2], { size: 9.5 }); else text('(pendiente)', L + 17, rowsY[2], { size: 8.4, color: MUT, it: true });
  vl(L + 86, y + 14.1, y + 20.6); text('Tel.:', L + 88, rowsY[2], { size: 8.4, w: 700, it: true });
  text('Dirección:', L + 2, rowsY[3], { size: 8.4, w: 700, it: true });
  text('N° de Orden de Compra Exenta:', L + 2, rowsY[4], { size: 8.4, w: 700, it: true });
  if (v.po) text(v.po, L + 50, rowsY[4], { size: 9.5, max: CW - 52 });
  hl(L, R, rowsY[4] + 1.6);
  text('N° de Registro Exonerado:', L + 2, rowsY[4] + 5.2, { size: 8.4, w: 700, it: true });
  text('N° de Registro SAG:', L + 100, rowsY[4] + 5.2, { size: 8.4, w: 700, it: true });
  // Tabla
  y = 82;
  const cQ = L + 12, cD = L + 118, cP = L + 150, TH = 7, ROWS = 14, RH = 6.6;
  const lines = v.lines.slice();
  const extra = Math.max(0, lines.length - ROWS);
  const rows = ROWS + extra;
  const rh = extra ? Math.max(4.6, (ROWS * RH) / rows) : RH;
  box(L, y, CW, TH + rows * rh);
  text('Cant.', L + 6, y + 4.9, { size: 8.4, w: 700, align: 'center' }); text('Descripción', (cQ + cD) / 2, y + 4.9, { size: 8.4, w: 700, align: 'center' });
  text('Precio Unit.', (cD + cP) / 2, y + 4.9, { size: 8.4, w: 700, align: 'center' }); text('Total', (cP + R) / 2, y + 4.9, { size: 8.4, w: 700, align: 'center' });
  hl(L, R, y + TH);
  [cQ, cD, cP].forEach((cx) => vl(cx, y, y + TH + rows * rh));
  const ty = y + TH;
  for (let i = 1; i < rows; i++) { g.fillStyle = '#b9b4aa'; g.fillRect(x(L), x(ty + i * rh), x(CW), x(0.18)); }
  const fs = extra ? 7.4 : 8.6;
  lines.forEach((l, i) => {
    const yy = ty + i * rh + rh * 0.68;
    if (l.qty != null) text(String(l.qty), L + 6, yy, { size: fs, align: 'center' });
    text(l.desc, cQ + 2, yy, { size: fs, max: cD - cQ - 4 });
    if (l.price != null) text(money2(l.price), cP - 2, yy, { size: fs, align: 'right' });
    if (l.total != null) text(money2(l.total), R - 2, yy, { size: fs, align: 'right' });
  });
  // Pie: datos fiscales a la izquierda, totales a la derecha
  y = ty + rows * rh + 4;
  const isv = (h.tax_isv ?? 15) / 100, tur = (h.tax_tourism ?? 4) / 100;
  const total = v.total, base = Math.round(total / (1 + isv + tur) * 100) / 100;
  const vIsv = Math.round(base * isv * 100) / 100, vTur = Math.round((total - base - vIsv) * 100) / 100;
  const tx = L + 104, tw = R - tx, bh = 6.4;
  [['Descuentos y Rebajas Otorgados L.', ''], ['Importe Exonerado L.', ''], ['Importe Exento L.', ''], ['Importe Gravado 15% L.', money2(base)], ['Importe Gravado 18% L.', ''],
    ['15% I.S.V. L.', money2(vIsv)], ['18% I.S.V. L.', ''], ['4% I.T. L.', money2(vTur)], ['TOTAL A PAGAR L.', money2(total)]].forEach(([k, val], i) => {
    const yy = y + i * (bh + 1);
    box(tx, yy, tw, bh, 1.5); vl(tx + tw * 0.62, yy, yy + bh);
    const last = i === 8;
    text(k, tx + tw * 0.62 - 1.5, yy + 4.4, { size: i === 0 ? 6.6 : 8, w: 700, align: 'right', it: true });
    text(val, R - 2, yy + 4.4, { size: last ? 9.5 : 8.6, w: last ? 700 : 400, align: 'right' });
  });
  text(`Rango Autorizado: ${fis.prefix.slice(0, 10)}-${String(fis.from).padStart(8, '0')} / ${fis.prefix.slice(0, 10)}-${String(fis.to).padStart(8, '0')}`, L + 2, y + 4, { size: 7.2, w: 700 });
  text(`Fecha de Emisión: ${fis.issued} - Fecha límite de Emisión ${fis.limit}`, L + 2, y + 8, { size: 7.2, w: 700 });
  text(`C.A.I. ${fis.cai}`, L + 2, y + 13, { size: 8.6, w: 700 });
  hl(L + 22, L + 82, y + 33, 0.3); text('Firma', L + 52, y + 37, { size: 8.4, w: 700, align: 'center' });
  const sonY = y + 44;
  box(L, sonY, tx - L - 2, 18, 1.5);
  text('Son:', L + 2, sonY + 5, { size: 9, w: 700 });
  g.font = `400 ${pt(8.4)}px ${F}`;
  const words = (numeroEnLetras(total) + ' lempiras' + (Number.isInteger(total) ? ' exactos' : '')).replace(/^./, (m) => m.toUpperCase());
  const ws = words.split(' '); let ln = '', out = [];
  for (const w of ws) { const t = ln ? ln + ' ' + w : w; if (g.measureText(t).width > x(tx - L - 8) && ln) { out.push(ln); ln = w; } else ln = t; }
  out.push(ln); out.slice(0, 2).forEach((l, i) => text(l, L + 3, sonY + 10.5 + i * 4, { size: 8.4 }));
  // Línea final
  const fy = y + 9 * (bh + 1) + 4;
  text('La Factura Es Beneficio De Todos, "Exíjala"', L + 2, fy, { size: 8.4, it: true });
  text('Original: Cliente • Copia: Obligado Tributario Emisor', R, fy, { size: 6.8, align: 'right' });
  text(`FACTURA ${fis.prefix}`, L + 2, fy + 11, { size: 21, w: 700 });
  text('Nº ' + String(v.no).padStart(6, '0'), R - 2, fy + 11, { size: 21, w: 700, color: RED, align: 'right' });
  // Marca pequeña de borrador abajo, para no tapar la factura
  g.save(); g.beginPath(); g.roundRect(x(L), x(279.4 - 10.5), x(22), x(6), x(1)); g.strokeStyle = RED; g.lineWidth = x(0.35); g.stroke(); g.restore();
  text('BORRADOR', L + 11, 279.4 - 6.3, { size: 7.4, w: 700, color: RED, align: 'center' });
  text('Generado desde Control de Hoteles · no sustituye la factura del talonario autorizado', R, 279.4 - 6.3, { size: 6.4, color: MUT, align: 'right' });
  return c;
}
// Vista previa del PDF antes de enviarlo: muestra las páginas y deja Enviar o Descargar sin tener que compartir primero.
async function previewPdf(canvases, name, title) {
  const list = [].concat(canvases);
  const blob = await canvasToPdf(list);
  const imgs = list.map((c) => c.toDataURL('image/jpeg', 0.85));
  document.getElementById('pdfPrev')?.remove();
  const el = document.createElement('div');
  el.id = 'pdfPrev'; el.className = 'pdfprev'; el.setAttribute('role', 'dialog'); el.setAttribute('aria-label', 'Vista previa');
  el.innerHTML = `<header><button class="mini" id="pvClose">Cerrar</button><b>${esc(title)}${list.length > 1 ? ` · ${list.length} páginas` : ''}</b><span></span></header>
    <div class="pv-pages">${imgs.map((src, i) => `<img src="${src}" alt="Página ${i + 1}">`).join('')}</div>
    <footer><button class="btn ghost" id="pvDown">Descargar</button><button class="btn" id="pvShare">Enviar PDF</button></footer>`;
  document.body.appendChild(el);
  document.body.style.overflow = 'hidden';
  const close = () => { el.remove(); document.body.style.overflow = ''; };
  el.querySelector('#pvClose').onclick = close;
  const download = () => { const a = document.createElement('a'); a.href = URL.createObjectURL(blob); a.download = name; document.body.appendChild(a); a.click(); a.remove(); setTimeout(() => URL.revokeObjectURL(a.href), 60000); };
  el.querySelector('#pvDown').onclick = download;
  el.querySelector('#pvShare').onclick = async () => {
    const file = new File([blob], name, { type: 'application/pdf' });
    if (navigator.canShare && navigator.canShare({ files: [file] })) {
      try { await navigator.share({ files: [file], title }); } catch (e) { if (e.name !== 'AbortError') toast('No se pudo compartir; se descargó el PDF.'), download(); }
    } else download();
  };
}
async function sharePdf(blob, name, title) {
  const file = new File([blob], name, { type: 'application/pdf' });
  if (navigator.canShare && navigator.canShare({ files: [file] })) {
    try { await navigator.share({ files: [file], title }); return; } catch (e) { if (e.name === 'AbortError') return; }
  }
  const a = document.createElement('a'); a.href = URL.createObjectURL(blob); a.download = name; document.body.appendChild(a); a.click(); a.remove();
  setTimeout(() => URL.revokeObjectURL(a.href), 60000);
}
// Arma un PDF de una página con la imagen JPEG (formato PDF estándar, sin librerías).
async function canvasToPdf(canvases) {
  const list = [].concat(canvases);
  const enc = new TextEncoder();
  const parts = []; const offs = []; let len = 0;
  const push = (b) => { const u = typeof b === 'string' ? enc.encode(b) : b; parts.push(u); len += u.length; };
  push('%PDF-1.4\n');
  const obj = (n, body) => { offs[n] = len; push(`${n} 0 obj\n`); for (const b of [].concat(body)) push(b); push('\nendobj\n'); };
  const content = 'q 612 0 0 792 0 0 cm /Im1 Do Q';
  const N = list.length, page = (k) => 3 + k * 3;
  obj(1, '<< /Type /Catalog /Pages 2 0 R >>');
  obj(2, `<< /Type /Pages /Kids [${list.map((_, k) => `${page(k)} 0 R`).join(' ')}] /Count ${N} >>`);
  for (let k = 0; k < N; k++) {
    const cv = list[k];
    const jpg = new Uint8Array(await (await new Promise((r) => cv.toBlob(r, 'image/jpeg', 0.9))).arrayBuffer());
    const p = page(k);
    obj(p, `<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Resources << /XObject << /Im1 ${p + 1} 0 R >> >> /Contents ${p + 2} 0 R >>`);
    obj(p + 1, [`<< /Type /XObject /Subtype /Image /Width ${cv.width} /Height ${cv.height} /ColorSpace /DeviceRGB /BitsPerComponent 8 /Filter /DCTDecode /Length ${jpg.length} >>\nstream\n`, jpg, '\nendstream']);
    obj(p + 2, [`<< /Length ${content.length} >>\nstream\n`, content, '\nendstream']);
  }
  const total = 3 + N * 3, xref = len;
  push(`xref\n0 ${total}\n0000000000 65535 f \n${offs.slice(1, total).map((o) => String(o).padStart(10, '0') + ' 00000 n \n').join('')}trailer\n<< /Size ${total} /Root 1 0 R >>\nstartxref\n${xref}\n%%EOF`);
  return new Blob(parts, { type: 'application/pdf' });
}
async function shareQuotePdf(h, q) {
  const name = `Cotizacion-${q.number}-${String(q.client_name).replace(/[^\p{L}\p{N}]+/gu, '-').replace(/^-|-$/g, '')}.pdf`;
  await previewPdf(await quoteCanvas(h, q), name, `Cotización ${q.number}`);
}

// ================= LIMPIEZA =================
async function viewLimpieza(h) {
  const rooms = await api('GET', `/api/hotels/${h.id}/rooms`);
  const dirty = rooms.filter((r) => r.status === 'por_limpiar');
  const doing = rooms.filter((r) => r.status === 'limpiando');
  const today = hnDate();
  const soon = rooms.filter((r) => r.status === 'ocupada' && r.kind === 'noche' && hnDate(r.due_out_at) === today);
  const free = rooms.filter((r) => r.status === 'libre').map((r) => ({ ...r, seen: Math.max(r.updated_at || 0, r.last_check_at || 0) })).sort((a, b) => a.seen - b.seen);
  const late = free.filter((r) => Date.now() - r.seen >= 86400000);
  const pushOn = await pushEnabled();
  app.innerHTML = header({ hotel: h, view: 'limpieza' }) + `
    ${!pushOn ? `<div class="banner"><span>Activa los avisos para saber cuándo una habitación queda por limpiar.</span><button class="mini primary" id="push">Activar avisos</button></div>` : ''}
    <section>
      <div class="sec-head"><h1>Por limpiar</h1><span class="tag t-por_limpiar">${dirty.length}</span></div>
      ${dirty.length ? dirty.map((r) => `<div class="task urgent"><span class="num">${esc(r.number)}</span><div><b>Lista para limpiar</b><p class="hint">Desde ${hnTime(r.updated_at)}</p></div><button class="btn" data-start="${r.id}">Empezar</button></div>`).join('')
        : '<p class="empty">No hay habitaciones esperando limpieza.</p>'}
    </section>
    ${doing.length ? `<section><h2>Limpiando</h2>${doing.map((r) => `<div class="task"><span class="num">${esc(r.number)}</span><div><b>${esc(r.cleaning_by || 'En limpieza')}</b><p class="hint">Desde ${r.cleaning_started_at ? hnTime(r.cleaning_started_at) : '—'}</p></div><button class="btn" data-finish="${r.id}">Terminé</button></div>`).join('')}</section>` : ''}
    ${h.clean_photos && free.length ? `<section><div class="sec-head"><h2>Revisar habitaciones libres</h2>${late.length ? `<span class="tag t-por_limpiar">${late.length} pendiente${late.length === 1 ? '' : 's'}</span>` : ''}</div>
      <p class="hint">Aunque estén listas, revisa y toma fotos de cómo están. Las que llevan más de un día sin alquilarse ni revisarse salen primero.</p>
      ${free.map((r) => { const d = r.seen ? Math.floor((Date.now() - r.seen) / 86400000) : 99; return `<div class="task ${d >= 1 ? 'urgent' : ''}"><span class="num">${esc(r.number)}</span><div><b>${!r.seen ? 'Sin revisar' : d >= 1 ? `${d} día${d === 1 ? '' : 's'} sin revisar` : 'Al día'}</b><p class="hint">${r.seen ? `Último movimiento: ${hnShort(r.seen)} ${hnTime(r.seen)}` : 'Sin fotos todavía'}</p></div><button class="btn ${d >= 1 ? '' : 'ghost'}" data-rev="${r.id}">Revisar</button></div>`; }).join('')}</section>` : ''}
    ${soon.length ? `<section><h2>Salen hoy a las ${esc(h.checkout_time)}</h2><p class="hint">${soon.map((r) => 'Hab. ' + esc(r.number)).join(' · ')}</p></section>` : ''}
    <section>
      <h2>Todas las habitaciones</h2>
      <p class="hint">Toca una para reportar un problema.</p>
      <div class="board">${rooms.map((r) => `<button class="key k-${r.status}" data-issue="${r.id}">${r.open_issues ? '<span class="issue"></span>' : ''}<span class="num">${esc(r.number)}</span><span class="tag t-${r.status}">${statusLabel[r.status]}</span></button>`).join('')}</div>
    </section>`;
  if ($('push')) $('push').onclick = () => enablePush().then(() => softRefresh()).catch((e) => toast(e.message));
  app.querySelectorAll('[data-start]').forEach((b) => { b.onclick = () => act(b, () => api('POST', `/api/rooms/${b.dataset.start}/clean/start`), 'Limpieza iniciada'); });
  app.querySelectorAll('[data-finish]').forEach((b) => {
    b.onclick = () => (h.clean_photos ? cleanFinishSheet(h, rooms.find((r) => r.id === +b.dataset.finish)) : act(b, () => api('POST', `/api/rooms/${b.dataset.finish}/clean/finish`), 'Habitación lista'));
  });
  app.querySelectorAll('[data-issue]').forEach((b) => { b.onclick = () => issueSheet(h, rooms.find((r) => r.id === +b.dataset.issue)); });
  app.querySelectorAll('[data-rev]').forEach((b) => { b.onclick = () => cleanFinishSheet(h, rooms.find((r) => r.id === +b.dataset.rev), 'revision'); });
  autoRefresh();
}

// Terminar limpieza con fotos: baño, lavatrastos y cuarto + "Sin novedades" o comentario
const CLEAN_SHOTS = [['bano', 'Baño'], ['lavatrastos', 'Lavatrastos'], ['cuarto', 'Cuarto']];
function cleanFinishSheet(h, r, mode = 'finish') {
  const rev = mode === 'revision';
  sheet(`<h3>${rev ? 'Revisar' : 'Terminar limpieza'} · Hab. ${esc(r.number)}</h3>
    <p class="hint">${rev ? 'Contrachequeo de una habitación libre: toma <b>3 fotos</b> de cómo está: el baño, el lavatrastos y el cuarto.' : 'Para marcarla como limpia toma <b>3 fotos</b> de cómo quedó: el baño, el lavatrastos y el cuarto.'}</p>
    <div class="shots">${CLEAN_SHOTS.map(([k, l]) => `<label class="shot" id="sh-${k}-box"><input type="file" accept="image/*" capture="environment" id="sh-${k}" hidden>
      <img id="sh-${k}-img" alt="" hidden><span class="shot-l">${icon('camera')}<b>${l}</b><small>Tomar foto</small></span></label>`).join('')}</div>
    <label class="check big-check"><input type="checkbox" id="sh-ok"> <span><b>Sin novedades</b> · todo quedó bien</span></label>
    <label>Comentario ${'<small class="hint">(obligatorio si hay alguna novedad)</small>'}<textarea id="sh-c" rows="3" maxlength="500" placeholder="Ej. falta papel higiénico, la llave del lavamanos gotea…"></textarea></label>
    <div class="calc" id="sh-st"></div><div class="err" id="err"></div>
    <div class="row"><button class="btn ghost" id="c">Cancelar</button><button class="btn" id="ok" disabled>${rev ? 'Guardar revisión' : 'Marcar como limpia'}</button></div>`, () => {
    $('c').onclick = closeSheet;
    const st = () => {
      const n = CLEAN_SHOTS.filter(([k]) => $('sh-' + k).files[0]).length;
      const okNote = $('sh-ok').checked || $('sh-c').value.trim();
      $('ok').disabled = !(n === 3 && okNote);
      $('sh-st').innerHTML = n < 3 ? `Fotos: <b>${n} de 3</b>${n ? ' · falta ' + CLEAN_SHOTS.filter(([k]) => !$('sh-' + k).files[0]).map(([, l]) => l.toLowerCase()).join(', ') : ''}` : okNote ? `<b>${rev ? 'Listo para guardar la revisión.' : 'Listo para marcar como limpia.'}</b>` : 'Marca <b>Sin novedades</b> o escribe un comentario.';
    };
    for (const [k] of CLEAN_SHOTS) {
      $('sh-' + k).onchange = () => { const f = $('sh-' + k).files[0]; if (f) { const im = $(`sh-${k}-img`); im.src = URL.createObjectURL(f); im.hidden = false; $(`sh-${k}-box`).classList.add('has'); } st(); };
    }
    $('sh-ok').onchange = st; $('sh-c').oninput = st;
    st();
    $('ok').onclick = (e) => act(e.target, async () => {
      const fd = new FormData();
      for (const [k] of CLEAN_SHOTS) fd.append(k, await shrink($('sh-' + k).files[0], 1600));
      fd.append('sin_novedades', $('sh-ok').checked ? '1' : '0');
      fd.append('comentario', $('sh-c').value.trim());
      await api('POST', `/api/rooms/${r.id}/${rev ? 'inspect' : 'clean/finish'}`, fd);
    }, rev ? 'Revisión guardada' : 'Habitación lista');
  });
}
// Fotos y comentario de las últimas limpiezas de una habitación
async function cleaningsViewer(h, r, back) {
  const list = await api('GET', `/api/rooms/${r.id}/cleanings`);
  sheet(`<h3>Limpiezas y revisiones · Hab. ${esc(r.number)}</h3>
    ${list.length ? list.map((c, i) => `<section class="panel"><div class="sec-head"><b>${c.source === 'revision' ? 'Revisión' : 'Limpieza'} · ${hnShort(c.finished_at)} ${hnTime(c.finished_at)}</b>${c.no_issues ? '<span class="tag t-ok">Sin novedades</span>' : c.comment ? '<span class="tag t-warn">Con novedad</span>' : ''}</div>
      <small class="hint">${c.by_name ? 'Limpió ' + esc(c.by_name) : ''}</small>${c.comment ? `<p>${esc(c.comment)}</p>` : ''}
      ${c.photos.length ? `<div class="docs-view" id="cv-${i}"></div>` : '<p class="hint">Sin fotos.</p>'}</section>`).join('') : '<p class="hint">Todavía no hay limpiezas registradas.</p>'}
    <div class="row"><button class="btn ghost" id="c">Volver</button></div>`, () => {
    $('c').onclick = () => (back ? back() : closeSheet());
    list.forEach(async (c, i) => {
      const host = $('cv-' + i); if (!host) return;
      host.innerHTML = c.photos.map((p) => `<figure><img data-cp="${p.id}" alt="${esc(p.label)}"><figcaption>${esc(p.label)}</figcaption></figure>`).join('');
      for (const img of host.querySelectorAll('[data-cp]')) {
        try { const res = await api('GET', `/api/cleaning-photos/${img.dataset.cp}`, undefined, { raw: true }); img.src = URL.createObjectURL(await res.blob()); } catch { img.alt = 'No se pudo cargar'; }
      }
    });
  });
}

// ================= PROBLEMAS =================
async function viewProblemas(h) {
  const estado = LS.get('ch-issue-filter', 'abierta');
  const list = await api('GET', `/api/hotels/${h.id}/issues?estado=${estado}`);
  const canResolve = has(h.id, 'mantenimiento', 'recepcion');
  app.innerHTML = header({ hotel: h, view: 'problemas' }) + `
    <div class="sec-head"><h1>Problemas</h1>
      <div class="seg" role="group"><button aria-pressed="${estado === 'abierta'}" data-f="abierta">Abiertos</button><button aria-pressed="${estado === 'resuelta'}" data-f="resuelta">Resueltos</button></div></div>
    <section class="panel"><ul class="list">${list.length ? list.map((i) => `
      <li><div class="d"><b>Hab. ${esc(i.room)}</b> ${i.blocks_room && i.status === 'abierta' ? '<span class="tag t-bloqueada">Bloquea</span>' : ''}<br>${esc(i.description)}
        <small>${hnShort(i.created_at)} ${hnTime(i.created_at)} · ${esc(i.created_by_name || '')}${i.status === 'resuelta' ? ` · resuelto por ${esc(i.resolved_by_name || '')}${i.resolution ? ': ' + esc(i.resolution) : ''}` : ''}</small></div>
        ${i.photo_key ? `<img class="thumb" data-photo="${i.id}" alt="Foto del problema">` : '<span></span>'}
        ${canResolve && i.status === 'abierta' ? `<button class="mini primary" data-resolve="${i.id}">Resuelto</button>` : '<span></span>'}</li>`).join('')
      : `<li class="empty" style="display:block">${estado === 'abierta' ? 'No hay problemas abiertos.' : 'Sin problemas resueltos todavía.'}</li>`}</ul></section>`;
  app.querySelectorAll('[data-f]').forEach((b) => { b.onclick = () => { LS.set('ch-issue-filter', b.dataset.f); render(); }; });
  app.querySelectorAll('[data-photo]').forEach(async (img) => {
    try {
      const res = await api('GET', `/api/issues/${img.dataset.photo}/photo`, undefined, { raw: true });
      img.src = URL.createObjectURL(await res.blob());
      img.onclick = () => sheet(`<img class="photo" style="max-height:70vh" src="${img.src}" alt=""><button class="btn ghost" id="c">Cerrar</button>`, () => { $('c').onclick = closeSheet; });
    } catch { img.alt = 'Foto no disponible'; }
  });
  app.querySelectorAll('[data-resolve]').forEach((b) => {
    b.onclick = () => sheet(`<h3>Marcar como resuelto</h3><label>¿Qué se hizo? (opcional)<input id="f-r"></label><div class="err" id="err"></div>
      <div class="row"><button class="btn ghost" id="c">Cancelar</button><button class="btn" id="ok">Resuelto</button></div>`, () => {
      $('c').onclick = closeSheet;
      $('ok').onclick = (e) => act(e.target, () => api('POST', `/api/issues/${b.dataset.resolve}/resolve`, { resolution: $('f-r').value }), 'Problema resuelto');
    });
  });
}

// ================= CONTABILIDAD =================
async function viewContabilidad(h) {
  const today = hnDate();
  const week = LS.get('ch-week-' + h.id, monday(today));
  const wk = week > monday(today) ? monday(today) : week;
  const end = addDays(wk, 6);
  const [fin, sales, pos, pending] = await Promise.all([
    api('GET', `/api/hotels/${h.id}/finance?from=${wk}&to=${end}`),
    api('GET', `/api/hotels/${h.id}/sales?from=${wk}&to=${end}`),
    h.allow_po ? api('GET', `/api/hotels/${h.id}/po`) : Promise.resolve([]),
    api('GET', `/api/hotels/${h.id}/pending`),
  ]);
  const [comm, cacc] = await Promise.all([
    api('GET', `/api/commissions?hotel=${h.id}&month=${today.slice(0, 7)}`).catch(() => null),
    api('GET', `/api/commissions/account?hotel=${h.id}`).catch(() => null),
  ]);
  const days = [...Array(7)].map((_, i) => addDays(wk, i));
  const live = sales.filter((s) => !s.voided_at && s.pay !== 'Pendiente'); // dinero recibido
  const pays = me.pay.filter((p) => p !== 'Pendiente' && (p !== 'Orden de compra' || h.allow_po));
  const cell = (d, p) => live.filter((s) => s.local_date === d && s.pay === p).reduce((a, s) => a + s.amount, 0);
  const dayTot = (d) => live.filter((s) => s.local_date === d).reduce((a, s) => a + s.amount, 0);
  const max = Math.max(1, ...days.map(dayTot));
  const isCur = wk === monday(today);
  const kind = (k) => fin.by_kind.find((x) => x.k === k) || { t: 0, n: 0 };
  const poState = { en_curso: ['t-ok', 'En curso'], facturar: ['t-warn', 'Hacer factura'], facturada: ['t-info', 'Facturada'], vencida_30: ['t-bad', '30 días sin cobrar'] };

  app.innerHTML = header({ hotel: h, view: 'contabilidad' }) + `
    <div class="weeknav">
      <button class="btn ghost" id="wp" aria-label="Semana anterior">‹</button>
      <strong>${parseD(wk).getUTCDate()} – ${hnShort(parseD(end))} ${parseD(end).getUTCFullYear()}</strong>
      <button class="btn ghost" id="wn" aria-label="Semana siguiente" ${isCur ? 'disabled' : ''}>›</button>
    </div>
    <button class="btn ghost" id="past">+ Registrar reserva de días anteriores</button>
    <div class="tiles">
      <div class="tile"><span>Total semana</span><b>${fmt(fin.total)}</b></div>
      <div class="tile"><span>Promedio diario</span><b>${fmt(isCur ? fin.total / (days.filter((d) => d <= today).length || 1) : fin.avg_day)}</b></div>
      <div class="tile"><span>Noches vendidas</span><b>${fin.nights}</b></div>
      <div class="tile ${fin.pending_balance ? 's-por_limpiar' : ''}"><span>Por cobrar</span><b>${fmt(fin.pending_balance)}</b></div>
      ${h.allow_hourly ? `<div class="tile"><span>Por hora</span><b>${kind('hora').n}</b></div>` : ''}
      <div class="tile"><span>Extras</span><b>${fmt(kind('extra').t)}</b></div>
    </div>
    ${fin.taxes ? `<section class="panel">
      <div class="sec-head"><h2>Impuestos incluidos</h2><span class="hint">Sobre ${fmt(fin.total)} recibidos</span></div>
      <div class="kpis"><div><span>Venta sin impuestos</span><b>${fmt2(fin.taxes.base)}</b></div>
        <div><span>ISV ${fin.taxes.isv_pct}%</span><b>${fmt2(fin.taxes.isv)}</b></div>
        <div><span>Turismo ${fin.taxes.tourism_pct}%</span><b>${fmt2(fin.taxes.tourism)}</b></div></div>
    </section>` : ''}
    ${paypalPanel(fin.paypal)}
    ${cacc && cacc.people.length ? `<section class="panel"><div class="sec-head"><h2>Comisiones: lo que debes (todos los meses)</h2><b>${fmt(cacc.total_balance)}</b></div>
      <p class="hint" style="margin-top:-6px">Cada persona con sus meses (los anteriores a la app incluidos), lo pagado y lo que falta. Registra cada pago aquí y saca su constancia.</p>
      ${accountCards(cacc)}${me.user.is_owner ? '<a class="btn ghost" href="#/comisiones">Ver todo en Comisiones de reservas →</a>' : ''}</section>` : ''}
    ${comm && comm.people.length ? `<section class="panel"><div class="sec-head"><h2>Comisiones de ${monthName(comm.month)}</h2><b>${fmt(comm.to_pay)} por pagar</b></div>${commissionCards(comm, false)}</section>` : ''}
    ${fin.by_company.length ? `<section class="panel"><h2>Por empresa</h2><ul class="list">${fin.by_company.map((c) => `<li><div class="d">${esc(c.k)}<small>${c.nights} noche${c.nights === 1 ? '' : 's'} · ${c.n} registro${c.n > 1 ? 's' : ''}</small></div><span class="m">${fmt(c.t)}</span><span></span></li>`).join('')}</ul></section>` : ''}
    ${pendingPanel(pending)}
    ${h.allow_po ? `<section class="panel">
      <div class="sec-head"><h2>Órdenes de compra pendientes</h2><span class="hint">${pos.length} · ${fmt(pos.reduce((a, p) => a + p.amount, 0))}</span></div>
      <p class="hint">Aviso para facturar a los 15 días de la reserva y alerta a los 30 días si sigue sin cobrar.</p>
      <ul class="list po">${pos.length ? pos.map((p) => `<li><div class="d">#${esc(p.po)} · ${esc(p.concept)}<small>${hnShort(parseD(p.local_date))} · hace ${p.days} día${p.days === 1 ? '' : 's'} · <span class="tag ${poState[p.estado][0]}">${poState[p.estado][1]}</span></small></div>
        <span class="m">${fmt(p.amount)}</span><span class="acts">${p.po_invoiced_at ? '' : `<button class="mini" data-po="${p.id}" data-a="facturada">Facturada</button>`}<button class="mini primary" data-po="${p.id}" data-a="cobrada">Cobrada</button></span></li>`).join('')
        : '<li class="empty" style="display:block">No hay órdenes de compra pendientes.</li>'}</ul>
    </section>` : ''}
    <section class="panel">
      <h2>Ingresos por día</h2>
      <div class="bars">${days.map((d, i) => { const t = dayTot(d); return `<div class="bar ${d === today ? 'today' : ''} ${d > today ? 'future' : ''}"><span class="v">${t ? fmtShort(t) : ''}</span><div class="col" style="height:${Math.max(1.5, (t / max) * 100)}%"></div><span class="lb">${DOW[i]}</span></div>`; }).join('')}</div>
    </section>
    <section class="panel">
      <div class="sec-head"><h2>Control semanal</h2><button class="mini" id="csv" ${sales.length ? '' : 'disabled'}>Descargar CSV</button></div>
      <div class="tablewrap"><table>
        <thead><tr><th>Día</th>${pays.map((p) => `<th>${p === 'Orden de compra' ? 'O. compra' : p}</th>`).join('')}<th>Total</th></tr></thead>
        <tbody>${days.map((d, i) => `<tr class="${d === today ? 'is-today' : ''}"><td>${DOW[i]} ${parseD(d).getUTCDate()}</td>${pays.map((p) => { const v = cell(d, p); return `<td>${v ? fmt(v) : '–'}</td>`; }).join('')}<td><b>${dayTot(d) ? fmt(dayTot(d)) : '–'}</b></td></tr>`).join('')}</tbody>
        <tfoot><tr><td>Semana</td>${pays.map((p) => `<td>${fmt(days.reduce((a, d) => a + cell(d, p), 0))}</td>`).join('')}<td>${fmt(fin.total)}</td></tr></tfoot>
      </table></div>
    </section>
    <section class="panel">
      <h2>Por recepcionista</h2>
      <ul class="list">${fin.by_user.length ? fin.by_user.map((u) => `<li><div class="d">${esc(u.k)}<small>${u.n} movimiento${u.n > 1 ? 's' : ''}</small></div><span class="m">${fmt(u.t)}</span><span></span></li>`).join('') : '<li class="empty" style="display:block">Sin registros esta semana.</li>'}</ul>
    </section>
    <section class="panel">
      <div class="sec-head"><h2>Movimientos</h2><span class="hint">Anular deja el registro tachado</span></div>
      <ul class="list">${days.slice().reverse().filter((d) => sales.some((s) => s.local_date === d)).map((d) => `<li class="dayh">${DOW[(parseD(d).getUTCDay() + 6) % 7]} ${parseD(d).getUTCDate()} · ${fmt(dayTot(d))}</li>` + sales.filter((s) => s.local_date === d).map((s) => saleRow(s, true)).join('')).join('') || '<li class="empty" style="display:block">No hay movimientos en esta semana.</li>'}</ul>
    </section>`;

  $('wp').onclick = () => { LS.set('ch-week-' + h.id, addDays(wk, -7)); render(); };
  $('wn').onclick = () => { LS.set('ch-week-' + h.id, addDays(wk, 7)); render(); };
  app.querySelectorAll('[data-po]').forEach((b) => { b.onclick = () => act(b, () => api('POST', `/api/sales/${b.dataset.po}/po`, { action: b.dataset.a }), b.dataset.a === 'cobrada' ? 'Orden cobrada' : 'Orden facturada'); });
  bindPending(h, pending);
  bindProofs();
  $('past').onclick = () => pastStaySheet(h);
  bindVoid(h);
  bindPaypal(fin.paypal);
  if (comm) bindCommissionCards(comm, () => viewContabilidad(h));
  if (cacc) bindAccountCards(cacc, () => viewContabilidad(h));
  $('csv').onclick = () => {
    const q = (v) => `"${String(v ?? '').replace(/"/g, '""')}"`;
    const rows = [['Hotel', 'Fecha', 'Hora', 'Concepto', 'Habitación', 'Noches', 'Horas', 'Forma de pago', 'Orden de compra', 'Monto', 'Registrado por', 'Estado', 'Motivo anulación']]
      .concat(sales.slice().sort((a, b) => a.ts - b.ts).map((s) => [h.name, s.local_date, hnTime(s.ts), s.concept, s.room || '', s.nights || '', s.hours || '', s.pay, s.po || '', s.amount, s.by_name || '', s.voided_at ? 'Anulado' : 'Válido', s.void_reason || '']));
    const blob = new Blob(['﻿' + rows.map((r) => r.map(q).join(',')).join('\n')], { type: 'text/csv;charset=utf-8' });
    const a = document.createElement('a');
    a.href = URL.createObjectURL(blob); a.download = `ventas-${h.id}-semana-${wk}.csv`; a.click();
    setTimeout(() => URL.revokeObjectURL(a.href), 5000);
  };
}

// ================= AVISOS =================
async function viewAvisos() {
  const list = await api('GET', '/api/notifications');
  app.innerHTML = header({ title: 'Avisos' }) + `
    <div class="sec-head"><h1>Avisos</h1>${list.some((n) => !n.read_at) ? '<button class="mini" id="read">Marcar todo como leído</button>' : ''}</div>
    <section class="panel"><ul class="list">${list.length ? list.map((n) => `<li><div class="d">${n.read_at ? '' : '<span class="tag t-warn">Nuevo</span> '}<b>${esc(n.title)}</b><small>${esc(n.body)} · ${hnShort(n.created_at)} ${hnTime(n.created_at)}</small></div><a class="mini" href="${esc(n.url || '#/')}">Ver</a><span></span></li>`).join('')
      : '<li class="empty" style="display:block">Aún no tienes avisos.</li>'}</ul></section>`;
  if ($('read')) $('read').onclick = async () => { await api('POST', '/api/notifications/read'); unread = 0; render(); };
  if (unread) { api('POST', '/api/notifications/read').then(() => { unread = 0; }).catch(() => {}); }
}

// ================= AVISOS PUSH =================
async function pushEnabled() {
  try {
    if (!('serviceWorker' in navigator) || !('PushManager' in window)) return true; // no aplica: no molestar
    const reg = await navigator.serviceWorker.ready;
    return !!(await reg.pushManager.getSubscription()) && Notification.permission === 'granted';
  } catch { return true; }
}
async function enablePush() {
  if (!('serviceWorker' in navigator) || !('PushManager' in window)) {
    throw new Error(isIOS() ? 'En iPhone primero agrega la app a la pantalla de inicio y ábrela desde ahí.' : 'Este navegador no permite avisos.');
  }
  if (!me.vapidPublicKey) throw new Error('Los avisos aún no están configurados en el servidor.');
  const perm = await Notification.requestPermission();
  if (perm !== 'granted') throw new Error('No diste permiso para avisos. Puedes activarlo en los ajustes del navegador.');
  const reg = await navigator.serviceWorker.ready;
  let sub = await reg.pushManager.getSubscription();
  if (!sub) sub = await reg.pushManager.subscribe({ userVisibleOnly: true, applicationServerKey: unb64u(me.vapidPublicKey) });
  await api('POST', '/api/push/subscribe', { endpoint: sub.endpoint });
  toast('Avisos activados en este dispositivo');
}
const isIOS = () => /iPhone|iPad|iPod/.test(navigator.userAgent);
const isStandalone = () => matchMedia('(display-mode: standalone)').matches || navigator.standalone;

// ---------------- Instalar la app ----------------
let installEvt = null;
window.addEventListener('beforeinstallprompt', (e) => { e.preventDefault(); installEvt = e; });
function installBanner() {
  if (isStandalone() || LS.get('ch-install-hide', false)) return '';
  const msg = isIOS() ? 'Instala la app en tu iPhone para abrirla como cualquier otra.' : 'Descarga la app en este teléfono (Samsung / Android) para abrirla como cualquier otra.';
  return `<div class="banner info" id="inst"><span>${msg}</span><span class="row" style="flex:0 0 auto"><button class="mini primary" id="instBtn">${isIOS() ? 'Cómo instalar' : 'Descargar'}</button><button class="mini" id="instHide">Ocultar</button></span></div>`;
}
function bindInstall() {
  if ($('instHide')) $('instHide').onclick = () => { LS.set('ch-install-hide', true); $('inst').remove(); };
  if ($('instBtn')) $('instBtn').onclick = installGuide;
}
// Instalar como aplicación: en Android (Chrome) se instala directo como app; en Samsung Internet y otros, se guía paso a paso.
const isSamsung = () => /SamsungBrowser/i.test(navigator.userAgent);
const isInApp = () => /FBAN|FBAV|Instagram|WhatsApp|Line\/|; wv\)/i.test(navigator.userAgent);
async function installGuide() {
  if (installEvt) {
    installEvt.prompt();
    const r = await installEvt.userChoice;
    installEvt = null;
    if (r.outcome === 'accepted') toast('Listo: la app quedó instalada. Búscala como "Hoteles" en tus aplicaciones.');
    return;
  }
  const url = location.origin + location.pathname;
  const steps = isIOS()
    ? ['Abre este enlace en <b>Safari</b>.', 'Toca el botón <b>Compartir</b> (cuadro con flecha hacia arriba).', 'Elige <b>"Agregar a pantalla de inicio"</b> y toca <b>Agregar</b>.']
    : isInApp()
      ? ['Este enlace se abrió dentro de otra app (WhatsApp, Facebook…). Ahí no se puede instalar.', 'Toca los <b>tres puntos ⋮</b> y elige <b>"Abrir en el navegador"</b> (o copia el enlace y pégalo en <b>Chrome</b>).', 'Ya en Chrome, vuelve a tocar <b>"Descargar la app"</b>.']
      : isSamsung()
        ? ['Toca el menú <b>≡</b> (abajo a la derecha).', 'Elige <b>"Agregar página a"</b> → <b>"Pantalla de inicio"</b> (en algunas versiones dice <b>"Instalar"</b> o aparece un ícono ⬇ en la barra de dirección).', 'Toca <b>Agregar</b>. La app "Hoteles" queda en tu pantalla y en tus aplicaciones.']
        : ['Abre este enlace en <b>Google Chrome</b>.', 'Toca los <b>tres puntos ⋮</b> (arriba a la derecha).', 'Elige <b>"Instalar aplicación"</b> (o "Agregar a pantalla principal" → <b>Instalar</b>).', 'La app "Hoteles" queda instalada como cualquier otra: con su ícono, en el cajón de aplicaciones y sin barra del navegador.'];
  sheet(`<h3>Descargar la app</h3>
    <p class="hint">Funciona en Samsung y en cualquier Android (también en iPhone). No ocupa casi espacio y se actualiza sola.</p>
    <ol class="steps">${steps.map((t) => `<li>${t}</li>`).join('')}</ol>
    <label>Enlace de la app<input id="appUrl" readonly value="${esc(url)}"></label>
    <div class="row"><button class="btn ghost" id="copyUrl">Copiar enlace</button>${navigator.share ? '<button class="btn ghost" id="shareUrl">Compartir</button>' : ''}</div>
    <div class="row"><button class="btn" id="c">Entendido</button></div>`, () => {
    $('c').onclick = closeSheet;
    $('copyUrl').onclick = async () => { try { await navigator.clipboard.writeText(url); toast('Enlace copiado'); } catch { $('appUrl').select(); } };
    if ($('shareUrl')) $('shareUrl').onclick = () => navigator.share({ title: 'Control de Hoteles', text: 'Instala la app de los hoteles', url }).catch(() => {});
  });
}

// ================= AJUSTES =================
async function viewAjustes() {
  const [keys, pushOn, tokens] = await Promise.all([
    api('GET', '/api/auth/passkeys'),
    pushEnabled(),
    me.user.is_owner ? api('GET', '/api/tokens') : Promise.resolve([]),
  ]);
  const roles = me.hotels.map((h) => `${esc(h.name)}: ${h.roles.map((r) => roleLabel[r]).join(', ')}`).join('<br>');
  app.innerHTML = header({ title: 'Ajustes' }) + `
    <h1>Ajustes</h1>
    <section class="panel">
      <h2>${esc(me.user.name)}</h2>
      <p class="hint">${esc(me.user.email)}${me.user.is_owner ? ' · Dueño' : ''}</p>
      <p class="hint">${me.user.is_owner ? 'Acceso a todos los hoteles.' : roles}</p>
    </section>
    <section class="panel">
      <h2>Apariencia</h2>
      <div class="seg" role="group" aria-label="Apariencia">${[['auto', 'Automático'], ['light', 'Claro'], ['dark', 'Oscuro']].map(([k, l]) => `<button type="button" data-theme-pick="${k}" aria-pressed="${LS.get('ch-theme', 'auto') === k}">${l}</button>`).join('')}</div>
      <p class="hint">Automático sigue el modo claro u oscuro del teléfono.</p>
    </section>
    <section class="panel">
      <h2>Huella o Face ID</h2>
      <p class="hint">Entra sin escribir códigos. Cada dispositivo se activa por separado.</p>
      <ul class="list">${keys.map((k) => `<li><div class="d">${esc(k.label || 'Dispositivo')}<small>Activada ${hnShort(k.created_at)}${k.last_used_at ? ' · último uso ' + hnShort(k.last_used_at) : ''}</small></div><span></span><button class="mini" data-delkey="${esc(k.id)}">Quitar</button></li>`).join('') || '<li class="empty" style="display:block">Ningún dispositivo activado.</li>'}</ul>
      ${window.PublicKeyCredential ? '<button class="btn" id="addKey">Activar en este dispositivo</button>' : '<p class="hint">Este navegador no permite huella o Face ID.</p>'}
    </section>
    <section class="panel">
      <h2>Avisos</h2>
      <p class="hint">${pushOn ? 'Los avisos están activados en este dispositivo.' : 'Recibe avisos de habitaciones por limpiar, problemas y órdenes de compra.'}${isIOS() && !isStandalone() ? ' En iPhone, primero instala la app en la pantalla de inicio.' : ''}</p>
      <div class="row">${pushOn ? '<button class="btn ghost" id="testPush">Enviar aviso de prueba</button>' : '<button class="btn" id="push">Activar avisos</button>'}</div>
    </section>
    ${me.user.is_owner ? `
    <section class="panel">
      <h2>Hoteles</h2>
      ${me.hotels.map((h) => `<fieldset class="panel" style="gap:10px"><legend class="eyebrow">${esc(h.name)}</legend>
        <div class="row"><label>Hora de salida<input type="time" id="co-${h.id}" value="${esc(h.checkout_time)}"></label>
          <label>Precio general por noche (L)<input type="number" id="rt-${h.id}" value="${h.default_rate}" inputmode="decimal"></label></div>
        <label>Tarifas para clientes (una por línea: Tipo = precio; deja el precio vacío si se acuerda en el momento)<textarea id="rates-${h.id}" rows="3" placeholder="Doble = 1550">${esc(Object.entries(h.rates || {}).map(([k, v]) => `${k} = ${v ?? ''}`).join('\n'))}</textarea></label>
        <label>Tarifas para empresas de crédito<textarea id="crates-${h.id}" rows="3" placeholder="Sencilla = 1400">${esc(Object.entries(h.company_rates || {}).map(([k, v]) => `${k} = ${v}`).join('\n'))}</textarea></label>
        <label>Empresas con crédito (separadas por coma)<input id="comp-${h.id}" value="${esc((h.companies || []).join(', '))}"></label>
        <div class="row"><label>ISV incluido (%)<input type="number" id="isv-${h.id}" value="${h.tax_isv}" inputmode="decimal"></label>
          <label>Turismo incluido (%)<input type="number" id="tur-${h.id}" value="${h.tax_tourism}" inputmode="decimal"></label></div>
        <label class="check"><input type="checkbox" id="cln-${h.id}" ${h.cleaning !== 0 ? 'checked' : ''}> Control de limpieza (al salir el huésped la habitación queda "por limpiar" y se avisa a limpieza)</label>
        <label class="check"><input type="checkbox" id="gd-${h.id}" ${h.guest_docs ? 'checked' : ''}> Pedir cédula y firma del huésped en cada reserva</label>
        <label class="check"><input type="checkbox" id="cp-${h.id}" ${h.clean_photos ? 'checked' : ''}> Limpieza: pedir 3 fotos (baño, lavatrastos y cuarto) y comentario al terminar</label>
        <button class="btn ghost" data-savehotel="${h.id}">Guardar ${esc(h.name.replace('Hostal ', ''))}</button></fieldset>`).join('')}
    </section>
    <section class="panel">
      <h2>Conexión con Claude (MCP)</h2>
      <p class="hint">Crea un token para consultar ocupación, finanzas, órdenes de compra y problemas desde Claude. Es de solo lectura. Trátalo como una contraseña.</p>
      <ul class="list">${tokens.map((t) => `<li><div class="d">${esc(t.label)}<small>Creado ${hnShort(t.created_at)}${t.last_used_at ? ' · usado ' + hnShort(t.last_used_at) : ''}</small></div><span></span><button class="mini" data-deltok="${esc(t.id)}">Revocar</button></li>`).join('') || '<li class="empty" style="display:block">Sin tokens.</li>'}</ul>
      <button class="btn ghost" id="newTok">Crear token para Claude</button>
    </section>` : ''}
    <section class="panel">
      ${installBanner() || '<p class="hint">La app ya está instalada en este dispositivo.</p>'}
      <div class="row" style="align-items:center"><p class="hint" style="flex:1 1 auto">Versión ${esc(self.APP_CONFIG?.VERSION || 'local')}</p><button class="btn ghost" id="upd" style="flex:0 0 auto">Buscar actualización</button></div>
      <button class="btn warn" id="logout">Cerrar sesión</button>
    </section>`;
  bindInstall();
  if ($('addKey')) $('addKey').onclick = async () => { try { await passkeyRegister(); toast('Huella o Face ID activada'); render(); } catch (e) { toast(e.message); } };
  app.querySelectorAll('[data-delkey]').forEach((b) => { b.onclick = async () => { await api('DELETE', `/api/auth/passkeys/${encodeURIComponent(b.dataset.delkey)}`); LS.del('ch-passkey'); render(); }; });
  if ($('push')) $('push').onclick = () => enablePush().then(render).catch((e) => toast(e.message));
  if ($('testPush')) $('testPush').onclick = () => api('POST', '/api/notifications/test').then(() => toast('Aviso de prueba enviado')).catch((e) => toast(e.message));
  app.querySelectorAll('[data-savehotel]').forEach((b) => {
    b.onclick = async () => {
      const id = b.dataset.savehotel;
      const parseRates = (txt) => {
        const o = {};
        txt.split('\n').forEach((l) => { const m = l.match(/^\s*(.+?)\s*[=:]\s*([\d.,]*)\s*$/); if (m) o[m[1]] = m[2] ? Number(m[2].replace(/,/g, '')) : null; });
        return o;
      };
      const rates = parseRates($('rates-' + id).value);
      const company_rates = parseRates($('crates-' + id).value);
      const companies = $('comp-' + id).value.split(',').map((x) => x.trim()).filter(Boolean);
      try {
        await api('PATCH', `/api/hotels/${id}`, { checkout_time: $('co-' + id).value, default_rate: +$('rt-' + id).value, rates, company_rates, companies, tax_isv: +$('isv-' + id).value, tax_tourism: +$('tur-' + id).value, cleaning: $('cln-' + id).checked, guest_docs: $('gd-' + id).checked, clean_photos: $('cp-' + id).checked });
        me = null; toast('Hotel actualizado'); render();
      }
      catch (e) { toast(e.message); }
    };
  });
  if ($('newTok')) $('newTok').onclick = async () => {
    const t = await api('POST', '/api/tokens', { label: 'Claude' });
    const url = `${API}/mcp/${t.token}`;
    sheet(`<h3>Token creado</h3><p>Cópialo ahora; no se vuelve a mostrar.</p>
      <p class="hint">Dirección para agregar como conector personalizado en Claude:</p><div class="code-box" id="tk">${esc(url)}</div>
      <div class="row"><button class="btn" id="copy">Copiar</button><button class="btn ghost" id="c">Cerrar</button></div>`, () => {
      $('c').onclick = () => { closeSheet(); render(); };
      $('copy').onclick = () => navigator.clipboard.writeText(url).then(() => toast('Copiado')).catch(() => toast('Mantén presionado el texto para copiarlo'));
    });
  };
  app.querySelectorAll('[data-deltok]').forEach((b) => { b.onclick = async () => { await api('DELETE', `/api/tokens/${b.dataset.deltok}`); render(); }; });
  $('logout').onclick = () => logout(true);
  $('upd').onclick = () => { toast('Buscando actualización…'); checkForUpdate(); };
}

// ================= USUARIOS (dueño) =================
// ---------------- Historial de reservas (solo gerencia) ----------------
const HIST_PERIODS = [['hoy', 'Hoy'], ['7', '7 días'], ['30', '30 días'], ['mes', 'Este mes'], ['mes_ant', 'Mes ant.']];
const HIST_STATUS = [['', 'Todas'], ['en_curso', 'En curso'], ['salio', 'Salieron'], ['reporte', 'Papel'], ['cancelada', 'Canceladas']];
const HIST_TAG = { en_curso: ['t-info', 'En curso'], salio: ['t-ok', 'Salió'], reporte: ['', 'Reporte en papel'], cancelada: ['t-bad', 'Cancelada'] };
const whoReg = (s) => s.created_by_name || (s.created_by ? 'Usuario eliminado' : 'Reporte en papel' + (s.paper_by ? ` · ${s.paper_by}` : ''));
function histRange(k) {
  const t = hnDate();
  if (k === 'hoy') return [t, t];
  if (k === '7') return [addDays(t, -6), t];
  if (k === '30') return [addDays(t, -29), t];
  return periodRange(k);
}
async function viewHistorial() {
  const f = LS.get('ch-hist', { hotel: 'all', period: '30', status: '', q: '' });
  const [from, to] = histRange(f.period);
  const qs = new URLSearchParams({ hotel: f.hotel, from, to, status: f.status, q: f.q });
  const d = await api('GET', '/api/history?' + qs);
  const hotels = me.hotels;
  const days = new Map();
  for (const s of d.items) { const k = hnDate(s.check_in_at); if (!days.has(k)) days.set(k, []); days.get(k).push(s); }
  app.innerHTML = header({ global: true, view: '#/historial', title: 'Gerencia' }) + `
    <h1 class="page-title">Historial de reservas</h1>
    <div class="seg" role="group" aria-label="Hotel">${[['all', 'Todos'], ...hotels.map((h) => [h.id, h.name.replace('Hostal ', '')])].map(([k, l]) => `<button data-hh="${k}" aria-pressed="${f.hotel === k}">${esc(l)}</button>`).join('')}</div>
    <div class="seg period hist" role="group" aria-label="Período">${HIST_PERIODS.map(([k, l]) => `<button data-hp="${k}" aria-pressed="${f.period === k}">${l}</button>`).join('')}</div>
    <div class="seg period hist" role="group" aria-label="Estado">${HIST_STATUS.map(([k, l]) => `<button data-hs="${k}" aria-pressed="${f.status === k}">${l}</button>`).join('')}</div>
    <label class="search"><input id="hq" type="search" placeholder="Buscar huésped, habitación, empresa o quién registró" value="${esc(f.q)}" autocomplete="off"></label>
    <section class="panel">
      <div class="kpis">
        <div><span>Reservas</span><b>${d.totals.count}</b></div>
        <div><span>Noches</span><b>${d.totals.nights}</b></div>
        <div><span>Cobrado</span><b>${fmt(d.totals.total)}</b></div>
        <div><span>Canceladas</span><b>${d.totals.cancelled}</b></div>
      </div>
      <p class="hint">${hnShort(parseD(d.from))} – ${hnShort(parseD(d.to))}${d.items.length >= 500 ? ' · se muestran las 500 más recientes' : ''}</p>
    </section>
    ${d.by_user.length ? `<section class="panel"><h2>Quién registró</h2><ul class="list">${d.by_user.map((u) => `
      <li><div class="d">${esc(u.name)}<small>${u.count} reserva${u.count === 1 ? '' : 's'}</small></div><span class="m">${fmt(u.total)}</span></li>`).join('')}</ul></section>` : ''}
    ${d.items.length ? [...days.entries()].map(([day, list]) => `<section class="panel"><h2 style="text-transform:capitalize">${hnDay(parseD(day))}</h2>
      <ul class="list">${list.map((s) => {
        const tag = HIST_TAG[s.status];
        const out = s.status === 'cancelada' ? 'cancelada ' + hnShort(s.checked_out_at) : s.kind === 'hora' ? `${s.hours} h` : `→ ${hnShort(s.checked_out_at || s.due_out_at)} · ${s.nights} noche${s.nights === 1 ? '' : 's'}`;
        return `<li class="tap" data-hist="${s.id}"><div class="d"><b>Hab. ${esc(s.room)}</b> · ${esc(s.guest)} <span class="tag ${tag[0]}">${tag[1]}</span>
          <small>${f.hotel === 'all' ? esc(s.hotel_name.replace('Hostal ', '')) + ' · ' : ''}${hnTime(s.check_in_at)} ${out}${s.extensions ? ` · ${s.extensions} extensión${s.extensions > 1 ? 'es' : ''}` : ''}${s.company ? ' · ' + esc(s.company) : ''}</small>
          <small>Registró: <b>${esc(whoReg(s))}</b>${s.pays ? ' · ' + esc(s.pays.split(',').join(', ')) : ''}${s.usd ? ` · US$ ${usdFmt(s.usd)}` : ''}${s.pending > 0 ? ` · debe ${fmt(s.pending)}` : ''}</small></div>
          <span class="m">${s.status === 'cancelada' ? '—' : fmt(s.total)}</span></li>`;
      }).join('')}</ul></section>`).join('') : '<section class="panel"><p class="hint">No hay reservas con esos filtros.</p></section>'}`;
  const save = (patch) => { LS.set('ch-hist', { ...f, ...patch }); viewHistorial(); };
  app.querySelectorAll('[data-hh]').forEach((b) => { b.onclick = () => save({ hotel: b.dataset.hh }); });
  app.querySelectorAll('[data-hp]').forEach((b) => { b.onclick = () => save({ period: b.dataset.hp }); });
  app.querySelectorAll('[data-hs]').forEach((b) => { b.onclick = () => save({ status: b.dataset.hs }); });
  let tq; $('hq').oninput = () => { clearTimeout(tq); tq = setTimeout(() => save({ q: $('hq').value.trim() }), 450); };
  if (f.q) { const i = $('hq'); i.focus(); i.setSelectionRange(i.value.length, i.value.length); }
  app.querySelectorAll('[data-hist]').forEach((li) => { li.onclick = () => historySheet(+li.dataset.hist); });
}
const LOG_LABEL = {
  entrada: 'Registró la entrada', extension: 'Extendió la estadía', salida: 'Registró la salida', cancelacion: 'Canceló la reserva',
  edicion_estadia: 'Cambió las fechas', cambio_pago: 'Cambió la forma de pago', anulacion: 'Anuló un cobro', pago: 'Registró un pago',
  paypal_dolares: 'Ajustó PayPal', reserva_anterior: 'Registró como reserva de días anteriores', pago_pendiente: 'Registró un pago', marcada_sucia: 'Marcó la habitación sucia',
};
async function historySheet(id) {
  const d = await api('GET', '/api/history/' + id);
  const s = d.stay;
  const tag = HIST_TAG[s.checkout_mode === 'cancelada' ? 'cancelada' : !s.checked_out_at ? 'en_curso' : s.checkout_mode === 'historico' ? 'reporte' : 'salio'];
  sheet(`<h3>Hab. ${esc(s.room)} · ${esc(s.guest)}</h3>
    <p><span class="tag ${tag[0]}">${tag[1]}</span> ${esc(s.hotel_name)}${s.company ? ' · ' + esc(s.company) : ''}${s.room_type ? ' · ' + esc(s.room_type) : ''}</p>
    <ul class="list">
      <li><div class="d">Registró<small>${hnShort(s.check_in_at)} ${hnTime(s.check_in_at)}</small></div><span class="m">${esc(whoReg(s))}</span></li>
      <li><div class="d">Entrada</div><span class="m">${hnDay(s.check_in_at)}, ${hnTime(s.check_in_at)}</span></li>
      <li><div class="d">${s.checked_out_at ? (s.checkout_mode === 'cancelada' ? 'Cancelada' : 'Salió') : 'Sale'}<small>${s.checkout_mode && s.checkout_mode !== 'cancelada' ? esc({ automatica: 'automática', manual: 'manual', historico: 'reporte en papel' }[s.checkout_mode] || s.checkout_mode) : ''}</small></div><span class="m">${hnDay(s.checked_out_at || s.due_out_at)}, ${hnTime(s.checked_out_at || s.due_out_at)}</span></li>
      <li><div class="d">Duración</div><span class="m">${s.kind === 'hora' ? s.hours + ' h' : s.nights + ' noche' + (s.nights === 1 ? '' : 's')}</span></li>
    </ul>
    ${d.docs && d.docs.length ? `<h3 style="font-size:17px;margin-top:8px">Soportes (cédula y firma)</h3><div class="docs-view" id="hdocs"></div>` : ''}
    <h3 style="font-size:17px;margin-top:8px">Cobros</h3>
    <ul class="list">${d.sales.map((x) => `<li class="${x.voided_at ? 'void' : ''}"><div class="d">${esc(x.kind === 'abono' ? 'Pago de pendiente' : x.concept)}
      <small>${hnShort(parseD(x.local_date))} · ${esc(x.pay)}${x.usd_amount != null ? ` US$ ${usdFmt(x.usd_amount)}` : ''}${x.nights ? ` · ${x.nights} noche${x.nights === 1 ? '' : 's'}` : ''} · ${esc(x.created_by_name || 'Reporte en papel')}</small>
      ${x.voided_at ? `<small>Anulado por ${esc(x.voided_by_name || '—')}: ${esc(x.void_reason || '')}</small>` : ''}</div>
      <span class="m">${fmt(x.amount)}</span></li>`).join('') || '<li><div class="d">Sin cobros</div></li>'}</ul>
    ${d.log.length ? `<h3 style="font-size:17px;margin-top:8px">Lo que pasó</h3><ul class="list">${d.log.map((a) => {
      let det = ''; try { const j = JSON.parse(a.detail || '{}'); det = j.reason || j.motivo || (j.ahora && typeof j.ahora === 'string' ? j.ahora : '') || (j.ahora && j.ahora.salida ? `${j.ahora.entrada} → ${j.ahora.salida}` : ''); } catch { /* */ }
      return `<li><div class="d">${esc(LOG_LABEL[a.action] || a.action)}${det ? `<small>${esc(det)}</small>` : ''}</div><span class="m" style="font-size:14px">${esc(a.user_name || 'Sistema')}<br><small>${hnShort(a.ts)} ${hnTime(a.ts)}</small></span></li>`;
    }).join('')}</ul>` : ''}
    <div class="row"><button class="btn ghost" id="c">Cerrar</button>${s.checkout_mode !== 'cancelada' ? '<button class="btn" id="hfix">Corregir reserva</button>' : ''}</div>`, () => {
    $('c').onclick = closeSheet;
    if ($('hfix')) $('hfix').onclick = () => { const h = (me.hotels || []).find((x) => x.id === s.hotel_id) || { id: s.hotel_id, checkout_time: '11:00' }; editStayById(h, s.id, () => historySheet(id)); };
    if (d.docs && d.docs.length) loadDocImages($('hdocs'), d.docs.map((x) => ({ ...x, label: { cedula_frente: 'Cédula (frente)', cedula_reverso: 'Cédula (reverso)', firma: 'Firma' }[x.kind] })));
  });
}

// ---- Buscar clientes conocidos al escribir el nombre (recepción) ----
function guestPicker(h, nameId, phoneId, coId) {
  const inp = $(nameId), box = $(nameId + '-s');
  let t, seq = 0;
  inp.addEventListener('input', () => {
    delete inp.dataset.gid;
    clearTimeout(t);
    const q = inp.value.trim();
    if (q.length < 2) { box.innerHTML = ''; return; }
    t = setTimeout(async () => {
      const my = ++seq;
      let list = [];
      try { list = await api('GET', `/api/hotels/${h.id}/guests?q=${encodeURIComponent(q)}`); } catch { /* sin conexión: se escribe a mano */ }
      if (my !== seq) return;
      box.innerHTML = list.map((g, i) => `<button type="button" data-gi="${i}"><b>${esc(g.name)}</b><small>${[g.phone, g.company, g.visits ? `${g.visits} visita${g.visits === 1 ? '' : 's'}` : '', g.last_date ? 'última ' + hnShort(parseD(g.last_date)) : ''].filter(Boolean).map(esc).join(' · ')}</small></button>`).join('');
      box.querySelectorAll('[data-gi]').forEach((b) => {
        b.onclick = () => {
          const g = list[+b.dataset.gi];
          inp.value = g.name; inp.dataset.gid = g.id;
          if (g.phone && !$(phoneId).value) $(phoneId).value = g.phone;
          if (g.company && !$(coId).value) { $(coId).value = g.company; $(coId).dispatchEvent(new Event('input')); $(coId).dispatchEvent(new Event('change')); }
          box.innerHTML = `<p class="hint">Cliente conocido${g.visits ? ` · ${g.visits} visita${g.visits === 1 ? '' : 's'}` : ''} ✓</p>`;
        };
      });
    }, 250);
  });
}

// ---------------- Clientes (solo gerencia) ----------------
const HOTEL_SHORT = (id) => (me.hotels.find((h) => h.id === id)?.name || id).replace('Hostal ', '');
// ---------------- Eventos privados: lista de invitados y control de ingreso ----------------
const evState = { q: '', filter: 'todos' };
async function viewEventos() {
  const list = await api('GET', '/api/events');
  const owner = me.user.is_owner;
  app.innerHTML = header({ global: owner, view: '#/eventos', title: 'Eventos' }) + `
    <h1 class="page-title">Eventos</h1>
    ${owner ? '<button class="btn" id="newev">+ Nuevo evento</button>' : ''}
    <section class="panel">${list.length ? `<ul class="list">${list.map((e) => `<li class="tap" data-ev="${e.id}"><div class="d"><b>${esc(e.name)}</b>
      <small>${e.event_date ? longDate(e.event_date) + ' · ' : ''}${e.guests} invitado${e.guests === 1 ? '' : 's'} · ${e.arrived} entraron</small></div>
      <span class="m">${e.guests ? Math.round(e.arrived / e.guests * 100) + '%' : ''}</span></li>`).join('')}</ul>` : '<p class="hint">No hay eventos.</p>'}</section>`;
  app.querySelectorAll('[data-ev]').forEach((li) => { li.onclick = () => go('#/eventos/' + li.dataset.ev); });
  if ($('newev')) $('newev').onclick = () => eventSheet(null);
}
function eventSheet(ev) {
  sheet(`<h3>${ev ? 'Editar evento' : 'Nuevo evento'}</h3>
    <label>Nombre<input id="ev-n" maxlength="120" value="${esc(ev?.name || '')}" placeholder="Ej. Rave Abelardo"></label>
    <label>Fecha (opcional)<input id="ev-d" type="date" value="${ev?.event_date || ''}"></label>
    <div class="err" id="err"></div>
    ${ev ? '<button class="btn ghost" id="del">Borrar evento y su lista</button>' : ''}
    <div class="row"><button class="btn ghost" id="c">Cancelar</button><button class="btn" id="ok">Guardar</button></div>`, () => {
    $('c').onclick = closeSheet;
    $('ok').onclick = (e) => act(e.target, async () => {
      const body = { name: $('ev-n').value.trim(), date: $('ev-d').value || null };
      if (!body.name) throw new Error('Escribe el nombre del evento.');
      if (ev) await api('PATCH', `/api/events/${ev.id}`, body);
      else { const r = await api('POST', '/api/events', body); me = null; act.next = () => go('#/eventos/' + r.id); }
    }, 'Evento guardado');
    if ($('del')) $('del').onclick = (e) => {
      if (e.target.dataset.sure !== '1') { e.target.dataset.sure = '1'; e.target.textContent = '¿Seguro? Se borra toda la lista. Toca otra vez'; return; }
      act(e.target, async () => { await api('DELETE', `/api/events/${ev.id}`); me = null; act.next = () => go('#/eventos'); }, 'Evento borrado');
    };
  });
}
function guestsSheet(ev) {
  sheet(`<h3>Agregar invitados</h3>
    <p class="hint">Pega la lista: <b>un nombre por línea</b>. Si quieres una nota, ponla entre paréntesis o después de un guion, ej. <i>Ana López (VIP)</i> o <i>José Pérez - mesa 4</i>. Los nombres repetidos no se agregan dos veces.</p>
    <label>Lista de invitados<textarea id="ev-g" rows="10" placeholder="Ana López&#10;José Pérez (VIP)&#10;María Gómez - mesa 4"></textarea></label>
    <div class="err" id="err"></div>
    <div class="row"><button class="btn ghost" id="c">Cancelar</button><button class="btn" id="ok">Agregar</button></div>`, () => {
    $('c').onclick = closeSheet;
    $('ok').onclick = (e) => act(e.target, async () => {
      const r = await api('POST', `/api/events/${ev.id}/guests`, { text: $('ev-g').value });
      toast(`${r.added} agregado${r.added === 1 ? '' : 's'}${r.repeated ? ` · ${r.repeated} ya estaba${r.repeated === 1 ? '' : 'n'}` : ''}`);
    });
  });
}
async function staffSheet(ev) {
  // Solo personal de eventos (sin acceso a hoteles)
  const users = (await api('GET', '/api/users')).filter((u) => u.active && !u.is_owner && !u.memberships.length);
  sheet(`<h3>Quién trabaja la puerta</h3>
    <p class="hint">Estas personas solo ven este evento: buscan al invitado y marcan que entró. No pueden cambiar la lista. Aquí solo salen los perfiles de <b>Solo eventos</b>: créalos en <b>Equipo → + Agregar usuario → Solo eventos</b>.</p>
    ${users.length ? `<ul class="list">${users.map((u) => `<li><label class="check"><input type="checkbox" value="${u.id}" ${ev.staff?.includes(u.id) ? 'checked' : ''}> ${esc(u.name)} <small>${esc(u.email)}</small></label></li>`).join('')}</ul>` : '<p class="hint">No hay usuarios todavía.</p>'}
    <div class="err" id="err"></div>
    <div class="row"><button class="btn ghost" id="c">Cancelar</button><button class="btn" id="ok">Guardar</button></div>`, () => {
    $('c').onclick = closeSheet;
    $('ok').onclick = (e) => act(e.target, () => api('PATCH', `/api/events/${ev.id}`, { staff: [...$('sheetHost').querySelectorAll('input[type=checkbox]:checked')].map((x) => +x.value) }), 'Personal guardado');
  });
}
function guestEditSheet(ev, g) {
  sheet(`<h3>Invitado</h3>
    <label>Nombre<input id="eg-n" maxlength="120" value="${esc(g.name)}"></label>
    <label>Nota<input id="eg-o" maxlength="160" value="${esc(g.note || '')}"></label>
    <div class="err" id="err"></div>
    <button class="btn ghost" id="del">Quitar de la lista</button>
    <div class="row"><button class="btn ghost" id="c">Cancelar</button><button class="btn" id="ok">Guardar</button></div>`, () => {
    $('c').onclick = closeSheet;
    $('ok').onclick = (e) => act(e.target, () => api('PATCH', `/api/event-guests/${g.id}`, { name: $('eg-n').value.trim(), note: $('eg-o').value.trim() }), 'Guardado');
    $('del').onclick = (e) => act(e.target, () => api('PATCH', `/api/event-guests/${g.id}`, { delete: true }), 'Quitado de la lista');
  });
}
async function viewEvento(id) {
  const ev = await api('GET', `/api/events/${id}`);
  const owner = me.user.is_owner;
  if (evState.id !== id) { evState.id = id; evState.q = ''; evState.filter = 'todos'; }
  const arrived = ev.guests.filter((g) => g.checked_in_at).length;
  app.innerHTML = header({ global: owner, view: '#/eventos', title: ev.name }) + `
    ${owner || (me.events || []).length > 1 ? '<a class="btn ghost small" href="#/eventos" style="margin-bottom:8px">‹ Eventos</a>' : ''}
    <h1 class="page-title">${esc(ev.name)}</h1>
    ${ev.event_date ? `<p class="hint" style="margin-top:-8px">${longDate(ev.event_date)}</p>` : ''}
    <div class="kpis k3"><div><span>Invitados</span><b>${ev.guests.length}</b></div><div><span>Entraron</span><b>${arrived}</b></div><div><span>Faltan</span><b>${ev.guests.length - arrived}</b></div></div>
    ${owner ? `<div class="row" style="flex-wrap:wrap"><button class="btn small" id="addg">+ Invitados</button><button class="btn ghost small" id="staff">Personal de puerta${ev.staff?.length ? ` (${ev.staff.length})` : ''}</button><button class="btn ghost small" id="edev">Editar</button></div>` : ''}
    <div class="ev-search"><input id="evq" type="search" placeholder="Buscar invitado por nombre…" autocomplete="off" value="${esc(evState.q)}"></div>
    <div class="seg" role="group" aria-label="Mostrar">${[['todos', 'Todos'], ['faltan', 'Faltan'], ['entraron', 'Entraron']].map(([k, l]) => `<button aria-pressed="${evState.filter === k}" data-evf="${k}">${l}</button>`).join('')}</div>
    <section class="panel"><ul class="list" id="evlist"></ul></section>`;
  const norm = (t) => String(t || '').normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase();
  const draw = () => {
    const q = norm(evState.q).trim();
    const list = ev.guests.filter((g) => (evState.filter === 'todos' || (evState.filter === 'faltan') === !g.checked_in_at) && (!q || norm(g.name).includes(q) || norm(g.note).includes(q)));
    $('evlist').innerHTML = list.length ? list.map((g) => `<li><div class="d"><b>${esc(g.name)}</b>${g.note ? `<small>${esc(g.note)}</small>` : ''}
      ${g.checked_in_at ? `<small>Entró ${hnTime(g.checked_in_at)}${g.checked_in_by_name ? ' · marcó ' + esc(g.checked_in_by_name) : ''}</small>` : ''}</div>
      <span class="acts">${g.checked_in_at ? `<span class="tag t-ok">Entró</span>${owner || (g.checked_in_by === me.user.id && Date.now() - g.checked_in_at < 600000) ? ` <button class="mini" data-evu="${g.id}">Deshacer</button>` : ''}` : `<button class="mini primary ev-in" data-evi="${g.id}">Entró</button>`}
      ${owner ? ` <button class="mini" data-eve="${g.id}">✎</button>` : ''}</span></li>`).join('')
      : `<li><div class="d">${q ? `No está en la lista: <b>${esc(evState.q)}</b>` : evState.filter === 'entraron' ? 'Todavía no ha entrado nadie.' : ev.guests.length ? 'Ya entraron todos.' : 'La lista está vacía.'}</div></li>`;
    $('evlist').querySelectorAll('[data-evi]').forEach((b) => {
      b.onclick = async () => {
        const g = ev.guests.find((x) => x.id === +b.dataset.evi);
        b.disabled = true;
        try { await api('POST', `/api/event-guests/${g.id}/checkin`, {}); toast(`✓ ${g.name} entró`); evState.q = ''; await viewEvento(id); $('evq')?.focus(); }
        catch (e) { toast(e.message); await viewEvento(id); }
      };
    });
    $('evlist').querySelectorAll('[data-evu]').forEach((b) => {
      b.onclick = async () => { b.disabled = true; try { await api('POST', `/api/event-guests/${b.dataset.evu}/checkin`, { undo: true }); toast('Deshecho'); } catch (e) { toast(e.message); } await viewEvento(id); };
    });
    $('evlist').querySelectorAll('[data-eve]').forEach((b) => { b.onclick = () => guestEditSheet(ev, ev.guests.find((x) => x.id === +b.dataset.eve)); });
  };
  draw();
  $('evq').oninput = () => { evState.q = $('evq').value; draw(); };
  app.querySelectorAll('[data-evf]').forEach((b) => { b.onclick = () => { evState.filter = b.dataset.evf; app.querySelectorAll('[data-evf]').forEach((x) => x.setAttribute('aria-pressed', x === b)); draw(); }; });
  if (owner) {
    $('addg').onclick = () => guestsSheet(ev);
    $('staff').onclick = () => staffSheet(ev).catch((e) => toast(e.message));
    $('edev').onclick = () => eventSheet(ev);
  }
  // Varias personas en la puerta: se actualiza sola cada 15 s (sin borrar lo que se está buscando)
  clearInterval(refreshTimer);
  refreshTimer = setInterval(async () => {
    if (document.hidden || document.querySelector('.scrim') || document.activeElement?.id === 'evq' || location.hash !== '#/eventos/' + id) return;
    try { const y = scrollY; await viewEvento(id); scrollTo(0, y); } catch { /* sin conexión */ }
  }, 15000);
}

async function viewClientes() {
  const f = LS.get('ch-cli', { hotel: 'all', sort: 'recent', q: '' });
  const qs = new URLSearchParams({ hotel: f.hotel, sort: f.sort, q: f.q });
  const d = await api('GET', '/api/guests?' + qs);
  app.innerHTML = header({ global: true, view: '#/clientes', title: 'Gerencia' }) + `
    <div class="sec-head"><h1 class="page-title">Clientes</h1><button class="btn ghost small" id="csv">Exportar</button></div>
    <div class="seg" role="group" aria-label="Hotel">${[['all', 'Todos'], ...me.hotels.map((h) => [h.id, HOTEL_SHORT(h.id)])].map(([k, l]) => `<button data-ch="${k}" aria-pressed="${f.hotel === k}">${esc(l)}</button>`).join('')}</div>
    <div class="seg period hist" role="group" aria-label="Orden">${[['recent', 'Recientes'], ['visits', 'Más visitas'], ['spent', 'Más gasto'], ['name', 'A–Z']].map(([k, l]) => `<button data-cs="${k}" aria-pressed="${f.sort === k}">${l}</button>`).join('')}</div>
    <label class="search"><input id="cq" type="search" placeholder="Nombre, teléfono, identidad o empresa" value="${esc(f.q)}" autocomplete="off"></label>
    <section class="panel"><div class="kpis">
      <div><span>Clientes</span><b>${d.totals.total || 0}</b></div>
      <div><span>Regresaron</span><b>${d.totals.repeat || 0}</b></div>
      <div><span>Con teléfono</span><b>${d.totals.with_phone || 0}</b></div>
    </div><p class="hint">"Regresaron" = 2 visitas o más. Los clientes se crean solos al registrar una entrada.</p></section>
    <section class="panel">${d.items.length ? `<ul class="list">${d.items.map((g) => `
      <li class="tap" data-g="${g.id}"><div class="d"><b>${esc(g.name)}</b>${g.staying ? ' <span class="tag t-info">Hospedado</span>' : ''}${g.company ? ` <span class="tag">${esc(g.company)}</span>` : ''}
        <small>${g.visits} visita${g.visits === 1 ? '' : 's'} · ${g.nights} noche${g.nights === 1 ? '' : 's'}${g.last_visit ? ' · última ' + hnShort(g.last_visit) : ''}${g.hotels && f.hotel === 'all' ? ' · ' + g.hotels.split(',').map(HOTEL_SHORT).map(esc).join(', ') : ''}</small>
        ${g.phone || g.pending > 0 ? `<small>${g.phone ? esc(g.phone) : ''}${g.phone && g.pending > 0 ? ' · ' : ''}${g.pending > 0 ? 'debe ' + fmt(g.pending) : ''}</small>` : ''}</div>
        <span class="m">${fmt(g.spent)}</span></li>`).join('')}</ul>` : '<p class="hint">No hay clientes con esos filtros.</p>'}</section>`;
  const save = (patch) => { LS.set('ch-cli', { ...f, ...patch }); viewClientes(); };
  app.querySelectorAll('[data-ch]').forEach((b) => { b.onclick = () => save({ hotel: b.dataset.ch }); });
  app.querySelectorAll('[data-cs]').forEach((b) => { b.onclick = () => save({ sort: b.dataset.cs }); });
  let tq; $('cq').oninput = () => { clearTimeout(tq); tq = setTimeout(() => save({ q: $('cq').value.trim() }), 450); };
  if (f.q) { const i = $('cq'); i.focus(); i.setSelectionRange(i.value.length, i.value.length); }
  app.querySelectorAll('[data-g]').forEach((li) => { li.onclick = () => guestSheet(+li.dataset.g); });
  $('csv').onclick = () => {
    const rows = [['Nombre', 'Teléfono', 'Correo', 'Identidad', 'Empresa', 'Visitas', 'Noches', 'Gastado (L)', 'Debe (L)', 'Primera visita', 'Última visita', 'Hoteles', 'Notas'],
      ...d.items.map((g) => [g.name, g.phone, g.email, g.document, g.company, g.visits, g.nights, g.spent, g.pending, g.first_visit ? hnDate(g.first_visit) : '', g.last_visit ? hnDate(g.last_visit) : '', (g.hotels || '').split(',').map(HOTEL_SHORT).join(' / '), g.notes])];
    const csv = '﻿' + rows.map((r) => r.map((v) => `"${String(v ?? '').replace(/"/g, '""')}"`).join(',')).join('\r\n');
    const a = document.createElement('a');
    a.href = URL.createObjectURL(new Blob([csv], { type: 'text/csv' }));
    a.download = `clientes-${hnDate()}.csv`; a.click();
  };
}
async function guestSheet(id) {
  const d = await api('GET', '/api/guests/' + id);
  const g = d.guest;
  const wa = g.phone ? 'https://wa.me/' + (g.phone.replace(/\D/g, '').length === 8 ? '504' : '') + g.phone.replace(/\D/g, '') : '';
  sheet(`<h3>${esc(g.name)}</h3>
    ${wa ? `<p><a class="btn ghost small" href="${wa}" target="_blank" rel="noopener">Escribir por WhatsApp</a></p>` : ''}
    <label>Nombre<input id="g-n" value="${esc(g.name)}" autocomplete="off"></label>
    <div class="row"><label>Teléfono<input id="g-ph" type="tel" inputmode="tel" value="${esc(g.phone || '')}"></label><label>Identidad / pasaporte<input id="g-doc" value="${esc(g.document || '')}" autocomplete="off"></label></div>
    <label>Correo<input id="g-em" type="email" inputmode="email" value="${esc(g.email || '')}" autocomplete="off"></label>
    <label>Empresa<input id="g-co" value="${esc(g.company || '')}" autocomplete="off"></label>
    <label>Notas<textarea id="g-no" rows="2" placeholder="Preferencias, avisos, etc.">${esc(g.notes || '')}</textarea></label>
    <div class="err" id="err"></div>
    <button class="btn" id="g-save">Guardar datos</button>
    <h3 style="font-size:17px;margin-top:8px">Visitas (${d.stays.length})</h3>
    <ul class="list">${d.stays.map((s) => `<li><div class="d">${esc(s.hotel_name.replace('Hostal ', ''))} · Hab. ${esc(s.room)}${s.checkout_mode === 'cancelada' ? ' <span class="tag t-bad">Cancelada</span>' : !s.checked_out_at ? ' <span class="tag t-info">En curso</span>' : ''}
      <small>${hnShort(s.check_in_at)} → ${hnShort(s.checked_out_at || s.due_out_at)} · ${s.kind === 'hora' ? s.hours + ' h' : s.nights + ' noche' + (s.nights === 1 ? '' : 's')}${s.pays ? ' · ' + esc(s.pays.split(',').join(', ')) : ''}</small>
      <small>Registró: ${esc(s.created_by_name || 'Reporte en papel')}</small></div><span class="m">${s.checkout_mode === 'cancelada' ? '—' : fmt(s.total)}</span></li>`).join('') || '<li><div class="d">Sin visitas</div></li>'}</ul>
    <h3 style="font-size:17px;margin-top:8px">¿Está repetido?</h3>
    <p class="hint">Si este cliente aparece dos veces (por ejemplo "Orlin R." y "Orlin Regalado"), búscalo aquí y únelos: sus visitas quedan en un solo cliente.</p>
    <label><input id="g-mq" type="search" placeholder="Buscar el otro registro" autocomplete="off"></label>
    <div class="sugg" id="g-ms"></div>
    <div class="row"><button class="btn ghost" id="c">Cerrar</button></div>`, () => {
    $('c').onclick = closeSheet;
    $('g-save').onclick = (e) => act(e.target, () => api('PATCH', '/api/guests/' + g.id, {
      name: $('g-n').value, phone: $('g-ph').value, document: $('g-doc').value, email: $('g-em').value, company: $('g-co').value, notes: $('g-no').value,
    }), 'Cliente guardado');
    let t;
    $('g-mq').oninput = () => {
      clearTimeout(t);
      const q = $('g-mq').value.trim();
      if (q.length < 2) { $('g-ms').innerHTML = ''; return; }
      t = setTimeout(async () => {
        const list = (await api('GET', '/api/guests?' + new URLSearchParams({ q }))).items.filter((x) => x.id !== g.id).slice(0, 6);
        $('g-ms').innerHTML = list.map((x) => `<button type="button" data-into="${x.id}"><b>${esc(x.name)}</b><small>${x.visits} visita${x.visits === 1 ? '' : 's'}${x.phone ? ' · ' + esc(x.phone) : ''}</small></button>`).join('') || '<p class="hint">No encontré otro registro.</p>';
        $('g-ms').querySelectorAll('[data-into]').forEach((b) => {
          b.onclick = async () => {
            const other = list.find((x) => x.id === +b.dataset.into);
            if (b.dataset.sure !== '1') { b.dataset.sure = '1'; b.querySelector('small').textContent = `Toca otra vez para unir: quedará como "${other.name}"`; return; }
            try { await api('POST', `/api/guests/${g.id}/merge`, { into: other.id }); toast('Clientes unidos'); await render(); guestSheet(other.id); }
            catch (err) { $('err').textContent = err.message; }
          };
        });
      }, 300);
    };
  });
}

// ---------------- Comisiones por reserva (solo gerencia y contabilidad) ----------------
const monthName = (m) => { const [y, mo] = m.split('-').map(Number); return `${MONTHS_LONG[mo - 1]} ${y}`; };
const MONTHS_LONG = ['enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'];
const shiftMonth = (m, k) => { let [y, mo] = m.split('-').map(Number); mo += k; while (mo < 1) { mo += 12; y--; } while (mo > 12) { mo -= 12; y++; } return `${y}-${String(mo).padStart(2, '0')}`; };
function commissionCards(d, showHotel) {
  return `<ul class="list comm">${d.people.map((p, i) => {
    const owe = Math.max(0, p.total - (p.paid?.amount || 0));
    const state = !p.total ? '<span class="tag">Sin reservas</span>' : p.paid && owe < 0.01 ? '<span class="tag t-ok">Pagado</span>' : p.paid ? `<span class="tag t-warn">Falta ${fmt(owe)}</span>` : '<span class="tag t-warn">Por pagar</span>';
    return `<li><div class="d"><b>${esc(p.name)}</b> ${state}
      <small>${showHotel ? esc(p.hotel_name.replace('Hostal ', '')) + ' · ' : ''}${p.count} reserva${p.count === 1 ? '' : 's'} · ${p.nights} noche${p.nights === 1 ? '' : 's'}${p.rate ? ` × ${fmt(p.rate)}` : ''}${p.paid ? ` · pagado ${fmt(p.paid.amount)} el ${hnShort(p.paid.paid_at)}` : ''}</small>
      ${p.items.length ? `<details><summary>Ver reservas</summary><ul class="list mini">${p.items.map((it) => `<li><div class="d">${hnShort(parseD(it.date))} · Hab. ${esc(it.room || '—')} · ${esc(it.guest)}${it.extension ? ' <span class="tag">Extensión</span>' : ''}<small>${it.kind === 'hora' ? 'por hora' : it.nights + ' noche' + (it.nights === 1 ? '' : 's')}${it.rate ? ` × ${fmt(it.rate)}` : ''} · vendió ${fmt(it.sale_total)}${it.open ? ' · hospedado' : ''}</small></div><span class="m">${fmt(it.amount)}</span></li>`).join('')}</ul></details>` : ''}
      ${p.total ? `<div class="row" style="margin-top:6px">${owe >= 0.01 ? `<button class="btn small" data-cpay="${i}">Marcar pagado ${fmt(p.total)}</button>` : ''}${p.paid ? `<button class="btn ghost small" data-cundo="${i}">Deshacer pago</button>` : ''}</div>` : ''}</div>
      <span class="m">${fmt(p.total)}</span></li>`;
  }).join('')}</ul>`;
}
function bindCommissionCards(d, reload) {
  app.querySelectorAll('[data-cpay]').forEach((b) => {
    b.onclick = (e) => { const p = d.people[+b.dataset.cpay]; act(e.target, () => api('POST', '/api/commissions/paid', { hotel_id: p.hotel_id, user_id: p.user_id, month: d.month, amount: p.total }).then(reload), `Comisión de ${p.name} marcada como pagada`); };
  });
  app.querySelectorAll('[data-cundo]').forEach((b) => {
    b.onclick = (e) => { const p = d.people[+b.dataset.cundo]; act(e.target, () => api('POST', '/api/commissions/paid', { hotel_id: p.hotel_id, user_id: p.user_id, month: d.month, paid: false }).then(reload), 'Pago deshecho'); };
  });
}
// ---- Cuenta de comisiones: deudas anteriores, pagos documentados y saldo por persona ----
const monthCap = (m) => monthName(m).replace(/^./, (c) => c.toUpperCase());
function accountCards(acc) {
  if (!acc.people.length) return '<p class="hint">Nadie tiene comisiones todavía.</p>';
  return `<ul class="list comm">${acc.people.map((p, i) => `<li><div class="d"><b>${esc(p.name)}</b> ${p.balance > 0.009 ? `<span class="tag t-warn">Debes ${fmt(p.balance)}</span>` : '<span class="tag t-ok">Al día</span>'}
    <small>${esc(p.hotel_name)} · ganado ${fmt(p.owed)} · pagado ${fmt(p.paid)}</small>
    ${p.months.length ? `<ul class="list mini">${p.months.map((m) => `<li><div class="d">${monthCap(m.month)}<small>${m.earned ? `${m.reservations} cobro${m.reservations === 1 ? '' : 's'} con comisión ${fmt(m.earned)}` : ''}${m.earned && m.debt ? ' · ' : ''}${m.debt ? `deuda anterior ${fmt(m.debt)}` : ''} · pagado ${fmt(m.paid)}</small></div>
      <span class="m">${m.pending > 0.009 ? `<b>${fmt(m.pending)}</b>` : '<span class="tag t-ok">Pagado</span>'}</span></li>`).join('')}</ul>` : ''}
    ${p.movements.length ? `<details><summary>Pagos y deudas registradas (${p.movements.length})</summary><ul class="list mini">${p.movements.map((mv) => `<li><div class="d">${mv.kind === 'pago' ? `Pago · ${hnShort(parseD(mv.date))}${mv.method ? ' · ' + esc(mv.method) : ''}` : `Deuda anterior · ${monthCap(mv.month)}`}
      <small>${mv.note ? esc(mv.note) : ''}${mv.kind === 'pago' && mv.covers?.length ? `${mv.note ? ' · ' : ''}cubre ${mv.covers.map((c) => monthName(c.month)).join(', ')}` : ''}${mv.created_by_name ? ` · registró ${esc(mv.created_by_name)}` : ''}</small>
      <span class="row">${mv.kind === 'pago' ? `<button class="mini" data-crec="${i}|${mv.id}">Constancia PDF</button>` : ''}${me.user.is_owner ? `<button class="mini" data-cvoid="${mv.id}">Anular</button>` : ''}</span></div>
      <span class="m">${mv.kind === 'pago' ? '−' : '+'}${fmt(mv.amount)}</span></li>`).join('')}</ul></details>` : ''}
    <div class="row" style="margin-top:6px"><button class="btn small" data-cpaym="${i}">Registrar pago</button><button class="btn ghost small" data-cdebt="${i}">Agregar deuda anterior</button></div></div>
    <span class="m"><b>${fmt(Math.max(0, p.balance))}</b></span></li>`).join('')}</ul>`;
}
function bindAccountCards(acc, reload) {
  app.querySelectorAll('[data-cpaym]').forEach((b) => { b.onclick = () => commissionPaySheet(acc.people[+b.dataset.cpaym], reload); });
  app.querySelectorAll('[data-cdebt]').forEach((b) => { b.onclick = () => commissionDebtSheet(acc.people[+b.dataset.cdebt], reload); });
  app.querySelectorAll('[data-crec]').forEach((b) => {
    b.onclick = async () => { const [i, id] = b.dataset.crec.split('|'); const p = acc.people[+i]; b.disabled = true; try { await commissionReceipt(p, p.movements.find((m) => m.id === +id)); } catch (e) { toast(e.message); } b.disabled = false; };
  });
  app.querySelectorAll('[data-cvoid]').forEach((b) => {
    b.onclick = (e) => { if (b.dataset.sure !== '1') { b.dataset.sure = '1'; b.textContent = '¿Seguro? Toca otra vez'; return; } act(e.target, () => api('POST', `/api/commissions/movements/${b.dataset.cvoid}/void`).then(reload), 'Movimiento anulado'); };
  });
}
function commissionPaySheet(p, reload) {
  const pend = p.months.filter((m) => m.pending > 0.009);
  sheet(`<h3>Registrar pago a ${esc(p.name)}</h3>
    <p class="hint">${esc(p.hotel_name)} · saldo pendiente <b>${fmt(Math.max(0, p.balance))}</b></p>
    <label>Monto pagado (L)<input id="cp-a" type="number" min="1" step="any" inputmode="decimal" value="${Math.max(0, p.balance) || ''}"></label>
    <div class="row"><label>Fecha del pago<input id="cp-d" type="date" value="${hnDate()}" max="${hnDate()}"></label>
      <label>Forma de pago<select id="cp-m">${['Efectivo', 'Transferencia', 'Cheque', 'Otro'].map((x) => `<option>${x}</option>`).join('')}</select></label></div>
    <label>Se aplica a<select id="cp-mo"><option value="">Los meses más viejos primero</option>${pend.map((m) => `<option value="${m.month}">${monthCap(m.month)} (pendiente ${fmt(m.pending)})</option>`).join('')}</select></label>
    <label>Nota (opcional)<input id="cp-n" maxlength="300" placeholder="Ej. N.º de transferencia, recibo firmado…"></label>
    <div class="err" id="err"></div>
    <div class="row"><button class="btn ghost" id="c">Cancelar</button><button class="btn" id="ok">Guardar pago</button></div>`, () => {
    $('c').onclick = closeSheet;
    $('ok').onclick = async (e) => {
      const amount = +$('cp-a').value;
      if (!(amount > 0)) { $('err').textContent = 'Escribe el monto.'; return; }
      e.target.disabled = true;
      try {
        const r = await api('POST', '/api/commissions/movements', { hotel_id: p.hotel_id, user_id: p.user_id, kind: 'pago', amount, date: $('cp-d').value, method: $('cp-m').value, month: $('cp-mo').value || null, note: $('cp-n').value.trim() });
        toast('Pago registrado');
        await reload();
        const acc = await api('GET', '/api/commissions/account');
        const np = acc.people.find((x) => x.hotel_id === p.hotel_id && x.user_id === p.user_id);
        const mv = np?.movements.find((m) => m.id === r.id);
        if (np && mv) sheet(`<h3>Pago guardado</h3><p>${fmt(mv.amount)} a <b>${esc(np.name)}</b>. Saldo que queda: <b>${fmt(Math.max(0, np.balance))}</b>.</p>
          <p class="hint">Saca la constancia para que la firme y quede documentado.</p><div class="err" id="err"></div>
          <div class="row"><button class="btn ghost" id="c">Listo</button><button class="btn" id="pdf">Constancia PDF</button></div>`, () => {
          $('c').onclick = closeSheet;
          $('pdf').onclick = async (ev) => { ev.target.disabled = true; try { await commissionReceipt(np, mv); } catch (er) { $('err').textContent = er.message; } ev.target.disabled = false; };
        });
      } catch (er) { $('err').textContent = er.message; e.target.disabled = false; }
    };
  });
}
function commissionDebtSheet(p, reload) {
  const prev = shiftMonth(hnDate().slice(0, 7), -1);
  sheet(`<h3>Deuda anterior de ${esc(p.name)}</h3>
    <p class="hint">Para comisiones que debes de meses en que no se usaba la app (o que no quedaron registradas). Se suma a su saldo.</p>
    <div class="row"><label>Mes<input id="cd-m" type="month" value="${prev}" max="${hnDate().slice(0, 7)}"></label>
      <label>Monto (L)<input id="cd-a" type="number" min="1" step="any" inputmode="decimal"></label></div>
    <label>Nota (opcional)<input id="cd-n" maxlength="300" placeholder="Ej. Comisiones de octubre según libreta"></label>
    <div class="err" id="err"></div>
    <div class="row"><button class="btn ghost" id="c">Cancelar</button><button class="btn" id="ok">Agregar</button></div>`, () => {
    $('c').onclick = closeSheet;
    $('ok').onclick = (e) => {
      const amount = +$('cd-a').value, month = $('cd-m').value;
      if (!/^\d{4}-\d{2}$/.test(month)) { $('err').textContent = 'Elige el mes.'; return; }
      if (!(amount > 0)) { $('err').textContent = 'Escribe el monto.'; return; }
      act(e.target, () => api('POST', '/api/commissions/movements', { hotel_id: p.hotel_id, user_id: p.user_id, kind: 'deuda', amount, month, note: $('cd-n').value.trim() }).then(reload), 'Deuda agregada');
    };
  });
}
// Constancia de pago de comisiones (para firmar): una página carta en PDF
async function commissionReceipt(p, mv) {
  const DPI = 200, MM = DPI / 25.4, W = Math.round(8.5 * DPI), H = Math.round(11 * DPI);
  const c = document.createElement('canvas'); c.width = W; c.height = H;
  const g = c.getContext('2d');
  const F = 'Helvetica, Arial, sans-serif', INK = '#1c1a18', MUT = '#5f5a52';
  const x = (mm) => mm * MM, pt = (v) => v * DPI / 72;
  const text = (t, xm, ym, { size = 11, w = 400, color = INK, align = 'left' } = {}) => { g.font = `${w} ${pt(size)}px ${F}`; g.fillStyle = color; g.textAlign = align; g.fillText(String(t ?? ''), x(xm), x(ym)); };
  const wrap = (t, xm, ym, wm, { size = 11.5, lh = 6.4 } = {}) => {
    g.font = `400 ${pt(size)}px ${F}`; let line = '', y = ym;
    for (const w of String(t).split(' ')) { const tt = line ? line + ' ' + w : w; if (g.measureText(tt).width > x(wm) && line) { text(line, xm, y, { size }); line = w; y += lh; } else line = tt; }
    if (line) text(line, xm, y, { size }); return y + lh;
  };
  const L = 25, R = 215.9 - 25;
  g.fillStyle = '#fff'; g.fillRect(0, 0, W, H);
  text(p.hotel_name.toUpperCase(), 215.9 / 2, 32, { size: 18, w: 700, align: 'center' });
  text('CONSTANCIA DE PAGO DE COMISIONES', 215.9 / 2, 42, { size: 13, w: 700, align: 'center', color: MUT });
  g.fillStyle = INK; g.fillRect(x(L), x(47), x(R - L), x(0.4));
  const covers = (mv.covers || []).map((cv) => `${monthName(cv.month)} (${fmt(cv.amount)})`).join(', ');
  const letras = numeroEnLetras(mv.amount).replace(/^./, (m) => m.toUpperCase()) + ' lempiras' + (Number.isInteger(mv.amount) ? ' exactos' : '');
  let y = 62;
  y = wrap(`Yo, ${p.name}, hago constar que recibí de ${me.user.name} la cantidad de ${fmt(mv.amount)} (${letras}), en concepto de pago de comisiones por reservas registradas en ${p.hotel_name}${covers ? `, correspondientes a: ${covers}` : ''}.`, L, y, R - L);
  y += 6;
  const rows = [['Fecha del pago', longDate(mv.date)], ['Forma de pago', mv.method || 'Efectivo'], ['Monto', fmt(mv.amount)],
    ['Meses que cubre', covers || '—'], ['Saldo pendiente a la fecha de esta constancia', fmt(Math.max(0, p.balance))], ['Nota', mv.note || '—'], ['N.º de registro', String(mv.id).padStart(5, '0')]];
  for (const [k, v] of rows) { text(k, L, y, { size: 10, w: 700, color: MUT }); y = wrap(v, L + 72, y, R - L - 72, { size: 11 }); y += 1.5; }
  y = Math.max(y + 30, 200);
  const sig = (cx, who, role) => { g.fillStyle = INK; g.fillRect(x(cx - 35), x(y), x(70), x(0.3)); text(who, cx, y + 6, { size: 10.5, w: 700, align: 'center' }); text(role, cx, y + 11, { size: 9.5, color: MUT, align: 'center' }); };
  sig(L + 40, p.name, 'Recibí conforme'); sig(R - 40, me.user.name, 'Entregué');
  text(`Generado el ${hnShort(Date.now())} desde Control de Hoteles. Saldo calculado con lo registrado en la app hasta esta fecha.`, 215.9 / 2, 279.4 - 12, { size: 8, color: MUT, align: 'center' });
  await previewPdf(c, `Constancia-comision-${p.name.replace(/[^\p{L}\p{N}]+/gu, '-')}-${mv.date}.pdf`, 'Constancia de pago');
}
async function viewComisiones() {
  const month = LS.get('ch-comm-month', hnDate().slice(0, 7));
  const [d, users, acc] = await Promise.all([api('GET', '/api/commissions?month=' + month), api('GET', '/api/users'), api('GET', '/api/commissions/account')]);
  const cur = hnDate().slice(0, 7);
  app.innerHTML = header({ global: true, view: '#/finanzas', title: 'Gerencia' }) + `
    <a class="btn ghost small" href="#/finanzas">← Finanzas</a>
    <h1 class="page-title">Comisiones de reservas</h1>
    <div class="monthnav"><button class="btn ghost small" id="mprev" aria-label="Mes anterior">‹</button><b style="text-transform:capitalize">${monthName(month)}</b><button class="btn ghost small" id="mnext" aria-label="Mes siguiente" ${month >= cur ? 'disabled' : ''}>›</button></div>
    <section class="panel"><div class="kpis">
      <div><span>Comisiones del mes</span><b>${fmt(d.total)}</b></div>
      <div><span>Por pagar</span><b>${fmt(d.to_pay)}</b></div>
      <div><span>Reservas</span><b>${d.people.reduce((a, p) => a + p.count, 0)}</b></div>
    </div><p class="hint">Gana comisión quien registra en la app cada reserva y cada extensión, por cada noche. Las canceladas o anuladas no cuentan. Solo gerencia y contabilidad ven esto.</p></section>
    <section class="panel"><h2>Lo que debes por persona (todos los meses)</h2>
      <div class="kpis"><div><span>Total que debes</span><b>${fmt(acc.total_balance)}</b></div></div>
      <p class="hint">Lo ganado en la app más las deudas de meses anteriores, menos los pagos registrados. Cada pago queda guardado con fecha, forma de pago y nota, y puedes sacar su constancia para firmar.</p>
      ${accountCards(acc)}</section>
    <section class="panel"><h2>Detalle de ${monthName(month)}</h2>${d.people.length ? commissionCards(d, true) : '<p class="hint">Nadie tiene comisión configurada.</p>'}</section>
    <section class="panel"><h2>Quién gana comisión</h2>
      <ul class="list">${d.rules.map((r) => `<li><div class="d">${esc(r.name)}<small>${esc(r.hotel_name)} · por noche, en cada reserva o extensión que registra</small></div>
        <span class="acts"><input type="number" min="0" step="any" inputmode="decimal" value="${r.amount}" data-ramt="${r.hotel_id}|${r.user_id}" style="width:90px"><button class="mini" data-rsave="${r.hotel_id}|${r.user_id}">Guardar</button><button class="mini" data-rdel="${r.hotel_id}|${r.user_id}">Quitar</button></span></li>`).join('') || '<li><div class="d">Nadie todavía</div></li>'}</ul>
      <h3 style="font-size:16px;margin-top:10px">Agregar persona</h3>
      <div class="row"><label>Hotel<select id="r-h">${me.hotels.map((h) => `<option value="${h.id}">${esc(h.name)}</option>`).join('')}</select></label>
        <label>Persona<select id="r-u"></select></label></div>
      <div class="row"><label>Comisión por noche (L)<input id="r-a" type="number" min="1" step="any" inputmode="decimal" placeholder="Ej. 100"></label><button class="btn" id="r-add" style="align-self:end">Agregar</button></div>
      <p class="hint">Los cambios aplican a las reservas nuevas; lo ya ganado no cambia.</p>
      <div class="err" id="err"></div>
    </section>`;
  const fillUsers = () => {
    const hid = $('r-h').value;
    $('r-u').innerHTML = users.filter((u) => u.active && u.memberships.some((m) => m.hotel_id === hid)).map((u) => `<option value="${u.id}">${esc(u.name)}</option>`).join('');
  };
  $('r-h').onchange = fillUsers; fillUsers();
  const go2 = (m) => { LS.set('ch-comm-month', m); viewComisiones(); };
  $('mprev').onclick = () => go2(shiftMonth(month, -1));
  $('mnext').onclick = () => go2(shiftMonth(month, 1));
  bindCommissionCards(d, viewComisiones);
  bindAccountCards(acc, viewComisiones);
  const rule = (hid, uid, amount, msg) => api('POST', '/api/commissions/rules', { hotel_id: hid, user_id: +uid, amount }).then(() => { toast(msg); viewComisiones(); }).catch((e) => { $('err').textContent = e.message; });
  app.querySelectorAll('[data-rsave]').forEach((b) => { b.onclick = () => { const [hid, uid] = b.dataset.rsave.split('|'); rule(hid, uid, +app.querySelector(`[data-ramt="${b.dataset.rsave}"]`).value, 'Comisión guardada'); }; });
  app.querySelectorAll('[data-rdel]').forEach((b) => { b.onclick = () => { const [hid, uid] = b.dataset.rdel.split('|'); rule(hid, uid, 0, 'Comisión quitada'); }; });
  $('r-add').onclick = () => { if (!$('r-u').value) { $('err').textContent = 'Elige la persona.'; return; } if (!(+$('r-a').value > 0)) { $('err').textContent = 'Escribe la comisión.'; return; } rule($('r-h').value, $('r-u').value, +$('r-a').value, 'Comisión agregada'); };
}

async function viewUsuarios() {
  const [users, EV] = await Promise.all([api('GET', '/api/users'), api('GET', '/api/events').catch(() => [])]);
  const H = me.hotels;
  const desc = (u) => (u.is_owner ? 'Dueño · todos los hoteles' : [...H.map((h) => {
    const r = u.memberships.filter((m) => m.hotel_id === h.id).map((m) => roleLabel[m.role]);
    return r.length ? `${h.name}: ${r.join(', ')}` : '';
  }), (u.events || []).length ? `Eventos: ${EV.filter((e) => u.events.includes(e.id)).map((e) => e.name).join(', ')}` : ''].filter(Boolean).join(' · ') || 'Sin roles');
  app.innerHTML = header({ global: true, view: '#/usuarios', title: 'Gerencia' }) + `
    <div class="sec-head"><h1>Equipo</h1><button class="btn" id="add">+ Agregar usuario</button></div>
    <p class="hint">Cada persona entra con su correo y solo ve lo que su rol necesita: <b>Recepción y reservas</b> registra entradas y cobros; <b>Limpieza</b> ve qué limpiar y reporta problemas con foto; <b>Contabilidad</b> ve la caja y las finanzas de su hotel; <b>Solo eventos</b> solo ve la lista de invitados de sus eventos. El panel Global es solo para gerencia.</p>
    <section class="panel"><ul class="list">${users.map((u) => `
      <li><div class="d"><b>${esc(u.name)}</b> ${u.active ? '' : '<span class="tag t-bad">Desactivado</span>'}<small>${esc(u.email)}<br>${esc(desc(u))}</small></div><span></span>
      <button class="mini" data-edit="${u.id}">Editar</button></li>`).join('')}</ul></section>`;
  $('add').onclick = () => userSheet(null);
  app.querySelectorAll('[data-edit]').forEach((b) => { b.onclick = () => userSheet(users.find((u) => u.id === +b.dataset.edit)); });

  function userSheet(u) {
    const has = (h, r) => !!u?.memberships.some((m) => m.hotel_id === h && m.role === r);
    const isEventsOnly = u ? !u.is_owner && !u.memberships.length && (u.events || []).length > 0 : false;
    sheet(`<h3>${u ? 'Editar usuario' : 'Nuevo usuario'}</h3>
      <label>Nombre<input id="u-n" value="${esc(u?.name || '')}" autocomplete="off"></label>
      <label>Correo<input id="u-e" type="email" value="${esc(u?.email || '')}" ${u ? 'disabled' : ''}></label>
      ${u?.is_owner ? '<p class="hint">Gerencia: acceso total a todos los hoteles.</p>' : `
      <div class="seg" role="group" aria-label="Tipo de perfil"><button type="button" data-kind="hotel" aria-pressed="${!isEventsOnly}">Hoteles</button><button type="button" data-kind="eventos" aria-pressed="${isEventsOnly}">Solo eventos</button></div>
      <div id="u-ev" ${isEventsOnly ? '' : 'hidden'}><p class="hint"><b>Personal de eventos:</b> solo ve los eventos que marques aquí (buscar invitados y marcar quién entró). No ve habitaciones, caja ni nada de los hoteles.</p>
        ${EV.length ? `<fieldset class="panel" style="padding:10px 12px;gap:6px"><legend class="eyebrow">Eventos</legend>${EV.map((e) => `<label class="check"><input type="checkbox" data-ev="${e.id}" ${(u?.events || []).includes(e.id) ? 'checked' : ''}> ${esc(e.name)}</label>`).join('')}</fieldset>` : '<p class="hint">No hay eventos creados.</p>'}</div>`}
      <div id="u-ho" ${isEventsOnly ? 'hidden' : ''}>
      ${u?.is_owner ? '' : H.map((h) => `<fieldset class="panel" style="padding:10px 12px;gap:6px"><legend class="eyebrow">${esc(h.name)}</legend>
        ${Object.entries(roleLabel).map(([r, l]) => `<label class="check"><input type="checkbox" data-h="${h.id}" data-r="${r}" ${has(h.id, r) ? 'checked' : ''}> ${l}</label>`).join('')}</fieldset>`).join('')}
      ${u?.is_owner ? '' : '<p class="hint">Administración incluye todos los roles de ese hotel.</p>'}
      </div>
      ${u ? `<label>Chat de Telegram (opcional)<input id="u-t" value="${esc(u.telegram_chat_id || '')}" inputmode="numeric" placeholder="Para avisos por Telegram"></label>` : ''}
      <div class="err" id="err"></div>
      <div class="row"><button class="btn ghost" id="c">Cancelar</button><button class="btn" id="ok">${u ? 'Guardar' : 'Crear usuario'}</button></div>
      ${u && u.active ? '<button class="btn ghost" id="acc">Generar código de acceso</button>' : ''}
      ${u && !u.is_owner ? `<button class="btn ${u.active ? 'warn' : 'ghost'}" id="tog">${u.active ? 'Desactivar usuario' : 'Reactivar usuario'}</button>
        <button class="btn danger-ghost" id="del">Eliminar usuario</button>
        <p class="hint">Desactivar le quita el acceso, pero lo puedes reactivar. Eliminar lo quita del equipo para siempre; su nombre se conserva en el historial de cobros.</p>` : ''}
      ${u?.is_owner ? '<p class="hint">Es de gerencia. Para quitarle el acceso, primero hay que sacar su correo de OWNER_EMAIL en GitHub.</p>' : ''}`, () => {
      $('c').onclick = closeSheet;
      let kind = isEventsOnly ? 'eventos' : 'hotel';
      $('sheetHost').querySelectorAll('[data-kind]').forEach((bt) => {
        bt.onclick = () => { kind = bt.dataset.kind; $('sheetHost').querySelectorAll('[data-kind]').forEach((x) => x.setAttribute('aria-pressed', x === bt)); $('u-ev').hidden = kind !== 'eventos'; $('u-ho').hidden = kind === 'eventos'; };
      });
      // "Solo eventos" le quita todo acceso a hoteles; "Hoteles" le quita los eventos
      const ms = () => (kind === 'eventos' ? [] : [...document.querySelectorAll('[data-h]:checked')].map((x) => ({ hotel_id: x.dataset.h, role: x.dataset.r })));
      const evs = () => (kind === 'eventos' ? [...document.querySelectorAll('[data-ev]:checked')].map((x) => +x.dataset.ev) : []);
      if ($('acc')) $('acc').onclick = () => accessCodeSheet(u);
      if ($('del')) $('del').onclick = (e) => {
        const b = e.target;
        if (!b.classList.contains('armed')) { b.classList.add('armed'); b.textContent = `Toca otra vez para eliminar a ${u.name}`; setTimeout(() => { b.classList.remove('armed'); b.textContent = 'Eliminar usuario'; }, 4000); return; }
        act(b, () => api('DELETE', `/api/users/${u.id}`), `${u.name} eliminado`);
      };
      $('ok').onclick = async (e) => {
        if (!u?.is_owner && kind === 'eventos' && !evs().length) { $('err').textContent = 'Marca al menos un evento.'; return; }
        if (u) return act(e.target, () => api('PATCH', `/api/users/${u.id}`, { name: $('u-n').value, telegram_chat_id: $('u-t').value, ...(u.is_owner ? {} : { memberships: ms(), events: evs() }) }), 'Usuario actualizado');
        // Usuario nuevo: crearlo y mostrar su código de acceso de una vez
        e.target.disabled = true; $('err').textContent = '';
        try {
          const name = $('u-n').value;
          const r = await api('POST', '/api/users', { name, email: $('u-e').value, memberships: ms(), events: evs() });
          await accessCodeSheet({ id: r.id, name, email: $('u-e').value.trim().toLowerCase() }, true);
        } catch (x) { $('err').textContent = x.message; e.target.disabled = false; }
      };
      if ($('tog')) $('tog').onclick = (e) => act(e.target, () => api('PATCH', `/api/users/${u.id}`, { active: !u.active }), u.active ? 'Usuario desactivado' : 'Usuario reactivado');
    });
  }
}

// Reserva de días anteriores (pasar al sistema lo que estaba en papel). Solo contabilidad y gerencia.
async function pastStaySheet(h, last = {}) {
  const rooms = await api('GET', `/api/hotels/${h.id}/rooms`);
  const today = hnDate();
  const types = roomTypes(h);
  sheet(`<h3>Reserva de días anteriores</h3>
    <p class="hint">Si la estadía ya terminó, queda en el historial y en las ventas de ese día. Si todavía sigue, la habitación queda ocupada hasta su salida.</p>
    <div class="row">
      <input id="p-d" type="hidden" value="${last.date || addDays(today, -1)}">
      <label>Habitación<select id="p-r">${rooms.map((r) => `<option value="${r.id}" ${String(last.room_id) === String(r.id) ? 'selected' : ''}>${esc(r.number)}${r.status !== 'libre' ? ` (${statusLabel[r.status].toLowerCase()} ahora)` : ''}</option>`).join('')}</select></label>
    </div>
    <label>Nombre del huésped<input id="p-g" autocomplete="off" placeholder="Escribe para buscar clientes conocidos"></label>
    <div class="sugg" id="p-g-s"></div>
    <label>Teléfono<input id="p-ph" type="tel" inputmode="tel" autocomplete="off" placeholder="Opcional"></label>
    <label>Empresa (si es a crédito o por convenio)<input id="p-co" list="p-companies" autocomplete="off" placeholder="Opcional">
      <datalist id="p-companies">${(h.companies || []).map((c) => `<option value="${esc(c)}">`).join('')}</datalist></label>
    ${types.length ? `<div class="seg types" role="group" aria-label="Tipo de habitación">${types.map((t, i) => `<button type="button" data-ptype="${esc(t)}" aria-pressed="${i === 0}">${esc(t)}<small data-pprice="${esc(t)}"></small></button>`).join('')}</div>` : ''}
    <div id="calp"></div>
    <div class="row"><label>Noches<input id="p-n" type="number" min="1" value="1" inputmode="numeric"></label>
      <label>Precio por noche (L)<input id="p-p" type="number" min="0" step="any" inputmode="decimal"></label></div>
    ${payFields(h)}
    <div class="calc" id="calc"></div><div class="err" id="err"></div>
    <div class="row"><button class="btn ghost" id="c">Cancelar</button><button class="btn" id="ok">Guardar</button></div>
    <button class="btn ghost" id="okMore">Guardar y registrar otra</button>`, () => {
    let roomType = types[0] || null;
    const upd = () => {
      const credit = isCredit(h, $('p-co').value);
      $('sheetHost').querySelectorAll('[data-pprice]').forEach((el) => { const v = typeRate(h, el.dataset.pprice, credit); el.textContent = v !== null ? fmt(v) : ''; });
      const d = $('p-d').value; const n = Math.max(1, Math.floor(+$('p-n').value || 1)); const out = d ? addDays(d, n) : '';
      const total = n * (+$('p-p').value || 0);
      const ends = out ? `${hnDay(parseD(out))}, ${h.checkout_time}` : '';
      const still = out && out > today;
      $('calc').innerHTML = d ? `${n} noche${n > 1 ? 's' : ''} · salida ${ends} · <b>${fmt(total)}</b><br>${still ? 'Todavía sigue: la habitación quedará ocupada.' : 'Ya terminó: queda como historial.'}` : '';
    };
    const setRate = () => { const v = roomType ? typeRate(h, roomType, isCredit(h, $('p-co').value)) : null; if (v !== null) $('p-p').value = v; upd(); };
    $('sheetHost').querySelectorAll('[data-ptype]').forEach((t) => { t.onclick = () => { roomType = t.dataset.ptype; $('sheetHost').querySelectorAll('[data-ptype]').forEach((x) => x.setAttribute('aria-pressed', x === t)); setRate(); }; });
    guestPicker(h, 'p-g', 'p-ph', 'p-co');
    $('p-co').onchange = () => { if (isCredit(h, $('p-co').value) && $('f-pay').value === 'Efectivo') { $('f-pay').value = 'Pendiente'; $('f-pay').dispatchEvent(new Event('change')); } setRate(); };
    const calp = stayCalendar($('calp'), {
      start: $('p-d').value, end: addDays($('p-d').value, 1), mode: 'range', maxStart: today,
      onChange: (st, en) => { $('p-d').value = st; $('p-n').value = Math.round((parseD(en) - parseD(st)) / 86400000); upd(); },
    });
    $('p-n').oninput = () => { const n = Math.floor(+$('p-n').value || 0); if (n >= 1) calp.set($('p-d').value, addDays($('p-d').value, Math.min(120, n))); upd(); };
    $('p-p').oninput = upd;
    bindPay(); setRate();
    $('c').onclick = closeSheet;
    const save = async (btn, more) => {
      $('err').textContent = ''; btn.disabled = true;
      const body = { date: $('p-d').value, room_id: +$('p-r').value, guest: $('p-g').value, guest_id: $('p-g').dataset.gid || undefined, phone: $('p-ph').value.trim() || undefined, company: $('p-co').value.trim() || undefined, room_type: roomType || undefined, nights: +$('p-n').value, rate: +$('p-p').value };
      try {
        Object.assign(body, payBody());
        if (!body.date) throw new Error('Elige la fecha de entrada.');
        if (!(body.rate > 0)) throw new Error('Escribe el precio por noche.');
        const r = await api('POST', `/api/hotels/${h.id}/past-stay`, body);
        LS.set('ch-week-' + h.id, monday(body.date));
        toast(r.ongoing ? 'Reserva guardada · la habitación quedó ocupada' : 'Reserva guardada en el historial');
        if (more) { await render(); pastStaySheet(h, { date: body.date, room_id: body.room_id }); }
        else { closeSheet(); render(); }
      } catch (e) { $('err').textContent = e.message; btn.disabled = false; }
    };
    $('ok').onclick = (e) => save(e.target, false);
    $('okMore').onclick = (e) => save(e.target, true);
  });
}

// Código de acceso de un solo uso para entrar sin correo (lo entrega gerencia por WhatsApp)
async function accessCodeSheet(u, isNew = false) {
  let r;
  try { r = await api('POST', `/api/users/${u.id}/access-code`); } catch (e) { toast(e.message); return; }
  const appUrl = location.origin + location.pathname;
  const first = (u.name || '').split(' ')[0];
  const msg = `Hola ${first}, ya tienes acceso a Control de Hoteles.\n\n1. Abre ${appUrl}\n2. Escribe tu correo: ${r.email}\n3. Toca "Ya tengo un código de acceso" y escribe: ${r.code}\n\nEl código vence en ${r.expires_in_hours} horas y sirve una sola vez. Al entrar, activa tu huella o Face ID.`;
  sheet(`<h3>${isNew ? 'Usuario creado' : 'Código de acceso'}</h3>
    <p>Dale este código a <b>${esc(u.name)}</b>. Entra con su correo <b>${esc(r.email)}</b> tocando <i>"Ya tengo un código de acceso"</i>.</p>
    <div class="code-big" aria-label="Código">${r.code.replace(/(\d{3})(\d{3})/, '$1 $2')}</div>
    <p class="hint">Sirve una sola vez y vence en ${r.expires_in_hours} horas. Si pides otro, el anterior deja de servir.</p>
    <a class="btn" id="wa" href="https://wa.me/?text=${encodeURIComponent(msg)}" target="_blank" rel="noopener">Enviar por WhatsApp</a>
    <div class="row"><button class="btn ghost" id="cp">Copiar mensaje</button><button class="btn ghost" id="c">Listo</button></div>`, () => {
    $('c').onclick = () => { closeSheet(); render(); };
    $('cp').onclick = () => navigator.clipboard.writeText(msg).then(() => toast('Mensaje copiado')).catch(() => toast('No se pudo copiar. Escribe el código a mano.'));
  });
}

// ---------------- Arranque ----------------
// Actualizaciones: al publicar una versión nueva, el teléfono la toma solo y recarga una vez.
if ('serviceWorker' in navigator) {
  const hadController = !!navigator.serviceWorker.controller;
  let reloaded = false;
  navigator.serviceWorker.addEventListener('controllerchange', () => {
    if (!hadController || reloaded || document.querySelector('.scrim')) return; // no interrumpir un formulario abierto
    reloaded = true; location.reload();
  });
  navigator.serviceWorker.register('sw.js', { updateViaCache: 'none' }).then((reg) => {
    document.addEventListener('visibilitychange', () => { if (!document.hidden) reg.update().catch(() => {}); });
  }).catch(() => {});
}
async function checkForUpdate() {
  try {
    const reg = await navigator.serviceWorker?.getRegistration();
    await reg?.update();
    if (self.caches) for (const k of await caches.keys()) await caches.delete(k);
  } catch { /* */ }
  location.reload();
}
render();
