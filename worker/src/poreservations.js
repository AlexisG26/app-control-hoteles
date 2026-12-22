// Reservas por orden de compra: la empresa pide habitaciones; recepción solo elige en qué habitación va cada una.
import { requireRole } from './auth.js';
import { checkIn, audit } from './ops.js';
import { bad, notFound, cleanStr, posInt, localDate } from './util.js';
import { notify, usersWithRole } from './notify.js';

export async function listPoReservations(env, user, hotelId) {
  requireRole(user, hotelId, 'recepcion', 'contabilidad');
  const today = localDate(env);
  const { results: res } = await env.DB.prepare('SELECT * FROM po_reservations WHERE hotel_id = ? AND closed_at IS NULL ORDER BY created_at').bind(hotelId).all();
  const out = [];
  for (const r of res) {
    const { results: rooms } = await env.DB.prepare(
      `SELECT p.id, p.room_type, p.nights, p.guests, p.stay_id, rm.number AS room FROM po_reservation_rooms p
         LEFT JOIN stays s ON s.id = p.stay_id LEFT JOIN rooms rm ON rm.id = s.room_id WHERE p.reservation_id = ? ORDER BY p.id`).bind(r.id).all();
    out.push({ id: r.id, company: r.company, po: r.po, unit: r.unit, note: r.note, arrival_date: r.arrival_date, rooms });
  }
  const { results: confirm } = await env.DB.prepare(
    `SELECT s.id AS stay_id, s.guest, s.company, s.due_out_at, s.confirmed_on, s.check_in_at, r.id AS room_id, r.number AS room, pr.po
       FROM stays s JOIN rooms r ON r.id = s.room_id JOIN po_reservation_rooms p ON p.id = s.po_slot_id JOIN po_reservations pr ON pr.id = p.reservation_id
      WHERE s.hotel_id = ? AND s.checked_out_at IS NULL ORDER BY r.sort, r.number`).bind(hotelId).all();
  return { reservations: out, stays: confirm.map((s) => ({ ...s, needs_confirm: s.confirmed_on !== today })) };
}

export async function createPoReservation(env, user, hotelId, b) {
  requireRole(user, hotelId, 'contabilidad');
  const company = cleanStr(b.company, 80); const po = cleanStr(b.po, 60);
  if (!company) throw bad('Elige la empresa.');
  if (!po) throw bad('Escribe el número de la orden de compra.');
  const rooms = Array.isArray(b.rooms) ? b.rooms : [];
  if (!rooms.length || rooms.length > 40) throw bad('Agrega al menos una habitación.');
  const r = await env.DB.prepare('INSERT INTO po_reservations (hotel_id, company, po, unit, note, arrival_date, created_at, created_by) VALUES (?,?,?,?,?,?,?,?)')
    .bind(hotelId, company, po, cleanStr(b.unit, 80) || null, cleanStr(b.note, 200) || null, /^\d{4}-\d{2}-\d{2}$/.test(b.arrival_date || '') ? b.arrival_date : null, Date.now(), user.id).run();
  const id = r.meta.last_row_id;
  for (const x of rooms) {
    await env.DB.prepare('INSERT INTO po_reservation_rooms (reservation_id, hotel_id, room_type, nights, guests) VALUES (?,?,?,?,?)')
      .bind(id, hotelId, cleanStr(x.room_type, 30) || null, posInt(x.nights, 120), cleanStr(x.guests, 200) || null).run();
  }
  await audit(env, user, 'orden_compra_reserva', 'po_reservation', id, { hotel: hotelId, company, po, rooms: rooms.length });
  return { ok: true, id };
}

export async function deletePoReservation(env, user, id) {
  const r = await env.DB.prepare('SELECT * FROM po_reservations WHERE id = ?').bind(Number(id)).first();
  if (!r) throw notFound('Orden no encontrada.');
  requireRole(user, r.hotel_id, 'contabilidad');
  await env.DB.prepare('UPDATE po_reservations SET closed_at = ? WHERE id = ?').bind(Date.now(), r.id).run();
  return { ok: true };
}

