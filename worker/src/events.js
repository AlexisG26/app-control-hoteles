// Eventos privados: lista de invitados y control de ingreso en la puerta.
// El dueño crea el evento, carga la lista y elige quién trabaja la puerta; ese personal solo ve sus eventos.
import { bad, notFound, forbidden, cleanStr, isDate } from './util.js';
import { requireOwner } from './auth.js';
import { audit } from './ops.js';
import { nameKey } from './guests.js';

async function eventFor(env, user, id) {
  const ev = await env.DB.prepare('SELECT * FROM events WHERE id = ?').bind(Number(id)).first();
  if (!ev) throw notFound('Evento no encontrado.');
  if (user.is_owner) return ev;
  const s = await env.DB.prepare('SELECT 1 FROM event_staff WHERE event_id = ? AND user_id = ?').bind(ev.id, user.id).first();
  if (!s) throw forbidden('No estás asignado a este evento.');
  return ev;
}

export async function myEvents(env, user) {
  const sql = `SELECT e.*, (SELECT COUNT(*) FROM event_guests g WHERE g.event_id = e.id) AS guests,
      (SELECT COUNT(*) FROM event_guests g WHERE g.event_id = e.id AND g.checked_in_at IS NOT NULL) AS arrived
    FROM events e ${user.is_owner ? '' : 'JOIN event_staff s ON s.event_id = e.id AND s.user_id = ?'} ORDER BY COALESCE(e.event_date, '9999') DESC, e.id DESC`;
  const st = env.DB.prepare(sql);
  const { results } = await (user.is_owner ? st : st.bind(user.id)).all();
  return results;
}

export async function getEvent(env, user, id) {
  const ev = await eventFor(env, user, id);
  const { results: guests } = await env.DB.prepare(
    `SELECT g.id, g.name, g.note, g.checked_in_at, u.name AS checked_in_by_name, g.checked_in_by
       FROM event_guests g LEFT JOIN users u ON u.id = g.checked_in_by WHERE g.event_id = ? ORDER BY g.name_key`).bind(ev.id).all();
  const out = { ...ev, guests };
  if (user.is_owner) out.staff = (await env.DB.prepare('SELECT user_id FROM event_staff WHERE event_id = ?').bind(ev.id).all()).results.map((r) => r.user_id);
  return out;
}

export async function createEvent(env, user, b) {
  requireOwner(user);
  const name = cleanStr(b.name, 120);
  if (!name) throw bad('Escribe el nombre del evento.');
  const r = await env.DB.prepare('INSERT INTO events (name, event_date, created_at, created_by) VALUES (?,?,?,?)')
    .bind(name, isDate(b.date) ? b.date : null, Date.now(), user.id).run();
  await audit(env, user, 'evento_creado', 'event', r.meta.last_row_id, { name });
  return { ok: true, id: r.meta.last_row_id };
}

export async function updateEvent(env, user, id, b) {
  requireOwner(user);
  const ev = await eventFor(env, user, id);
  if (b.name !== undefined) await env.DB.prepare('UPDATE events SET name = ? WHERE id = ?').bind(cleanStr(b.name, 120) || ev.name, ev.id).run();
  if (b.date !== undefined) await env.DB.prepare('UPDATE events SET event_date = ? WHERE id = ?').bind(isDate(b.date) ? b.date : null, ev.id).run();
  if (Array.isArray(b.staff)) {
    await env.DB.prepare('DELETE FROM event_staff WHERE event_id = ?').bind(ev.id).run();
    for (const uid of b.staff.slice(0, 50)) {
      const u = await env.DB.prepare('SELECT id FROM users WHERE id = ? AND deleted_at IS NULL').bind(Number(uid)).first();
      if (u) await env.DB.prepare('INSERT OR IGNORE INTO event_staff (event_id, user_id) VALUES (?,?)').bind(ev.id, u.id).run();
    }
  }
  await audit(env, user, 'evento_editado', 'event', ev.id, { name: b.name, date: b.date, staff: b.staff });
  return { ok: true };
}

