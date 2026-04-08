# Docker Environment

Este proyecto provee la infraestructura base necesaria para trabajar localmente con los microservicios del ecosistema. Está compuesto por un `docker-compose.yml` que levanta todos los servicios de soporte, de modo que los microservicios (también corriendo en Docker) puedan conectarse a ellos a través de una red compartida.

---

## Servicios incluidos

| Servicio            | Puerto(s)       | Descripción                                                        |
| ------------------- | --------------- | ------------------------------------------------------------------ |
| **RabbitMQ**        | `5672`, `15672` | Broker de mensajería. UI en `http://localhost:15672` (guest/guest) |
| **PostgreSQL**      | `5432`          | Base de datos relacional                                           |
| **PubSub Emulator** | `8085`          | Emulador local de Google Cloud Pub/Sub                             |

Todos los servicios se conectan a la red Docker `local_network`, a la cual también deben conectarse los microservicios para poder comunicarse con esta infraestructura.

---

## Requisitos previos

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) instalado y corriendo
- Variable de entorno `M2_HOME` configurada apuntando al directorio de instalación de Maven

  ```bash
  # Ejemplo en ~/.bashrc o ~/.zshrc
  export M2_HOME=/usr/local/apache-maven/apache-maven-3.x.x
  export PATH=$M2_HOME/bin:$PATH
  ```

  > ⚠️ Sin `M2_HOME` configurado, los microservicios que dependan de Maven no podrán compilar ni ejecutarse correctamente.

---

## Levantar el ambiente

```bash
docker-compose up -d
```

Para detenerlo:

```bash
docker-compose down
```

---

## PubSub Emulator

La configuración de tópicos y suscripciones del emulador se encuentra en `pubsub/`. Consulta el [instructivo de uso con Postman](pubsub/README.md) para más detalles sobre cómo operar con el emulador.
