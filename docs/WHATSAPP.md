# WhatsApp del día de salida (ProKinto)

## Qué hace

1. **8:30 a. m. del día de salida**: la app le escribe por WhatsApp a cada huésped de ProKinto que sale hoy (si se registró su celular en la entrada). El mensaje trae dos botones: **"Sí, una noche más"** y **"No, hoy salgo"**.
2. **Si toca "Sí"** (o escribe *sí*, *me quedo*…): la app agrega **1 noche** en la misma habitación, con la misma tarifa y cobro **Pendiente**, le confirma la nueva salida y avisa a recepción para cobrar.
   - Si la habitación ya la ocupó otra persona, no se agrega sola: recepción recibe el aviso para confirmarle.
3. **Si toca "No"**: le agradece por hospedarse y le recuerda que la salida es a las **11:00 a. m. (a más tardar 11:15)**. Recepción recibe el aviso.
4. **Salida automática de ProKinto: 11:15 a. m.**
5. Si escribe otra cosa, o escribe alguien que no es huésped, recepción recibe el mensaje como aviso en la app.
6. Si el huésped extiende, al día siguiente a las 8:30 se le vuelve a escribir.

La noche extra cuenta para la comisión de quien registró la reserva, igual que una extensión normal.

## Lo que hay que configurar (una sola vez)

### 1. Número y cuenta en Meta
1. Un número **solo para ProKinto** que **no** esté en WhatsApp normal ni en WhatsApp Business (si ya lo está, hay que borrar esa cuenta primero). Puede ser un chip nuevo o un fijo (se verifica por llamada).
2. Entra a **business.facebook.com** y crea (o usa) el portafolio de empresa de ProKinto.
3. Entra a **developers.facebook.com** → *Mis apps* → *Crear app* → tipo **Empresa** → agrega el producto **WhatsApp**.
4. En *WhatsApp → Configuración de la API* agrega el número de ProKinto y verifícalo con el código.
5. Agrega un método de pago en la cuenta de WhatsApp (Meta cobra por mensaje de plantilla).

### 2. Plantilla del mensaje
En *WhatsApp Manager → Plantillas de mensajes → Crear plantilla*:

- **Categoría**: Utilidad
- **Nombre**: `recordatorio_salida`
- **Idioma**: Español (`es`)
- **Cuerpo**:

  > Hola {{1}} 👋, gracias por hospedarte en {{2}}. Hoy es tu día de salida de la habitación {{3}}. ¿Te gustaría quedarte una noche más? Si hoy sales, te recordamos que la hora de salida es a las 11:00 a. m. (a más tardar 11:15 a. m.).

  Ejemplos para Meta: {{1}} = `Luis`, {{2}} = `ProKinto`, {{3}} = `503`
- **Botones** → *Respuesta rápida* (en este orden):
  1. `Sí, una noche más`
  2. `No, hoy salgo`

Espera a que Meta la apruebe (normalmente minutos u horas).

### 3. Token permanente
En *business.facebook.com → Configuración → Usuarios del sistema*: crea un usuario del sistema (administrador), asígnale la app y la cuenta de WhatsApp, y **genera un token** con los permisos `whatsapp_business_messaging` y `whatsapp_business_management`, sin vencimiento.

### 4. Secretos en Cloudflare
En Cloudflare → *Workers* → **control-hoteles-api** → *Configuración* → *Variables y secretos*, agrega como **Secreto**:

| Nombre | Valor |
|---|---|
| `WHATSAPP_TOKEN` | El token permanente del paso 3 |
| `WHATSAPP_PHONE_ID` | *Identificador del número de teléfono* (en *Configuración de la API*) |
| `WHATSAPP_VERIFY_TOKEN` | Una palabra secreta que tú inventes (ej. `prokinto-2026-xyz`) |
| `WHATSAPP_APP_SECRET` | *Clave secreta de la app* (app → *Configuración de la app* → *Básica*) |

Los secretos se quedan aunque se vuelva a publicar la API.

### 5. Webhook (para recibir las respuestas)
En la app de Meta → *WhatsApp → Configuración → Webhook*:
- **URL de devolución de llamada**: `https://DIRECCIÓN-DE-TU-API/api/whatsapp/webhook` (la misma dirección de la API que usa la app)
- **Token de verificación**: el mismo `WHATSAPP_VERIFY_TOKEN`
- Suscríbete al campo **messages**.

### 6. Probar
Con sesión de gerencia, desde la consola o con Claude: `POST /api/whatsapp/test` con `{ "phone": "9999-8888" }` manda la plantilla a ese número.

## Ajustes
- Hora de envío: columna `wa_send_time` del hotel (ProKinto `08:30`).
- Activar en otro hotel: `wa_enabled = 1` en ese hotel.
- Hora de salida automática: la de cada hotel (ProKinto `11:15`), se cambia en la app.
- Registro de mensajes enviados y recibidos: tabla `wa_messages`.
