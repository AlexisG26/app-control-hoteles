// Facturas de crédito: junta por empresa las noches que siguen pendientes de pago en el periodo y une en una
// sola línea las noches seguidas de la misma persona (del día X al día Y, N noches, precio, total).
import { bad, notFound, cleanStr, money, localDate, addDays, isDate } from './util.js';
import { requireRole, requireOwner } from './auth.js';
import { audit } from './ops.js';
import { nameKey } from './guests.js';

const r2 = (n) => Math.round(n * 100) / 100;

export async function draftInvoices(env, user, hotelId, { from, to } = {}) {
  requireRole(user, hotelId, 'contabilidad');
  const today = localDate(env);
  if (!isDate(to)) to = today;
  if (!isDate(from)) from = '2000-01-01';
  if (from > to) throw bad('Revisa las fechas del periodo.');
  const { results } = await env.DB.prepare(
    `SELECT x.stay_id, x.kind, x.room, x.local_date, x.nights, x.amount, x.paid_amount, x.company, x.room_type, x.concept,
            s.guest, s.guest_id, s.company AS stay_company
       FROM sales x LEFT JOIN stays s ON s.id = x.stay_id
      WHERE x.hotel_id = ? AND x.pay = 'Pendiente' AND x.voided_at IS NULL AND x.kind IN ('hospedaje', 'hora')
        AND x.settled_at IS NULL AND x.paid_amount < x.amount AND COALESCE(x.company, s.company) IS NOT NULL
      ORDER BY x.local_date, x.ts`,
  ).bind(hotelId).all();
  // 1) Una fila por estadía (la estadía y sus extensiones a crédito)
  const stays = new Map();
  for (const x of results) {
    const key = x.stay_id ? 'S' + x.stay_id : 'X' + x.local_date + x.room + x.concept;
    let st = stays.get(key);
    if (!st) {
      const guest = (x.guest || String(x.concept || '').split(' · ')[1] || 'Cliente').replace(/ \(por hora.*$/, '').trim();
      const company = x.company || x.stay_company || null;
      st = { start: x.local_date, kind: x.kind, guest, gkey: x.guest_id ? 'G' + x.guest_id : 'N' + nameKey(guest), company, rooms: new Set(), room_type: x.room_type, nights: 0, total: 0, balance: 0 };
      stays.set(key, st);
    }
    if (x.local_date < st.start) st.start = x.local_date;
    st.rooms.add(x.room);
    st.nights += x.kind === 'hora' ? 0 : (x.nights || 1);
    st.total += x.amount; st.balance += x.amount - (x.paid_amount || 0);
  }
  // 2) Agrupar por empresa (o por persona si no tiene empresa) y unir noches seguidas
  const groups = new Map();
  const sorted = [...stays.values()].filter((s) => s.start >= from && s.start <= to).sort((a, b) => a.start.localeCompare(b.start));
  for (const s of sorted) {
    const client = s.company || s.guest;
    const ck = s.company ? 'C' + nameKey(s.company) : s.gkey;
    if (!groups.has(ck)) groups.set(ck, { client, is_company: !!s.company, lines: [] });
    const g = groups.get(ck);
    const price = s.kind === 'hora' ? r2(s.total) : r2(s.total / Math.max(1, s.nights));
    const prev = s.kind === 'hora' ? null : g.lines.slice().reverse().find((l) => l.gkey === s.gkey && l.kind === 'noche');
    if (prev && prev.to === s.start && prev.price === price) {
      prev.to = addDays(s.start, s.nights); prev.nights += s.nights; prev.total = r2(prev.total + s.total); prev.balance = r2(prev.balance + s.balance);
      s.rooms.forEach((r) => prev.rooms.add(r)); prev.stays++;
    } else {
      g.lines.push({ gkey: s.gkey, kind: s.kind === 'hora' ? 'hora' : 'noche', guest: s.guest, rooms: new Set(s.rooms), room_type: s.room_type,
        from: s.start, to: s.kind === 'hora' ? s.start : addDays(s.start, s.nights), nights: s.nights, price, total: r2(s.total), balance: r2(s.balance), stays: 1 });
    }
  }
  const out = [...groups.values()].map((g) => {
    const lines = g.lines.map(({ gkey, ...l }) => ({ ...l, rooms: [...l.rooms].sort((a, b) => a.localeCompare(b, 'es', { numeric: true })) }));
    return { ...g, lines, total: r2(lines.reduce((a, l) => a + l.total, 0)), balance: r2(lines.reduce((a, l) => a + l.balance, 0)),
      from: lines.reduce((a, l) => (l.from < a ? l.from : a), lines[0].from), to: lines.reduce((a, l) => (l.to > a ? l.to : a), lines[0].to) };
  }).sort((a, b) => b.is_company - a.is_company || a.client.localeCompare(b.client, 'es'));
  const last = await env.DB.prepare('SELECT MAX(number) AS n FROM invoices WHERE hotel_id = ?').bind(hotelId).first();
  return { from, to, invoices: out, next_number: last?.n ? last.n + 1 : null };
}

export async function listInvoices(env, user, hotelId) {
  requireRole(user, hotelId, 'contabilidad');
  const { results } = await env.DB.prepare(
    `SELECT i.*, u.name AS created_by_name FROM invoices i LEFT JOIN users u ON u.id = i.created_by WHERE i.hotel_id = ? ORDER BY i.number DESC LIMIT 500`,
  ).bind(hotelId).all();
  return results.map((i) => ({ ...i, lines: JSON.parse(i.lines) }));
}

/** Archiva un lote de facturas con números seguidos. No se repite un número ya usado. */
export async function saveInvoices(env, user, hotelId, b) {
  requireRole(user, hotelId, 'contabilidad');
  const list = Array.isArray(b?.invoices) ? b.invoices.slice(0, 200) : [];
  if (!list.length) throw bad('No hay facturas para archivar.');
  const clean = list.map((v) => {
    const number = Math.floor(+v.number);
    if (!(number > 0)) throw bad('Número de factura inválido.');
    const lines = (Array.isArray(v.lines) ? v.lines : []).slice(0, 200).map((l) => ({
      guest: cleanStr(l.guest, 120), rooms: (Array.isArray(l.rooms) ? l.rooms : []).map((r) => cleanStr(r, 10)).slice(0, 20), room_type: cleanStr(l.room_type, 30) || null,
      kind: l.kind === 'hora' ? 'hora' : 'noche', from: isDate(l.from) ? l.from : null, to: isDate(l.to) ? l.to : null,
      nights: Math.max(0, Math.floor(+l.nights || 0)), price: money(l.price), total: money(l.total), balance: money(l.balance), stays: Math.floor(+l.stays || 1),
    }));
    if (!lines.length) throw bad('Una factura no tiene cargos.');
    const client = cleanStr(v.client, 120);
    if (!client || !isDate(v.from) || !isDate(v.to)) throw bad('Faltan datos de una factura.');
    return { number, client, is_company: v.is_company ? 1 : 0, from: v.from, to: v.to, lines, total: r2(lines.reduce((a, l) => a + l.total, 0)), balance: r2(lines.reduce((a, l) => a + l.balance, 0)) };
  });
  const nums = clean.map((v) => v.number);
  if (new Set(nums).size !== nums.length) throw bad('Hay números de factura repetidos.');
  const used = await env.DB.prepare(`SELECT number FROM invoices WHERE hotel_id = ? AND number IN (${nums.map(() => '?').join(',')})`).bind(hotelId, ...nums).all();
  if (used.results.length) throw bad(`Ya existe la factura N.º ${String(used.results[0].number).padStart(6, '0')}. Cambia el primer número.`);
  const now = Date.now();
  for (const v of clean) {
    await env.DB.prepare(
      `INSERT INTO invoices (hotel_id, number, client, is_company, period_from, period_to, lines, total, balance, created_at, created_by) VALUES (?,?,?,?,?,?,?,?,?,?,?)`,
    ).bind(hotelId, v.number, v.client, v.is_company, v.from, v.to, JSON.stringify(v.lines), v.total, v.balance, now, user.id).run();
  }
  await audit(env, user, 'facturas_archivadas', 'invoice', nums[0], { hotel: hotelId, numbers: nums, total: r2(clean.reduce((a, v) => a + v.total, 0)) });
  return { ok: true, count: clean.length };
}

export async function deleteInvoice(env, user, id) {
  const inv = await env.DB.prepare('SELECT * FROM invoices WHERE id = ?').bind(Number(id)).first();
  if (!inv) throw notFound('Factura no encontrada.');
  requireOwner(user);
  await env.DB.prepare('DELETE FROM invoices WHERE id = ?').bind(inv.id).run();
  await audit(env, user, 'factura_borrada', 'invoice', inv.number, { hotel: inv.hotel_id, client: inv.client, total: inv.total });
  return { ok: true };
}
