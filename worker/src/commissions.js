// Comisiones por reserva (solo gerencia): quien registra la reserva gana la comisión de su regla.
import { bad, notFound, money, localDate, isDate, cleanStr } from './util.js';
import { audit } from './ops.js';
import { requireOwner, requireRole, can } from './auth.js';

/** Al registrar un cobro de hospedaje (entrada o extensión): si quien lo registra tiene comisión en ese hotel, queda guardada en el cobro (por noche). */
export async function applyCommission(env, saleId, hotelId, userId) {
  const r = await env.DB.prepare('SELECT amount FROM commission_rules WHERE hotel_id = ? AND user_id = ?').bind(hotelId, userId).first();
  if (!r || !(r.amount > 0)) return;
  // Por noche: tarifa × noches del cobro (un cobro por horas cuenta como 1)
  await env.DB.prepare('UPDATE sales SET commission_user_id = ?, commission_rate = ?, commission_amount = ? * MAX(COALESCE(nights, 0), 1) WHERE id = ? AND commission_user_id IS NULL')
    .bind(userId, r.amount, r.amount, saleId).run();
}

const monthOk = (m) => /^\d{4}-(0[1-9]|1[0-2])$/.test(m || '');
const nextMonth = (m) => { const [y, mo] = m.split('-').map(Number); return mo === 12 ? `${y + 1}-01` : `${y}-${String(mo + 1).padStart(2, '0')}`; };

// Gerencia ve todos los hoteles; contabilidad solo el hotel que lleva. Recepción nunca.
function scopeHotels(user, hotelParam) {
  if (user.is_owner) return hotelParam || null;
  if (!hotelParam) throw bad('Elige el hotel.');
  requireRole(user, hotelParam, 'contabilidad');
  return hotelParam;
}

export async function commissionReport(env, user, q) {
  const onlyHotel = scopeHotels(user, q.get('hotel'));
  const month = monthOk(q.get('month')) ? q.get('month') : localDate(env).slice(0, 7);
  const { results: rules } = await env.DB.prepare(
    `SELECT c.hotel_id, h.name AS hotel_name, c.user_id, u.name, c.amount FROM commission_rules c
       JOIN users u ON u.id = c.user_id JOIN hotels h ON h.id = c.hotel_id WHERE u.deleted_at IS NULL ${onlyHotel ? 'AND c.hotel_id = ?' : ''} ORDER BY h.name, u.name`,
  ).bind(...(onlyHotel ? [onlyHotel] : [])).all();
  const { results: items } = await env.DB.prepare(
    `SELECT x.id AS sale_id, x.stay_id, x.hotel_id, h.name AS hotel_name, x.commission_user_id AS user_id, u.name, x.commission_amount AS amount, x.commission_rate AS rate,
            r.number AS room, COALESCE(st.guest, x.concept) AS guest, x.local_date, x.nights, x.kind, x.amount AS sale_total,
            st.checked_out_at, (x.id <> (SELECT MIN(y.id) FROM sales y WHERE y.stay_id = x.stay_id AND y.kind IN ('hospedaje','hora'))) AS is_ext
       FROM sales x JOIN hotels h ON h.id = x.hotel_id LEFT JOIN users u ON u.id = x.commission_user_id
       LEFT JOIN stays st ON st.id = x.stay_id LEFT JOIN rooms r ON r.id = st.room_id
      WHERE x.commission_user_id IS NOT NULL AND x.commission_amount > 0 AND x.voided_at IS NULL
        AND x.local_date >= ? AND x.local_date < ? ${onlyHotel ? 'AND x.hotel_id = ?' : ''} ORDER BY x.local_date, x.id`,
  ).bind(month + '-01', nextMonth(month) + '-01', ...(onlyHotel ? [onlyHotel] : [])).all();
  const { results: payouts } = await env.DB.prepare(
    `SELECT hotel_id, user_id, SUM(amount) AS amount, MAX(created_at) AS paid_at FROM commission_ledger
      WHERE kind = 'pago' AND month = ? AND voided_at IS NULL GROUP BY hotel_id, user_id`).bind(month).all();
  const people = new Map();
  const key = (h, u) => `${h}|${u}`;
  for (const r of rules) people.set(key(r.hotel_id, r.user_id), { hotel_id: r.hotel_id, hotel_name: r.hotel_name, user_id: r.user_id, name: r.name, rate: r.amount, count: 0, nights: 0, total: 0, sales: 0, items: [] });
  for (const it of items) {
    const k = key(it.hotel_id, it.user_id);
    if (!people.has(k)) people.set(k, { hotel_id: it.hotel_id, hotel_name: it.hotel_name, user_id: it.user_id, name: it.name || 'Usuario eliminado', rate: null, count: 0, nights: 0, total: 0, sales: 0, items: [] });
    const p = people.get(k);
    p.count++; p.nights += Math.max(it.nights || 0, 1); p.total += it.amount; p.sales += it.sale_total;
    p.items.push({ sale_id: it.sale_id, stay_id: it.stay_id, date: it.local_date, room: it.room, guest: it.guest, nights: it.nights, kind: it.kind, amount: it.amount, rate: it.rate, sale_total: it.sale_total, open: it.stay_id && !it.checked_out_at, extension: !!it.is_ext });
  }
  for (const p of people.values()) {
    const po = payouts.find((x) => x.hotel_id === p.hotel_id && x.user_id === p.user_id);
    p.paid = po ? { amount: po.amount, paid_at: po.paid_at } : null;
    p.total = Math.round(p.total * 100) / 100;
  }
  const list = [...people.values()].sort((a, b) => b.total - a.total);
  return {
    month, rules, people: list,
    total: Math.round(list.reduce((a, p) => a + p.total, 0) * 100) / 100,
    to_pay: Math.round(list.reduce((a, p) => a + Math.max(0, p.total - (p.paid?.amount || 0)), 0) * 100) / 100,
  };
}

