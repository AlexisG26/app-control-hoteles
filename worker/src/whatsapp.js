// WhatsApp (WhatsApp Business Platform · Cloud API de Meta).
// 1. El día de salida, a la hora del hotel (8:30 a. m. en ProKinto), se le envía al huésped una plantilla
//    con dos botones: "Sí, una noche más" y "No, hoy salgo".
// 2. Meta avisa la respuesta en /api/whatsapp/webhook:
//    · Se queda → se agrega 1 noche a la misma habitación (cobro Pendiente) y se avisa a recepción.
//    · Sale     → se le agradece y se le recuerda la hora de salida.
// Secretos: WHATSAPP_TOKEN, WHATSAPP_PHONE_ID, WHATSAPP_VERIFY_TOKEN, WHATSAPP_APP_SECRET.
// Sin WHATSAPP_TOKEN no se envía nada (la app funciona igual).
import { json, localDate, localTime, addDays, localToUtc, timingSafeEqual, enc } from './util.js';
import { extendStay } from './ops.js';
import { notify, usersWithRole } from './notify.js';

const GRAPH = 'https://graph.facebook.com/v21.0';
// Lo que se le dice al huésped sobre la salida (la app hace la salida automática a las 11:15).
const SALIDA = '11:00 a. m. (a más tardar 11:15 a. m.)';

export const waReady = (env) => !!(env.WHATSAPP_TOKEN && env.WHATSAPP_PHONE_ID);

/** Número en formato internacional sin "+" (Honduras: 8 dígitos → 504XXXXXXXX). */
export function normPhone(v) {
  let d = String(v || '').replace(/\D/g, '');
  if (d.startsWith('00')) d = d.slice(2);
  if (d.length === 8) d = '504' + d;
  return d.length >= 10 && d.length <= 15 ? d : null;
}

const firstName = (name) => String(name || '').trim().split(/\s+/)[0] || 'estimado huésped';
const fechaLarga = (dateStr) => {
  const [y, m, d] = dateStr.split('-').map(Number);
  const t = new Date(Date.UTC(y, m - 1, d));
  const dias = ['domingo', 'lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado'];
  const meses = ['enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'];
  return `${dias[t.getUTCDay()]} ${d} de ${meses[m - 1]}`;
};
const lempiras = (n) => 'L ' + Number(n || 0).toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 });

// ---------------- Envío ----------------

async function graphSend(env, payload) {
  const res = await fetch(`${GRAPH}/${env.WHATSAPP_PHONE_ID}/messages`, {
    method: 'POST',
    headers: { authorization: `Bearer ${env.WHATSAPP_TOKEN}`, 'content-type': 'application/json' },
    body: JSON.stringify({ messaging_product: 'whatsapp', ...payload }),
  });
  const data = await res.json().catch(() => ({}));
  if (!res.ok) return { ok: false, error: data?.error?.message || `HTTP ${res.status}` };
  return { ok: true, id: data?.messages?.[0]?.id || null };
}

async function logMsg(env, m) {
  await env.DB.prepare(
    `INSERT OR IGNORE INTO wa_messages (wa_id, hotel_id, stay_id, direction, phone, kind, body, status, error, created_at) VALUES (?,?,?,?,?,?,?,?,?,?)`,
  ).bind(m.wa_id ?? null, m.hotel_id ?? null, m.stay_id ?? null, m.direction, m.phone, m.kind ?? null, m.body ?? null, m.status ?? null, m.error ?? null, Date.now()).run();
}

/** Texto libre (solo dentro de las 24 h después de que el huésped escribió o tocó un botón). */
export async function sendText(env, to, text, meta = {}) {
  if (!waReady(env)) return { ok: false, error: 'WhatsApp no configurado' };
  const r = await graphSend(env, { to, type: 'text', text: { body: text } });
  await logMsg(env, { ...meta, wa_id: r.id, direction: 'sale', phone: to, body: text, status: r.ok ? 'enviado' : 'fallido', error: r.error });
  return r;
}

