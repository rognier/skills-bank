---
name: correo-linux
description: Monta o arregla un servidor de correo en Linux. Elige entre mailcow, docker-mailserver, Mailu, mail-in-a-box o Stalwart. Configura compose, DNS (A, MX, SPF, DKIM, DMARC), PTR y TLS, y diagnostica la entregabilidad. Úsala cuando diga "monta el correo", "arregla el correo", "TLS o entregabilidad".
---

# Correo en Linux

## Cuándo usarla

- Hay que montar un servidor de correo o migrar uno existente.
- Piezas rotas: SPF, DKIM, DMARC, PTR, TLS o correo que cae en spam.
- Hay que escribir o revisar el `compose.yaml` de correo.

Ejemplo: "Tengo un VPS con Ubuntu 24.04 y el dominio example.com. Monta docker-mailserver con SPF, DKIM, DMARC y PTR."

## Reglas de seguridad

- Sin contraseñas, tokens ni claves en el repo. Usa `.env.example` y deja los valores reales en `.env` local.
- Antes de commit, `gitleaks detect --source . -v`.
- No abras puertos sin justificar el riesgo. Documenta qué expone el servidor.

## Pasos

1. **Datos básicos.** Dominio y registrador (p. ej. Namecheap), proveedor del VPS (¿tiene PTR?), número de cuentas, si ya existen A, MX y SPF, y qué hay que añadir (DKIM, DMARC).
2. **Elige servidor.** Pregunta o recomienda según el caso:
   - `docker-mailserver/docker-mailserver`: didáctico, un contenedor.
   - `mailcow/mailcow-dockerized`: panel web y varios dominios.
   - `Mailu/Mailu`: despliegue declarativo en Docker.
   - `mail-in-a-box/mailinabox`: puesta en marcha en un comando.
   - `stalwartlabs/stalwart`: un binario en Rust, JMAP.
3. **Compose y variables.** Escribe `mail/compose.yaml` y `mail/.env.example`. Fija versiones de imagen. Explica cada variable no obvia.
4. **DNS.** A, MX, SPF, DKIM (clave pública), DMARC inicial `p=none` y luego sube a `quarantine` o `reject`. Pide el PTR al VPS y comprueba que coincide con el HELO.
5. **TLS.** Certificados con `certbot` o `acme.sh` (recomendados en la skill `nube-servidor-linux`). Comprueba la renovación automática.
6. **Diagnóstico.** Revisa logs de postfix/dovecot, colas (`postqueue -p`), pruebas con `swaks` y herramientas de entregabilidad. Revisa alineación SPF/DKIM, rDNS y listas negras.
7. **Notas.** Guarda `DESPLIEGUE.md` con pasos y rollback. Nada de secretos.

## Herramientas de referencia

| Repo | Para qué |
|---|---|
| docker-mailserver/docker-mailserver | Correo completo en contenedor, didáctico |
| mailcow/mailcow-dockerized | Correo con panel web, varios dominios |
| Mailu/Mailu | Despliegue declarativo en Docker |
| mail-in-a-box/mailinabox | Puesta en marcha en un comando |
| stalwartlabs/stalwart | Un binario en Rust, JMAP |

## Salida

Plan de DNS con registros exactos, `compose.yaml` + `.env.example`, pasos de arranque y lista de comprobación de entregabilidad.