export async function deleteEvent(env, user, id) {
  requireOwner(user);
  const ev = await eventFor(env, user, id);
  for (const sql of ['DELETE FROM event_guests WHERE event_id = ?', 'DELETE FROM event_staff WHERE event_id = ?', 'DELETE FROM events WHERE id = ?']) await env.DB.prepare(sql).bind(ev.id).run();
  await audit(env, user, 'evento_borrado', 'event', ev.id, { name: ev.name });
  return { ok: true };
}

/** Agrega invitados: un nombre por línea. Lo que va después de " - " o entre paréntesis queda como nota. No repite nombres. */
export async function addGuests(env, user, id, b) {
  requireOwner(user);
  const ev = await eventFor(env, user, id);
  const lines = String(b.text || '').split(/\r?\n/).map((l) => l.replace(/^\s*(\d+[.)-]\s*|[-•*]\s*)/, '').trim()).filter(Boolean).slice(0, 2000);
  if (!lines.length) throw bad('Escribe al menos un nombre.');
  const have = new Set((await env.DB.prepare('SELECT name_key FROM event_guests WHERE event_id = ?').bind(ev.id).all()).results.map((r) => r.name_key));
  let added = 0, repeated = 0;
  const now = Date.now();
  for (const line of lines) {
    let name = line, note = null;
    const m = line.match(/^(.*?)\s*(?:\((.+)\)|\s-\s(.+))$/);
    if (m) { name = m[1]; note = m[2] || m[3]; }
    name = cleanStr(name, 120); note = cleanStr(note, 160) || null;
    if (!name) continue;
    const k = nameKey(name);
    if (have.has(k)) { repeated++; continue; }
    have.add(k);
    await env.DB.prepare('INSERT INTO event_guests (event_id, name, name_key, note, created_at) VALUES (?,?,?,?,?)').bind(ev.id, name, k, note, now).run();
    added++;
  }
  await audit(env, user, 'evento_invitados', 'event', ev.id, { added, repeated });
  return { ok: true, added, repeated };
}

export async function editGuest(env, user, gid, b) {
  requireOwner(user);
  const g = await env.DB.prepare('SELECT * FROM event_guests WHERE id = ?').bind(Number(gid)).first();
  if (!g) throw notFound('Invitado no encontrado.');
  if (b.delete) { await env.DB.prepare('DELETE FROM event_guests WHERE id = ?').bind(g.id).run(); return { ok: true }; }
  const name = cleanStr(b.name, 120) || g.name;
  await env.DB.prepare('UPDATE event_guests SET name = ?, name_key = ?, note = ? WHERE id = ?').bind(name, nameKey(name), cleanStr(b.note, 160) || null, g.id).run();
  return { ok: true };
}

/** Marcar que entró (o deshacerlo). Deshacer: el dueño siempre; la puerta, solo lo que marcó en los últimos 10 minutos. */
export async function checkInGuest(env, user, gid, b) {
  const g = await env.DB.prepare('SELECT * FROM event_guests WHERE id = ?').bind(Number(gid)).first();
  if (!g) throw notFound('Invitado no encontrado.');
  await eventFor(env, user, g.event_id);
  if (b.undo) {
    if (!g.checked_in_at) return { ok: true };
    if (!user.is_owner && !(g.checked_in_by === user.id && Date.now() - g.checked_in_at < 10 * 60000)) throw forbidden('Solo puedes deshacer lo que marcaste en los últimos 10 minutos. Pide a gerencia que lo corrija.');
    await env.DB.prepare('UPDATE event_guests SET checked_in_at = NULL, checked_in_by = NULL WHERE id = ?').bind(g.id).run();
    await audit(env, user, 'evento_ingreso_deshecho', 'event_guest', g.id, { name: g.name });
    return { ok: true };
  }
  if (g.checked_in_at) {
    const who = await env.DB.prepare('SELECT name FROM users WHERE id = ?').bind(g.checked_in_by).first();
    throw bad(`${g.name} ya entró${who ? ` (lo marcó ${who.name})` : ''}.`);
  }
  await env.DB.prepare('UPDATE event_guests SET checked_in_at = ?, checked_in_by = ? WHERE id = ? AND checked_in_at IS NULL').bind(Date.now(), user.id, g.id).run();
  await audit(env, user, 'evento_ingreso', 'event_guest', g.id, { name: g.name, event: g.event_id });
  return { ok: true };
}