/** Recepción coloca una habitación de la orden: entrada a crédito de la empresa, con las noches de la orden. */
export async function assignPoRoom(env, user, slotId, b) {
  const slot = await env.DB.prepare('SELECT p.*, r.company, r.po, r.closed_at FROM po_reservation_rooms p JOIN po_reservations r ON r.id = p.reservation_id WHERE p.id = ?').bind(Number(slotId)).first();
  if (!slot || slot.closed_at) throw notFound('Esa habitación de la orden ya no está disponible.');
  requireRole(user, slot.hotel_id, 'recepcion');
  if (slot.stay_id) throw bad('Esa habitación de la orden ya fue asignada.');
  const guest = cleanStr(b.guest, 120) || slot.guests;
  if (!guest) throw bad('Escribe el nombre de los huéspedes.');
  const res = await checkIn(env, user, slot.hotel_id, { room_id: b.room_id, guest, company: slot.company, room_type: slot.room_type, kind: 'noche', nights: slot.nights, pay: 'Pendiente', phone: b.phone, document: b.document });
  const today = localDate(env);
  await env.DB.prepare('UPDATE stays SET po_slot_id = ?, confirmed_on = ? WHERE id = ?').bind(slot.id, today, res.stay_id).run();
  await env.DB.prepare('UPDATE sales SET po = ? WHERE stay_id = ?').bind(slot.po, res.stay_id).run();
  await env.DB.prepare('UPDATE po_reservation_rooms SET stay_id = ?, assigned_at = ?, guests = ? WHERE id = ?').bind(res.stay_id, Date.now(), guest, slot.id).run();
  const left = await env.DB.prepare('SELECT COUNT(*) AS n FROM po_reservation_rooms WHERE reservation_id = ? AND stay_id IS NULL').bind(slot.reservation_id).first();
  if (!left.n) await env.DB.prepare('UPDATE po_reservations SET closed_at = ? WHERE id = ?').bind(Date.now(), slot.reservation_id).run();
  return res;
}

/** Reconfirmación diaria: los huéspedes de la orden siguen en la habitación. */
export async function confirmPoStay(env, user, stayId) {
  const s = await env.DB.prepare('SELECT * FROM stays WHERE id = ?').bind(Number(stayId)).first();
  if (!s || s.checked_out_at) throw notFound('Estadía no encontrada.');
  requireRole(user, s.hotel_id, 'recepcion');
  await env.DB.prepare('UPDATE stays SET confirmed_on = ? WHERE id = ?').bind(localDate(env), s.id).run();
  await audit(env, user, 'confirma_huespedes', 'stay', s.id, {});
  return { ok: true };
}

/** Aviso a recepción (9:00): confirmar que siguen los huéspedes de órdenes de compra. */
export async function poConfirmReminders(env) {
  const today = localDate(env);
  const { results } = await env.DB.prepare(
    `SELECT s.hotel_id, r.number FROM stays s JOIN rooms r ON r.id = s.room_id
      WHERE s.po_slot_id IS NOT NULL AND s.checked_out_at IS NULL AND COALESCE(s.confirmed_on, '') <> ? ORDER BY r.sort, r.number`).bind(today).all();
  const by = new Map();
  for (const x of results) { if (!by.has(x.hotel_id)) by.set(x.hotel_id, []); by.get(x.hotel_id).push(x.number); }
  for (const [hid, nums] of by) {
    await notify(env, await usersWithRole(env, hid, ['recepcion']), {
      title: 'Confirma los huéspedes de orden de compra',
      body: `${nums.length === 1 ? 'Habitación' : 'Habitaciones'} ${nums.join(', ')}: confirma que siguen hospedados.`,
      url: `#/hotel/${hid}/recepcion`,
    });
  }
  return results.length;
}