export async function setCommissionRule(env, user, b) {
  requireOwner(user);
  const hotel = await env.DB.prepare('SELECT id FROM hotels WHERE id = ?').bind(String(b.hotel_id || '')).first();
  if (!hotel) throw notFound('Hotel no encontrado.');
  const u = await env.DB.prepare('SELECT id FROM users WHERE id = ? AND deleted_at IS NULL').bind(Number(b.user_id)).first();
  if (!u) throw notFound('Persona no encontrada.');
  const amount = money(b.amount);
  if (!(amount >= 0) || amount > 100000) throw bad('Escribe la comisión en lempiras.');
  if (!amount) await env.DB.prepare('DELETE FROM commission_rules WHERE hotel_id = ? AND user_id = ?').bind(hotel.id, u.id).run();
  else await env.DB.prepare('INSERT INTO commission_rules (hotel_id, user_id, amount) VALUES (?,?,?) ON CONFLICT(hotel_id, user_id) DO UPDATE SET amount = excluded.amount').bind(hotel.id, u.id, amount).run();
  return { ok: true };
}

const r2 = (n) => Math.round(n * 100) / 100;

/** "Marcar pagado" del mes: registra un pago en la cuenta por lo que falta de ese mes; "deshacer" anula los pagos de ese mes. */
export async function setCommissionPaid(env, user, b) {
  if (!user.is_owner) requireRole(user, String(b.hotel_id || ''), 'contabilidad');
  const month = String(b.month || '');
  if (!monthOk(month)) throw bad('Mes no válido.');
  const hid = String(b.hotel_id), uid = Number(b.user_id);
  if (b.paid === false) {
    await env.DB.prepare(`UPDATE commission_ledger SET voided_at = ?, voided_by = ? WHERE hotel_id = ? AND user_id = ? AND month = ? AND kind = 'pago' AND voided_at IS NULL`)
      .bind(Date.now(), user.id, hid, uid, month).run();
    return { ok: true };
  }
  const already = await env.DB.prepare(`SELECT COALESCE(SUM(amount), 0) AS s FROM commission_ledger WHERE hotel_id = ? AND user_id = ? AND month = ? AND kind = 'pago' AND voided_at IS NULL`).bind(hid, uid, month).first();
  const amount = r2(money(b.amount) - already.s);
  if (!(amount > 0)) throw bad('No hay comisión para pagar.');
  await env.DB.prepare(`INSERT INTO commission_ledger (hotel_id, user_id, kind, amount, local_date, month, note, created_at, created_by) VALUES (?,?,?,?,?,?,?,?,?)`)
    .bind(hid, uid, 'pago', amount, localDate(env), month, 'Pago de comisiones de ' + month, Date.now(), user.id).run();
  return { ok: true };
}

