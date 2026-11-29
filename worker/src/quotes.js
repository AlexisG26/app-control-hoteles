// Cotizaciones (contabilidad y gerencia). El PDF se arma en el teléfono con estos datos.
import { bad, notFound, cleanStr, money, localDate, addDays, isDate, daysBetween } from './util.js';
import { requireRole, requireOwner } from './auth.js';
import { audit } from './ops.js';

const STATUSES = ['enviada', 'aceptada', 'rechazada'];

async function hotelWithQuotes(env, hotelId) {
  const h = await env.DB.prepare('SELECT id, name, quote_info FROM hotels WHERE id = ?').bind(hotelId).first();
  if (!h) throw notFound('Hotel no encontrado.');
  if (!h.quote_info) throw bad('Este hotel todavía no tiene cotizaciones configuradas.');
  return { ...h, info: JSON.parse(h.quote_info) };
}

export async function listQuotes(env, user, hotelId) {
  requireRole(user, hotelId, 'contabilidad');
  await hotelWithQuotes(env, hotelId);
  const { results } = await env.DB.prepare(
    `SELECT q.*, u.name AS created_by_name FROM quotes q LEFT JOIN users u ON u.id = q.created_by
      WHERE q.hotel_id = ? ORDER BY q.year DESC, q.seq DESC LIMIT 300`,
  ).bind(hotelId).all();
  const today = localDate(env);
  return results.map((q) => ({ ...q, items: JSON.parse(q.items), expired: q.status === 'enviada' && q.valid_until < today }));
}

export async function createQuote(env, user, hotelId, b) {
  requireRole(user, hotelId, 'contabilidad');
  const h = await hotelWithQuotes(env, hotelId);
  const client = cleanStr(b.client_name, 120);
  if (!client) throw bad('Escribe el nombre del cliente o la empresa.');
  let checkIn = null, checkOut = null, nights = Math.max(1, Math.min(365, Math.floor(+b.nights || 1)));
  if (b.check_in || b.check_out) {
    if (!isDate(b.check_in) || !isDate(b.check_out) || b.check_out <= b.check_in) throw bad('Revisa las fechas de entrada y salida.');
    checkIn = b.check_in; checkOut = b.check_out; nights = daysBetween(checkIn, checkOut);
    if (nights > 365) throw bad('Máximo 365 noches.');
  }
  const items = (Array.isArray(b.items) ? b.items : []).map((it) => ({ type: cleanStr(it.type, 40), qty: Math.floor(+it.qty || 0), price: money(it.price), desc: cleanStr(it.desc, 240) || undefined }))
    .filter((it) => it.type && it.qty > 0);
  if (!items.length) throw bad('Agrega al menos una habitación.');
  if (items.some((it) => !(it.price > 0) || it.qty > 50)) throw bad('Revisa la cantidad y el precio de cada habitación.');
  const total = Math.round(items.reduce((a, it) => a + it.qty * it.price, 0) * nights * 100) / 100;
  const today = localDate(env);
  const year = Number(today.slice(0, 4));
  const validUntil = addDays(today, Math.max(1, Number(h.info.valid_days) || 15));
  for (let attempt = 0; attempt < 5; attempt++) {
    // Consecutivo continuo (no se reinicia cada año) y desde el número inicial del hotel
    const last = await env.DB.prepare('SELECT MAX(seq) AS s FROM quotes WHERE hotel_id = ?').bind(hotelId).first();
    const seq = Math.max((last?.s || 0) + 1, Number(h.info.start_seq) || 1);
    const number = `${h.info.prefix || hotelId.slice(0, 2).toUpperCase()}-${year}-${String(seq).padStart(4, '0')}`;
    try {
      const r = await env.DB.prepare(
        `INSERT INTO quotes (hotel_id, year, seq, number, client_name, client_rtn, contact, phone, email, check_in, check_out, nights, items, total, notes, conditions, valid_until, created_at, created_by)
         VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)`,
      ).bind(hotelId, year, seq, number, client, cleanStr(b.client_rtn, 30) || null, cleanStr(b.contact, 80) || null, cleanStr(b.phone, 30) || null,
        cleanStr(b.email, 120) || null, checkIn, checkOut, nights, JSON.stringify(items), total, cleanStr(b.notes, 300) || null,
        cleanStr(b.conditions, 2000) || null, validUntil, Date.now(), user.id).run();
      await audit(env, user, 'cotizacion', 'quote', r.meta.last_row_id, { number, client, total });
      return { ok: true, id: r.meta.last_row_id, number, total, valid_until: validUntil };
    } catch (e) {
      if (!/UNIQUE/i.test(String(e?.message))) throw e;
    }
  }
  throw bad('No se pudo numerar la cotización. Intenta de nuevo.');
}

export async function setQuoteStatus(env, user, id, b) {
  const q = await env.DB.prepare('SELECT * FROM quotes WHERE id = ?').bind(Number(id)).first();
  if (!q) throw notFound('Cotización no encontrada.');
  requireRole(user, q.hotel_id, 'contabilidad');
  if (!STATUSES.includes(b.status)) throw bad('Estado no válido.');
  await env.DB.prepare('UPDATE quotes SET status = ? WHERE id = ?').bind(b.status, q.id).run();
  await audit(env, user, 'cotizacion_estado', 'quote', q.id, { number: q.number, status: b.status });
  return { ok: true };
}

/** Gerencia: cuentas bancarias para transferencias que salen en el PDF de la cotización. */
export async function setQuoteAccounts(env, user, hotelId, b) {
  requireOwner(user);
  const h = await hotelWithQuotes(env, hotelId);
  const accounts = (Array.isArray(b.accounts) ? b.accounts : []).slice(0, 4).map((a) => ({
    bank: cleanStr(a.bank, 60), type: cleanStr(a.type, 40), number: cleanStr(a.number, 40), holder: cleanStr(a.holder, 80),
  })).filter((a) => a.bank || a.number);
  if (accounts.some((a) => !a.bank || !a.number)) throw bad('Cada cuenta necesita el banco y el número de cuenta.');
  const info = { ...h.info, accounts };
  await env.DB.prepare('UPDATE hotels SET quote_info = ? WHERE id = ?').bind(JSON.stringify(info), h.id).run();
  await audit(env, user, 'cotizacion_cuentas', 'hotel', h.id, { cuentas: accounts.length });
  return { ok: true, accounts };
}
