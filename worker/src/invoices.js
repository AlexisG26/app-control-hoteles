// Facturas de crédito: junta por empresa las noches que siguen pendientes de pago en el periodo, une las noches
// seguidas de la misma persona y arma las facturas como el talonario: por tipo de habitación y fechas, con los nombres.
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
  const hb = await env.DB.prepare('SELECT billing_clients FROM hotels WHERE id = ?').bind(hotelId).first();
  let billing = []; try { billing = JSON.parse(hb?.billing_clients || '[]'); } catch { /* vacío */ }
  const canon = (company) => {
    const k = nameKey(company);
    const c = billing.find((b) => nameKey(b.name) === k || (b.aliases || []).some((a) => nameKey(a) === k));
    return c ? { name: c.name, rtn: c.rtn || null, legal: c.legal_name || null } : { name: company, rtn: null, legal: null };
  };
  const { results } = await env.DB.prepare(
    `SELECT x.stay_id, x.kind, x.po, x.room, x.local_date, x.nights, x.amount, x.paid_amount, x.company, x.room_type, x.concept,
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
      st = { pos: new Set(), start: x.local_date, kind: x.kind, guest, gkey: x.guest_id ? 'G' + x.guest_id : 'N' + nameKey(guest), company, rooms: new Set(), room_type: x.room_type, nights: 0, total: 0, balance: 0 };
      stays.set(key, st);
    }
    if (x.local_date < st.start) st.start = x.local_date;
    st.rooms.add(x.room);
    if (x.po) st.pos.add(String(x.po).trim());
    st.nights += x.kind === 'hora' ? 0 : (x.nights || 1);
    st.total += x.amount; st.balance += x.amount - (x.paid_amount || 0);
  }
  // 2) Agrupar por empresa (o por persona si no tiene empresa) y unir noches seguidas
  const groups = new Map();
  const sorted = [...stays.values()].filter((s) => s.start >= from && s.start <= to).sort((a, b) => a.start.localeCompare(b.start));
  for (const s of sorted) {
    const cc = canon(s.company);
    const client = cc.name;
    const ck = 'C' + nameKey(cc.name);
    if (!groups.has(ck)) groups.set(ck, { client, client_rtn: cc.rtn, legal_name: cc.legal, is_company: true, lines: [] });
    const g = groups.get(ck);
    const price = s.kind === 'hora' ? r2(s.total) : r2(s.total / Math.max(1, s.nights));
    const prev = s.kind === 'hora' ? null : g.lines.slice().reverse().find((l) => l.gkey === s.gkey && l.kind === 'noche');
    if (prev && prev.to === s.start && prev.price === price) {
      prev.to = addDays(s.start, s.nights); prev.nights += s.nights; prev.total = r2(prev.total + s.total); prev.balance = r2(prev.balance + s.balance);
      s.rooms.forEach((r) => prev.rooms.add(r)); s.pos.forEach((p) => prev.pos.add(p)); prev.stays++;
    } else {
      g.lines.push({ gkey: s.gkey, pos: new Set(s.pos), company_as: s.company, kind: s.kind === 'hora' ? 'hora' : 'noche', guest: s.guest, rooms: new Set(s.rooms), room_type: s.room_type,
        from: s.start, to: s.kind === 'hora' ? s.start : addDays(s.start, s.nights), nights: s.nights, price, total: r2(s.total), balance: r2(s.balance), stays: 1 });
    }
  }
  // Como en el talonario: una factura por tipo de habitación y mismas fechas (del día X al día Y),
  // con la cantidad de habitaciones, el precio por noche y los nombres de todos los huéspedes.
  const MAX_NAMES = 9;
  const splitNames = (g) => String(g || '').split(/\s*,\s*|\s+y\s+/).map((t) => t.trim()).filter(Boolean);
  const out = [];
  for (const g of groups.values()) {
    const buckets = new Map();
    for (const { gkey, pos, ...l } of g.lines) {
      const line = { ...l, rooms: [...l.rooms].sort((a, b) => a.localeCompare(b, 'es', { numeric: true })), pos: [...pos] };
      const k = line.kind === 'hora' ? `H|${line.from}|${line.guest}|${line.price}` : `N|${line.room_type || ''}|${line.from}|${line.to}|${line.price}`;
      if (!buckets.has(k)) buckets.set(k, []);
      buckets.get(k).push(line);
    }
    for (const lines of buckets.values()) {
      // Si son muchos nombres se reparten en varias facturas para que quepan en el talonario
      let chunk = [], names = 0;
      const flush = () => {
        if (!chunk.length) return;
        const guests = chunk.flatMap((l) => splitNames(l.guest));
        const pos = [...new Set(chunk.flatMap((l) => l.pos))];
        out.push({ client: g.client, client_rtn: g.client_rtn, legal_name: g.legal_name, is_company: true, room_type: chunk[0].room_type, kind: chunk[0].kind,
          qty: chunk.length, nights: chunk[0].nights, price: chunk[0].price, guests, guest: guests.join(', '), po: pos.join(', ') || null,
          lines: chunk.map(({ pos: _p, ...l }) => l), total: r2(chunk.reduce((a, l) => a + l.total, 0)), balance: r2(chunk.reduce((a, l) => a + l.balance, 0)),
          from: chunk[0].from, to: chunk[0].to });
        chunk = []; names = 0;
      };
      for (const l of lines) {
        const n = Math.max(1, splitNames(l.guest).length);
        if (chunk.length && names + n > MAX_NAMES) flush();
        chunk.push(l); names += n;
      }
      flush();
    }
  }
  const order = { Sencilla: 1, Doble: 2, Triple: 3 };
  out.sort((a, b) => a.client.localeCompare(b.client, 'es') || a.from.localeCompare(b.from) || (order[a.room_type] || 9) - (order[b.room_type] || 9));
  const last = await env.DB.prepare('SELECT MAX(number) AS n FROM invoices WHERE hotel_id = ?').bind(hotelId).first();
  const hn = await env.DB.prepare('SELECT invoice_next FROM hotels WHERE id = ?').bind(hotelId).first();
  // El que siga: después de la última archivada en la app o del último número usado en el talonario, lo que sea mayor
  const next = Math.max(last?.n ? last.n + 1 : 0, hn?.invoice_next || 0) || null;
  return { from, to, invoices: out, next_number: next };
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
      guest: cleanStr(l.guest, 300), rooms: (Array.isArray(l.rooms) ? l.rooms : []).map((r) => cleanStr(r, 10)).slice(0, 20), room_type: cleanStr(l.room_type, 30) || null,
      kind: l.kind === 'hora' ? 'hora' : 'noche', from: isDate(l.from) ? l.from : null, to: isDate(l.to) ? l.to : null,
      nights: Math.max(0, Math.floor(+l.nights || 0)), price: money(l.price), total: money(l.total), balance: money(l.balance), stays: Math.floor(+l.stays || 1),
    }));
    if (!lines.length) throw bad('Una factura no tiene cargos.');
    const client = cleanStr(v.client, 120);
    if (!client || !isDate(v.from) || !isDate(v.to)) throw bad('Faltan datos de una factura.');
    return { number, client, guest: cleanStr(v.guest, 600) || null, po: cleanStr(v.po, 80) || null, client_rtn: cleanStr(v.client_rtn, 30) || null, is_company: v.is_company ? 1 : 0, from: v.from, to: v.to, lines, total: r2(lines.reduce((a, l) => a + l.total, 0)), balance: r2(lines.reduce((a, l) => a + l.balance, 0)) };
  });
  const nums = clean.map((v) => v.number);
  if (new Set(nums).size !== nums.length) throw bad('Hay números de factura repetidos.');
  for (let i = 0; i < nums.length; i += 90) {
    const part = nums.slice(i, i + 90);
    const used = await env.DB.prepare(`SELECT number FROM invoices WHERE hotel_id = ? AND number IN (${part.map(() => '?').join(',')})`).bind(hotelId, ...part).all();
    if (used.results.length) throw bad(`Ya existe la factura N.º ${String(used.results[0].number).padStart(6, '0')}. Cambia el primer número.`);
  }
  // El talonario sigue después de la más alta archivada
  await env.DB.prepare('UPDATE hotels SET invoice_next = MAX(COALESCE(invoice_next, 0), ?) WHERE id = ?').bind(Math.max(...nums) + 1, hotelId).run();
  const now = Date.now();
  for (const v of clean) {
    await env.DB.prepare(
      `INSERT INTO invoices (hotel_id, number, client, guest, po, client_rtn, is_company, period_from, period_to, lines, total, balance, created_at, created_by) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?)`,
    ).bind(hotelId, v.number, v.client, v.guest, v.po, v.client_rtn, v.is_company, v.from, v.to, JSON.stringify(v.lines), v.total, v.balance, now, user.id).run();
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