/** Plantilla aprobada del día de salida, con los botones que llevan el número de estadía. */
export async function sendCheckoutTemplate(env, { to, guest, hotelName, room, stayId, hotelId }) {
  const name = env.WHATSAPP_TEMPLATE || 'recordatorio_salida';
  const lang = env.WHATSAPP_TEMPLATE_LANG || 'es';
  const params = [firstName(guest), hotelName, String(room)];
  const r = await graphSend(env, {
    to, type: 'template',
    template: {
      name, language: { code: lang },
      components: [
        { type: 'body', parameters: params.map((text) => ({ type: 'text', text })) },
        { type: 'button', sub_type: 'quick_reply', index: '0', parameters: [{ type: 'payload', payload: `QUEDA:${stayId}` }] },
        { type: 'button', sub_type: 'quick_reply', index: '1', parameters: [{ type: 'payload', payload: `SALE:${stayId}` }] },
      ],
    },
  });
  await logMsg(env, { wa_id: r.id, hotel_id: hotelId, stay_id: stayId, direction: 'sale', phone: to, kind: 'recordatorio', body: `[plantilla ${name}] ${params.join(' | ')}`, status: r.ok ? 'enviado' : 'fallido', error: r.error });
  return r;
}

// ---------------- Tarea programada (cada 5 minutos) ----------------

/** Envía el mensaje del día de salida a cada huésped que sale hoy, entre la hora de envío y la hora de salida. */
export async function checkoutReminders(env, now = Date.now()) {
  if (!waReady(env)) return 0;
  const { results: hotels } = await env.DB.prepare('SELECT * FROM hotels WHERE wa_enabled = 1').all();
  const t = localTime(env, now);
  const today = localDate(env, now);
  let n = 0;
  for (const h of hotels) {
    if (t < (h.wa_send_time || '08:30') || t >= h.checkout_time) continue;
    const { results: stays } = await env.DB.prepare(
      `SELECT s.id, s.guest, s.company, r.number, g.phone FROM stays s
         JOIN rooms r ON r.id = s.room_id JOIN guests g ON g.id = s.guest_id
        WHERE s.hotel_id = ? AND s.kind = 'noche' AND s.checked_out_at IS NULL AND (s.wa_sent_at IS NULL OR s.wa_sent_at < ?)
          AND s.due_out_at >= ? AND s.due_out_at < ? AND g.phone IS NOT NULL AND g.phone <> ''`,
    ).bind(h.id, localToUtc(env, today, '00:00'), localToUtc(env, today, '00:00'), localToUtc(env, addDays(today, 1), '00:00')).all();
    for (const s of stays) {
      const to = normPhone(s.phone);
      // Se marca antes de enviar: nunca se le manda dos veces el mismo día (si extiende, mañana se le escribe de nuevo).
      const mark = await env.DB.prepare('UPDATE stays SET wa_sent_at = ?, wa_reply = NULL, wa_reply_at = NULL WHERE id = ? AND (wa_sent_at IS NULL OR wa_sent_at < ?)')
        .bind(now, s.id, localToUtc(env, today, '00:00')).run();
      if (!mark.meta.changes || !to) continue;
      const r = await sendCheckoutTemplate(env, { to, guest: s.guest, hotelName: h.name, room: s.number, stayId: s.id, hotelId: h.id });
      if (r.ok) n++;
      else console.error('whatsapp plantilla', s.id, r.error);
    }
  }
  return n;
}

// ---------------- Webhook de Meta ----------------

/** GET: Meta verifica la URL del webhook. */
export function verifyWebhook(env, url) {
  const q = url.searchParams;
  if (q.get('hub.mode') === 'subscribe' && env.WHATSAPP_VERIFY_TOKEN && q.get('hub.verify_token') === env.WHATSAPP_VERIFY_TOKEN) {
    return new Response(q.get('hub.challenge') || '', { status: 200, headers: { 'content-type': 'text/plain' } });
  }
  return new Response('Prohibido', { status: 403 });
}

