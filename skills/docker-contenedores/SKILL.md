---
name: docker-contenedores
description: Construye y revisa contenedores con Docker y Compose. Genera Dockerfiles pequeños, compose con healthchecks, volúmenes y secretos fuera del repo. Úsala cuando diga "monta esto en Docker", "arregla el compose" o "revisa el contenedor".
---

# Docker y contenedores

## Cuándo usarla

- Hay que empaquetar una app en una imagen o escribir un `docker-compose.yml`.
- Un contenedor no arranca, no tiene salud o es demasiado grande.
- Hay que revisar redes, permisos, volúmenes y seguridad de una imagen.

Ejemplo: "Empaqueta esta API de FastAPI en Docker con healthcheck y un compose para ella y PostgreSQL."

## Reglas

- Imagen base fijada por versión o digest. No uses `latest` en producción.
- Imagen multi-etapa cuando el lenguaje lo permita. Copia solo lo necesario y usa `.dockerignore`.
- Usuario sin privilegios. No montes el socket de Docker salvo que el usuario lo acepte.
- Nunca metas secretos en `ARG`, `ENV`, en el Dockerfile ni en el compose versionado. Usa `.env` fuera del repo o Docker secrets.
- Puertos internos con `expose`. Publica en `127.0.0.1` o detrás de proxy si no hace falta exposición pública.
- Usa volúmenes con nombre para los datos. Indica rutas de datos y de backup.
- Comprueba: build, arranque, healthcheck y logs. No digas que funciona sin verlo.

## Pasos

1. **Analiza.** Pide el lenguaje, las dependencias, el `Dockerfile` y el compose actual. Mira el puerto y los datos persistidos.
2. **Dockerfile.** Multi-etapa, `COPY` por capas de dependencias, `HEALTHCHECK` si no lo pone el compose, usuario no root, versión fija.
3. **Compose.** Servicio, `restart`, `healthcheck`, `depends_on` con condición `service_healthy`, volúmenes con nombre, red interna.
4. **Secretos.** `.env.example` con nombres vacíos. `.env` en `.gitignore`. Revisa el diff antes de commit.
5. **Build y prueba.** `docker compose config`, `docker compose up -d --build`, `docker ps` y `docker compose logs`. Verifica que el healthcheck pasa.
6. **Seguridad.** `trivy image` y `docker scout` o `hadolint`. Reduce capas y permisos.
7. **Backup.** Documenta qué volumen guarda los datos y cómo se restauran.

## Herramientas de referencia

| Herramienta | Para qué |
|---|---|
| `docker` / `docker compose` | Build, arranque y logs |
| `hadolint` | Buenas prácticas en Dockerfile |
| `trivy image` | CVEs y secretos en la imagen |
| `docker scout` | Vulnerabilidades y base recomendada |
| `dive` | Ver capas y tamaño de la imagen |
| `lazydocker` | Inspección interactiva |
| `watchtower` | Actualización de imágenes (si se pide) |

## Salida

Archivos creados o cambiados, comandos de arranque, resultado del healthcheck y del escaneo. Si no pudiste arrancar el contenedor, dilo.
