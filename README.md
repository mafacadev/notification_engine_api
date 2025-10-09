# 📑 Definición de Alcance y Propósito

## Proyecto: `Notification Engine API`

Este documento detalla el **por qué** (propósito) y el **qué** (alcance funcional) del microservicio.

---

## 1. El Por Qué (Propósito y Valor)

### A. Justificación del Microservicio

El **Notification Engine API** es un microservicio construido en Ruby on Rails cuyo objetivo principal es **manejar la orquestación y el envío de comunicaciones de salida** (emails, mensajes de texto, notificaciones de Slack, etc.) de manera **asíncrona** y **no bloqueante**.

El motor permite que los sistemas clientes soliciten el envío de comunicaciones sin tener que esperar la respuesta de un proveedor externo (ej. Mailgun o SendGrid), garantizando una experiencia de usuario rápida y eficiente en la aplicación principal.

### B. Beneficios Clave

| Beneficio                             | Descripción                                                                                                   |
| :------------------------------------ | :------------------------------------------------------------------------------------------------------------- |
| **Escalabilidad**               | La aplicación principal no está limitada por el rendimiento de servicios de terceros.                        |
| **Fiabilidad**                  | Si un servicio externo falla, la tarea se reintenta automáticamente por Sidekiq hasta que tiene éxito.       |
| **Experiencia de Usuario (UX)** | La respuesta al cliente es instantánea, sin demoras por el envío de correos.                                 |
| **Lógica Unificada**           | Centralizamos las reglas de negocio de notificaciones (ej. no enviar correos de madrugada) en un único lugar. |

---

## 2. El Qué (Alcance Funcional)

El alcance del `Notification Engine API` se limita a las siguientes funcionalidades:

### A. Funcionalidad de la API (Sincrónico)

1. **Recepción de Solicitud:** Exponer un *endpoint* único (`POST /api/v1/notifications`) para recibir solicitudes de notificación por JSON.
2. **Validación de Entrada:** Validar la estructura del JSON entrante (ej. que contenga `recipient`, `kind` y `payload`).
3. **Encabezamiento en Cola:** Almacenar la solicitud en la base de datos como **`pending`** y encolar inmediatamente el trabajo en Sidekiq para su procesamiento asíncrono.
4. **Respuesta Síncrona:** Responder a la aplicación cliente con un `HTTP 202 Accepted` (Aceptado) y el ID de la solicitud, confirmando que la tarea fue encolada, **no que fue enviada**.

### B. Funcionalidad del Worker (Asíncrono)

1. **Procesamiento de Colas:** Un *Worker* de Sidekiq recibe la tarea y extrae los datos de la notificación.
2. **Lógica de Tiempo (`business_time`):** Si la notificación se recibe fuera del horario laboral (ej. 9:00 a 17:00), el *Worker* la reprograma automáticamente para que se ejecute a la mañana siguiente.
3. **Formateo:** Utilizar **`blueprinter`** para estandarizar y limpiar el cuerpo del mensaje antes de llamar a los servicios de terceros.
4. **Ejecución de Envío:**
   * Si `kind` es `email`, usar un *Mail Client*.
   * Si `kind` es `slack`, usar la gema `slack-ruby-client`.
   * Actualizar el estado del registro a **`sent`** o **`failed`** en la base de datos al finalizar.

---

## 3. Entregables y Estructuras Clave

| Entregable             | Tipo de Archivo                                        | Descripción                                                                                  |
| :--------------------- | :----------------------------------------------------- | :-------------------------------------------------------------------------------------------- |
| **Modelo**       | `app/models/notification_request.rb`                 | Representación de la solicitud de notificación en la DB.                                    |
| **Migración**   | `db/migrate/..._create_notification_requests.rb`     | Define la tabla con los campos `status`, `kind`, `recipient` y `payload` (`jsonb`). |
| **Worker**       | `app/workers/notification_worker.rb`                 | Clase Sidekiq que contiene la lógica de envío asíncrono.                                   |
| **Controlador**  | `app/controllers/api/v1/notifications_controller.rb` | Maneja la recepción de peticiones HTTP.                                                      |
| **Serializador** | `app/blueprinters/notification_request_blueprint.rb` | Formatea la respuesta de la API.                                                              |