/** Cuenta de cada persona: lo ganado por mes + deudas anteriores − pagos. Los pagos se aplican a los meses más viejos primero. */
export async function commissionAccount(env, user, q) {
  const onlyHotel = scopeHotels(user, q.get('hotel'));
  const hb = onlyHotel ? [onlyHotel] : [];
  const { results: earned } = await env.DB.prepare(
    `SELECT x.hotel_id, x.commission_user_id AS user_id, substr(x.local_date, 1, 7) AS month, SUM(x.commission_amount) AS amount, COUNT(*) AS n
       FROM sales x WHERE x.commission_user_id IS NOT NULL AND x.commission_amount > 0 AND x.voided_at IS NULL ${onlyHotel ? 'AND x.hotel_id = ?' : ''}
      GROUP BY x.hotel_id, x.commission_user_id, month`).bind(...hb).all();
  const { results: ledger } = await env.DB.prepare(
    `SELECT l.*, u.name AS created_by_name FROM commission_ledger l LEFT JOIN users u ON u.id = l.created_by
      WHERE l.voided_at IS NULL ${onlyHotel ? 'AND l.hotel_id = ?' : ''} ORDER BY l.local_date, l.id`).bind(...hb).all();
  const { results: rules } = await env.DB.prepare(
    `SELECT c.hotel_id, c.user_id FROM commission_rules c ${onlyHotel ? 'WHERE c.hotel_id = ?' : ''}`).bind(...hb).all();
  const { results: names } = await env.DB.prepare('SELECT u.id, u.name FROM users u').all();
  const { results: hotels } = await env.DB.prepare('SELECT id, name FROM hotels').all();
  const people = new Map();
  const get = (h, u) => {
    const k = `${h}|${u}`;
    if (!people.has(k)) people.set(k, { hotel_id: h, hotel_name: hotels.find((x) => x.id === h)?.name || h, user_id: u, name: names.find((x) => x.id === u)?.name || 'Usuario eliminado', months: new Map(), movements: [] });
    return people.get(k);
  };
  const mon = (p, m) => { if (!p.months.has(m)) p.months.set(m, { month: m, earned: 0, debt: 0, reservations: 0 }); return p.months.get(m); };
  for (const r of rules) get(r.hotel_id, r.user_id);
  for (const e of earned) { const m = mon(get(e.hotel_id, e.user_id), e.month); m.earned = r2(m.earned + e.amount); m.reservations += e.n; }
  for (const l of ledger) {
    const p = get(l.hotel_id, l.user_id);
    if (l.kind === 'deuda') { const m = mon(p, l.month || l.local_date.slice(0, 7)); m.debt = r2(m.debt + l.amount); }
    p.movements.push({ id: l.id, kind: l.kind, amount: l.amount, date: l.local_date, month: l.month, method: l.method, note: l.note, created_at: l.created_at, created_by_name: l.created_by_name });
  }
  const out = [...people.values()].map((p) => {
    const months = [...p.months.values()].sort((a, b) => a.month.localeCompare(b.month));
    const paid = r2(p.movements.filter((m) => m.kind === 'pago').reduce((a, m) => a + m.amount, 0));
    for (const m of months) { m.owed = r2(m.earned + m.debt); m.paid = 0; }
    // Cada pago cubre primero el mes que dice (si dice uno) y lo demás, los meses más viejos pendientes
    for (const mv of p.movements.filter((m) => m.kind === 'pago')) {
      let rest = mv.amount; const cov = [];
      const take = (m) => { const t = r2(Math.min(rest, m.owed - m.paid)); if (t > 0.001) { m.paid = r2(m.paid + t); rest = r2(rest - t); cov.push({ month: m.month, amount: t }); } };
      const own = mv.month && months.find((m) => m.month === mv.month);
      if (own) take(own);
      for (const m of months) { if (rest <= 0.001) break; take(m); }
      mv.covers = cov.sort((a, b) => a.month.localeCompare(b.month)); mv.advance = rest > 0.001 ? rest : 0;
    }
    for (const m of months) m.pending = r2(m.owed - m.paid);
    const owed = r2(months.reduce((a, m) => a + m.owed, 0));
    return { hotel_id: p.hotel_id, hotel_name: p.hotel_name, user_id: p.user_id, name: p.name, months, movements: p.movements.reverse(), owed, paid, balance: r2(owed - paid) };
  }).sort((a, b) => b.balance - a.balance || a.name.localeCompare(b.name, 'es'));
  return { people: out, total_balance: r2(out.reduce((a, p) => a + Math.max(0, p.balance), 0)) };
}

