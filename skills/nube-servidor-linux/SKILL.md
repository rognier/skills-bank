---
name: nube-servidor-linux
description: Monta o endurece un servidor Linux y servicios autoalojados. Cubre Nextcloud, hardening de Linux/SSH/nginx/MySQL, TLS con certbot o acme.sh, backups cifrados con restic, monitorización con uptime-kuma y almacenamiento S3 con SeaweedFS o MinIO. Úsala para "monta/arregla la nube", hardening, backup o TLS.
---

# Nube corporativa y servidor Linux

## Cuándo usarla

- Hay que montar Nextcloud u otro servicio autoalojado.
- Hay que endurecer un servidor o revisar SSH, nginx, MySQL.
- Hay que definir TLS, backups o monitorización.
- El usuario pide "monta la nube", "arregla la nube" o un plan de backup.

Ejemplo: "Endurece este servidor Ubuntu, configura TLS con certbot y un backup cifrado con restic."

## Reglas de seguridad

- Sin secretos en el repo. Usa `.env.example`, deja los valores reales fuera.
- Los backups deben ser cifrados y restaurables. Un backup que no se ha probado a restaurar no cuenta.
- Comprueba el plan de backup antes de cualquier cambio grande.

## Pasos

1. **Inventario.** Sistema operativo, servicios, puertos abiertos, discos, usuario de administración, proveedor y DNS.
2. **Hardening base.**
   - Revisa SSH: sin login de root, solo claves, puerto y `AllowUsers`.
   - Aplica `dev-sec/ansible-collection-hardening` si hay Ansible, o sigue `imthenachoman/How-To-Secure-A-Linux-Server` con justificación de cada cambio.
   - Firewall y fail2ban.
3. **TLS.** `certbot/certbot` o `acmesh-official/acme.sh`, con renovación automática y prueba de renovación seca.
4. **Servicio.**
   - Nextcloud: `nextcloud/server` con nginx o Apache, base de datos y Redis. Revisa `compose.yaml`, volúmenes y permisos.
   - Otros: `awesome-selfhosted/awesome-selfhosted` como catálogo.
5. **Almacenamiento S3.** `seaweedfs/seaweedfs` o `minio/minio` si se necesita S3 propio.
6. **Backups.** `restic/restic` con repositorio remoto y cifrado. Define qué se copia, cada cuánto y cuánto se retiene. Guarda el plan en `backup/restic-plan.md` y prueba una restauración.
7. **Monitorización.** `louislam/uptime-kuma` con checks HTTP, TLS y puertos. Define alertas.
8. **Documentación.** `DESPLIEGUE.md` con pasos, dependencias y rollback.

## Herramientas de referencia

| Repo | Para qué |
|---|---|
| nextcloud/server | Nube de archivos autoalojada |
| awesome-selfhosted/awesome-selfhosted | Catálogo de servicios self-hosted |
| dev-sec/ansible-collection-hardening | Hardening repetible de Linux/SSH/nginx/MySQL |
| imthenachoman/How-To-Secure-A-Linux-Server | Guía de endurecimiento justificada |
| certbot/certbot | Certificados Let's Encrypt con renovación |
| acmesh-official/acme.sh | Cliente ACME en shell puro |
| restic/restic | Backups cifrados y restaurables |
| louislam/uptime-kuma | Monitorización y alertas |
| seaweedfs/seaweedfs | Almacenamiento S3 propio |
| minio/minio | Almacenamiento S3 propio |

## Salida

Lista de cambios por servicio, archivos de configuración, plan de backup probado y pasos de verificación.