async function validSignature(env, raw, header) {
  if (!env.WHATSAPP_APP_SECRET || !header?.startsWith('sha256=')) return false;
  const key = await crypto.subtle.importKey('raw', enc(env.WHATSAPP_APP_SECRET), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  const mac = new Uint8Array(await crypto.subtle.sign('HMAC', key, raw));
  const hex = [...mac].map((b) => b.toString(16).padStart(2, '0')).join('');
  return timingSafeEqual(hex, header.slice(7).toLowerCase());
}

/** POST: mensajes y estados que manda Meta. Siempre responde 200 si la firma es válida. */
export async function handleWebhook(req, env) {
  const raw = new Uint8Array(await req.arrayBuffer());
  if (!(await validSignature(env, raw, req.headers.get('x-hub-signature-256')))) return new Response('Firma inválida', { status: 401 });
  let data;
  try { data = JSON.parse(new TextDecoder().decode(raw)); } catch { return json({ ok: true }); }
  for (const entry of data?.entry || []) {
    for (const ch of entry?.changes || []) {
      const v = ch?.value || {};
      for (const st of v.statuses || []) {
        const map = { sent: 'enviado', delivered: 'entregado', read: 'leido', failed: 'fallido' };
        await env.DB.prepare('UPDATE wa_messages SET status = ?, error = COALESCE(?, error) WHERE wa_id = ?')
          .bind(map[st.status] || st.status, st.errors?.[0]?.title || null, st.id).run();
      }
      for (const m of v.messages || []) {
        try { await onMessage(env, m, v.contacts?.[0]?.profile?.name); } catch (e) { console.error('whatsapp mensaje', e); }
      }
    }
  }
  return json({ ok: true });
}

/** ¿Qué quiso decir? 'QUEDA' | 'SALE' | null, y la estadía si vino en el botón. */
function readAnswer(m) {
  const payload = m.type === 'button' ? m.button?.payload : m.type === 'interactive' ? m.interactive?.button_reply?.id : null;
  const p = String(payload || '').match(/^(QUEDA|SALE):(\d+)$/);
  if (p) return { answer: p[1], stayId: Number(p[2]), text: m.button?.text || m.interactive?.button_reply?.title || p[1] };
  const text = m.type === 'text' ? String(m.text?.body || '') : m.type === 'button' ? String(m.button?.text || '') : '';
  const t = text.normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase().trim();
  if (/^(si|sii+|claro|ok|1)\b|me quedo|quedarme|una noche mas|otra noche/.test(t)) return { answer: 'QUEDA', text };
  if (/^(no|2)\b|hoy salgo|me voy|ya me voy|salgo hoy/.test(t)) return { answer: 'SALE', text };
  return { answer: null, text };
}

async function onMessage(env, m, profileName) {
  const from = normPhone(m.from);
  if (!from) return;
  // Meta puede repetir el aviso: el id del mensaje evita procesarlo dos veces.
  const { answer, stayId, text } = readAnswer(m);
  const ins = await env.DB.prepare(
    `INSERT OR IGNORE INTO wa_messages (wa_id, direction, phone, kind, body, status, created_at) VALUES (?,?,?,?,?,?,?)`,
  ).bind(m.id || null, 'entra', from, m.type === 'button' || m.type === 'interactive' ? 'boton' : 'texto', text || `[${m.type}]`, 'recibido', Date.now()).run();
  if (m.id && !ins.meta.changes) return;
  const msgRow = ins.meta.last_row_id;

  const stay = await findStay(env, from, stayId);
  if (stay) await env.DB.prepare('UPDATE wa_messages SET hotel_id = ?, stay_id = ? WHERE id = ?').bind(stay.hotel_id, stay.id, msgRow).run();

  if (!stay) {
    // No es la respuesta a un recordatorio (p. ej. alguien pregunta por precios): se avisa a recepción.
    const hotelId = (await env.DB.prepare('SELECT id FROM hotels WHERE wa_enabled = 1 ORDER BY id LIMIT 1').first())?.id;
    if (hotelId) {
      await notify(env, await usersWithRole(env, hotelId, ['recepcion']), {
        title: `WhatsApp de +${from}${profileName ? ' · ' + profileName : ''}`,
        body: (text || `[${m.type}]`).slice(0, 300),
        url: `#/hotel/${hotelId}/recepcion`,
      });
    }
    return;
  }

  const hotel = await env.DB.prepare('SELECT * FROM hotels WHERE id = ?').bind(stay.hotel_id).first();
  const meta = { hotel_id: stay.hotel_id, stay_id: stay.id };
  const recep = await usersWithRole(env, stay.hotel_id, ['recepcion'], true);

  if (stay.wa_reply) {
    if (answer && stay.wa_reply !== 'pide_quedarse') {
      await sendText(env, from, stay.wa_reply === 'se_queda'
        ? `Ya tenemos registrada tu noche extra en la habitación ${stay.number}. Si necesitas algo más, con gusto te atiende recepción.`
        : `Ya tenemos registrada tu salida. ¡Gracias por hospedarte en ${hotel.name}!`, { ...meta, kind: 'texto' });
    } else {
      await notify(env, recep, { title: `WhatsApp · Hab. ${stay.number}`, body: `${stay.guest}: ${(text || '').slice(0, 300)}`, url: `#/hotel/${stay.hotel_id}/recepcion` });
    }
    return;
  }

  if (answer === 'QUEDA') {
    try {
      const r = await extendStay(env, null, stay.id, { nights: 1, pay: 'Pendiente' }, { auto: true });
      await env.DB.prepare("UPDATE stays SET wa_reply = 'se_queda', wa_reply_at = ? WHERE id = ?").bind(Date.now(), stay.id).run();
      const salida = localDate(env, r.due_out_at);
      await sendText(env, from,
        `¡Listo, ${firstName(stay.guest)}! 🙌 Agregamos una noche más en la habitación ${stay.number}.\n` +
        `Tu nueva salida es el ${fechaLarga(salida)} a las ${SALIDA}.\n` +
        `El pago de la noche (${lempiras(r.amount)}) lo coordinas con recepción. ¡Gracias por quedarte con nosotros!`,
        { ...meta, kind: 'confirmacion' });
      await notify(env, recep, {
        title: `Hab. ${stay.number} se queda 1 noche más (WhatsApp)`,
        body: `${stay.guest} confirmó por WhatsApp. Se agregó la noche con cobro pendiente de ${lempiras(r.amount)}.`,
        url: `#/hotel/${stay.hotel_id}/recepcion`,
      });
    } catch (e) {
      // La habitación ya la ocupó otra persona, o la estadía ya no se puede extender.
      await env.DB.prepare("UPDATE stays SET wa_reply = 'pide_quedarse', wa_reply_at = ? WHERE id = ?").bind(Date.now(), stay.id).run();
      await sendText(env, from, `Gracias, ${firstName(stay.guest)}. Recepción revisará la disponibilidad de la habitación ${stay.number} y te confirma en un momento.`, { ...meta, kind: 'texto' });
      await notify(env, recep, {
        title: `Hab. ${stay.number}: quiere quedarse otra noche`,
        body: `${stay.guest} pidió por WhatsApp una noche más, pero no se pudo agregar sola (${e.message}). Revísalo y confírmale.`,
        url: `#/hotel/${stay.hotel_id}/recepcion`,
      });
    }
    return;
  }

  if (answer === 'SALE') {
    await env.DB.prepare("UPDATE stays SET wa_reply = 'sale', wa_reply_at = ? WHERE id = ?").bind(Date.now(), stay.id).run();
    await sendText(env, from,
      `¡Gracias por hospedarte en ${hotel.name}, ${firstName(stay.guest)}! 😊 Fue un gusto tenerte con nosotros.\n` +
      `Te recordamos que la hora de salida es a las ${SALIDA}. Por favor deja la llave en recepción.\n` +
      `¡Te esperamos pronto!`,
      { ...meta, kind: 'gracias' });
    await notify(env, recep, { title: `Hab. ${stay.number} confirma salida hoy`, body: `${stay.guest} respondió por WhatsApp que hoy sale.`, url: `#/hotel/${stay.hotel_id}/recepcion` });
    return;
  }

  // Otro mensaje: se le pide usar los botones y recepción lo ve.
  await sendText(env, from, `Hola ${firstName(stay.guest)}, para confirmar responde *SÍ* si te quedas una noche más en la habitación ${stay.number}, o *NO* si hoy sales. Recepción también leerá tu mensaje.`, { ...meta, kind: 'texto' });
  await notify(env, recep, { title: `WhatsApp · Hab. ${stay.number}`, body: `${stay.guest}: ${(text || `[${m.type}]`).slice(0, 300)}`, url: `#/hotel/${stay.hotel_id}/recepcion` });
}

/** La estadía a la que responde: la del botón (si el teléfono coincide) o la última a la que se le escribió en 36 h. */
async function findStay(env, from, stayId) {
  const { results } = await env.DB.prepare(
    `SELECT s.*, r.number, g.phone FROM stays s JOIN rooms r ON r.id = s.room_id JOIN guests g ON g.id = s.guest_id
      WHERE s.wa_sent_at IS NOT NULL AND s.wa_sent_at >= ? ${stayId ? 'AND s.id = ?' : ''} ORDER BY s.wa_sent_at DESC LIMIT 50`,
  ).bind(Date.now() - 36 * 3600000, ...(stayId ? [stayId] : [])).all();
  return results.find((s) => normPhone(s.phone) === from) || null;
}
