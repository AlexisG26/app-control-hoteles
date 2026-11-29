// Soportes de la reserva: cédula del huésped (frente y reverso) y firma digital.
// Se guardan en R2 (privado) y solo se ven con sesión: recepción mientras el huésped está (y 2 días después),
// contabilidad y gerencia siempre.
import { bad, notFound, forbidden } from './util.js';
import { can, requireRole } from './auth.js';
import { audit } from './ops.js';

const KINDS = { cedula_frente: 'Cédula (frente)', cedula_reverso: 'Cédula (reverso)', firma: 'Firma del huésped' };
const RECEPTION_WINDOW = 2 * 86400000;

async function stayFor(env, stayId) {
  const s = await env.DB.prepare('SELECT id, hotel_id, guest, checked_out_at, checkout_mode FROM stays WHERE id = ?').bind(Number(stayId)).first();
  if (!s) throw notFound('Reserva no encontrada.');
  return s;
}
function canSee(user, s) {
  if (user.is_owner || can(user, s.hotel_id, 'contabilidad')) return true;
  if (!can(user, s.hotel_id, 'recepcion')) return false;
  return !s.checked_out_at || Date.now() - s.checked_out_at < RECEPTION_WINDOW;
}

export async function uploadStayDoc(env, user, stayId, form) {
  const s = await stayFor(env, stayId);
  if (!can(user, s.hotel_id, 'contabilidad')) {
    requireRole(user, s.hotel_id, 'recepcion');
    if (!canSee(user, s)) throw forbidden('Esta reserva ya terminó. Pídele a contabilidad que agregue el documento.');
  }
  if (s.checkout_mode === 'cancelada') throw bad('Esta reserva fue cancelada.');
  const kind = String(form.get('kind') || '');
  if (!KINDS[kind]) throw bad('Tipo de documento no válido.');
  const file = form.get('file');
  if (!file || !file.size) throw bad(kind === 'firma' ? 'Falta la firma.' : 'Falta la foto de la cédula.');
  if (!env.PHOTOS) throw bad('El almacenamiento de fotos no está configurado.');
  if (file.size > 8 * 1024 * 1024) throw bad('La imagen pesa más de 8 MB.');
  if (!/^image\/(jpeg|png|webp|heic|heif)$/.test(file.type)) throw bad('La imagen debe ser JPG, PNG, WEBP o HEIC.');
  const ext = { 'image/png': 'png', 'image/webp': 'webp', 'image/heic': 'heic', 'image/heif': 'heif' }[file.type] || 'jpg';
  const key = `docs/${s.hotel_id}/${s.id}/${kind}-${Date.now()}.${ext}`;
  await env.PHOTOS.put(key, file.stream(), { httpMetadata: { contentType: file.type } });
  // Una foto nueva del mismo tipo reemplaza la anterior
  const { results: old } = await env.DB.prepare('SELECT id, r2_key FROM stay_docs WHERE stay_id = ? AND kind = ?').bind(s.id, kind).all();
  for (const o of old) { try { await env.PHOTOS.delete(o.r2_key); } catch { /* */ } }
  await env.DB.prepare('DELETE FROM stay_docs WHERE stay_id = ? AND kind = ?').bind(s.id, kind).run();
  const r = await env.DB.prepare('INSERT INTO stay_docs (stay_id, hotel_id, kind, r2_key, created_at, created_by) VALUES (?,?,?,?,?,?)')
    .bind(s.id, s.hotel_id, kind, key, Date.now(), user.id).run();
  await audit(env, user, kind === 'firma' ? 'firma_huesped' : 'cedula_huesped', 'stay', s.id, { tipo: KINDS[kind], reemplaza: old.length > 0 });
  return { ok: true, id: r.meta.last_row_id };
}

export async function listStayDocs(env, user, stayId) {
  const s = await stayFor(env, stayId);
  if (!canSee(user, s)) throw forbidden();
  const { results } = await env.DB.prepare(
    `SELECT d.id, d.kind, d.created_at, u.name AS created_by_name FROM stay_docs d LEFT JOIN users u ON u.id = d.created_by
      WHERE d.stay_id = ? ORDER BY d.kind`,
  ).bind(s.id).all();
  return results.map((d) => ({ ...d, label: KINDS[d.kind] }));
}

export async function getDoc(env, user, docId) {
  const d = await env.DB.prepare('SELECT d.*, s.checked_out_at, s.hotel_id AS sh FROM stay_docs d JOIN stays s ON s.id = d.stay_id WHERE d.id = ?').bind(Number(docId)).first();
  if (!d) throw notFound('Documento no encontrado.');
  if (!canSee(user, { hotel_id: d.hotel_id, checked_out_at: d.checked_out_at })) throw forbidden();
  const obj = await env.PHOTOS.get(d.r2_key);
  if (!obj) throw notFound('Imagen no encontrada.');
  return new Response(obj.body, { headers: { 'content-type': obj.httpMetadata?.contentType || 'image/jpeg', 'cache-control': 'private, no-store' } });
}
