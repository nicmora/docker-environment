# PubSub Emulator - Local: Guía de uso con Postman

## Requisitos previos

- [Postman](https://www.postman.com/downloads/) instalado
- El emulador de PubSub corriendo localmente (ver `docker-compose.yml` en la raíz del proyecto)

---

## 1. Importar la collection

1. Abre Postman
2. Click en **Import**
3. Selecciona el archivo `PubSub Emulator - Local.postman_collection.json`
4. La collection aparecerá en el panel izquierdo

---

## 2. Variables de la collection

La collection ya tiene definidas las siguientes variables. No deberías necesitar modificarlas salvo que cambies la configuración del emulador:

| Variable     | Valor por defecto       | Descripción            |
| ------------ | ----------------------- | ---------------------- |
| `BASE_URL`   | `http://localhost:8085` | URL base del emulador  |
| `PROJECT_ID` | `local-pubsub`          | ID del proyecto PubSub |

Para verlas o editarlas: click en los **tres puntos (...)** de la collection > **Edit** > pestaña **Variables**.

---

## 3. Recursos creados automáticamente

Al iniciar el emulador, el script `pubsub-init.sh` crea automáticamente los siguientes recursos:

| Recurso       | Nombre              |
| ------------- | ------------------- |
| Tópico        | `local-topic`       |
| Suscripción   | `local-subscriber`  |

No se aplican filtros en la suscripción: todos los mensajes publicados en `local-topic` serán recibidos por `local-subscriber`.

---

## 4. Carpetas de la collection

### Topics

| Request      | Método | Descripción                             |
| ------------ | ------ | --------------------------------------- |
| List Topics  | `GET`  | Lista todos los tópicos existentes      |
| Create Topic | `PUT`  | Crea el tópico `local-topic`            |

---

### Subscriptions

| Request             | Método | Descripción                                                         |
| ------------------- | ------ | ------------------------------------------------------------------- |
| List Subscriptions  | `GET`  | Lista todas las suscripciones existentes                            |
| Create Subscription | `PUT`  | Crea la suscripción `local-subscriber` vinculada a `local-topic`    |

El request resultante sería:

```
PUT http://localhost:8085/v1/projects/local-pubsub/subscriptions/local-subscriber
```

Con el body:

```json
{
  "topic": "projects/local-pubsub/topics/local-topic"
}
```

---

### Publish

El request de publicación usa un **Pre-request Script** que convierte automáticamente el body del mensaje a **Base64** antes de enviarlo.

| Request | Tópico destino |
| ------- | -------------- |
| Publish | `local-topic`  |

#### Cómo modificar el payload

1. Abre el request **Publish**
2. Ve a la pestaña **Scripts** > **Pre-request**
3. Modifica el objeto `body` con los datos que quieres enviar:

```javascript
const body = {
  id: "550e8400-e29b-41d4-a716-446655440001",
  fields: {
    // ... campos que necesites
  },
};
pm.variables.set("encodedData", btoa(JSON.stringify(body)));
```

4. En la pestaña **Body**, el campo `data` usa `{{encodedData}}` que es generado automáticamente por el script

---

### Pull

Permite verificar si los mensajes llegaron a la suscripción. Útil para confirmar que el publish funcionó antes de que la aplicación consuma el mensaje.

| Request | Suscripción consultada |
| ------- | ---------------------- |
| Pull    | `local-subscriber`     |

#### Respuesta con mensajes pendientes ✅

```json
{
  "receivedMessages": [
    {
      "ackId": "...",
      "message": {
        "data": "eyJpZCI6Ii4uLiJ9",
        "messageId": "1",
        "publishTime": "2026-03-06T12:00:00Z"
      }
    }
  ]
}
```

#### Respuesta sin mensajes ❌

```json
{}
```

> 💡 Si la aplicación ya consumió el mensaje, el pull devolverá `{}` porque el mensaje fue procesado y eliminado de la suscripción.

---

## 5. Flujo de prueba típico

```
1. Verificar que el emulador esté corriendo
        ↓
2. [Topics] List Topics → confirmar que el tópico existe
        ↓
3. [Subscriptions] List Subscriptions → confirmar que la suscripción existe
        ↓
4. [Publish] Modificar el Pre-request Script con el payload deseado
        ↓
5. [Publish] Ejecutar el request de publish
        ↓
6. [Pull] Ejecutar el pull para confirmar que el mensaje llegó
```