/** Registrar una deuda anterior o un pago (queda documentado con fecha, forma de pago y nota). */
export async function addCommissionMovement(env, user, b) {
  const hid = String(b.hotel_id || '');
  if (!user.is_owner) requireRole(user, hid, 'contabilidad');
  const u = await env.DB.prepare('SELECT id, name FROM users WHERE id = ?').bind(Number(b.user_id)).first();
  if (!u) throw notFound('Persona no encontrada.');
  const kind = b.kind === 'deuda' ? 'deuda' : 'pago';
  const amount = money(b.amount);
  if (!(amount > 0) || amount > 10000000) throw bad('Escribe el monto en lempiras.');
  const date = isDate(b.date) ? b.date : localDate(env);
  if (date > localDate(env)) throw bad('La fecha no puede ser futura.');
  let month = monthOk(b.month) ? b.month : null;
  if (kind === 'deuda' && !month) throw bad('Elige de qué mes es la deuda.');
  const method = kind === 'pago' ? (cleanStr(b.method, 30) || 'Efectivo') : null;
  const note = cleanStr(b.note, 300) || null;
  const r = await env.DB.prepare(`INSERT INTO commission_ledger (hotel_id, user_id, kind, amount, local_date, month, method, note, created_at, created_by) VALUES (?,?,?,?,?,?,?,?,?,?)`)
    .bind(hid, u.id, kind, amount, kind === 'deuda' ? (date.slice(0, 7) === month ? date : month + '-28') : date, month, method, note, Date.now(), user.id).run();
  await audit(env, user, kind === 'pago' ? 'comision_pago' : 'comision_deuda', 'commission', r.meta.last_row_id, { hotel: hid, persona: u.name, monto: amount, mes: month, forma: method });
  return { ok: true, id: r.meta.last_row_id };
}

export async function voidCommissionMovement(env, user, id) {
  requireOwner(user);
  const l = await env.DB.prepare('SELECT * FROM commission_ledger WHERE id = ? AND voided_at IS NULL').bind(Number(id)).first();
  if (!l) throw notFound('Movimiento no encontrado.');
  await env.DB.prepare('UPDATE commission_ledger SET voided_at = ?, voided_by = ? WHERE id = ?').bind(Date.now(), user.id, l.id).run();
  await audit(env, user, 'comision_anulada', 'commission', l.id, { hotel: l.hotel_id, tipo: l.kind, monto: l.amount });
  return { ok: true };
}
