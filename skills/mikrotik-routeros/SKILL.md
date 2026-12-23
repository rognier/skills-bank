---
name: mikrotik-routeros
description: Revisa o cambia configuraciones de MikroTik RouterOS v7. Analiza exports .rsc saneados, reglas de firewall de input, VPN, servicios expuestos y hardening. Úsala cuando el usuario diga "revisa mi configuración del MikroTik", "cambios de firewall" o "revisa la VPN".
---

# MikroTik / RouterOS

## Cuándo usarla

- El usuario pide revisar un `/export` de RouterOS o un script `.rsc`.
- Hay que cambiar firewall, NAT, VPN, DHCP, DNS o servicios expuestos.
- Hay que preparar una prueba antes de tocar el router en producción.

Ejemplo: "Revisa este export de RouterOS 7.15: dime qué servicios están expuestos y propón reglas de firewall."

## Reglas de seguridad

- Los exports van **saneados**: sin IPs públicas reales, usuarios ni claves. Si llegan sin sanear, avisa y no los guardes en el repo.
- Valida todo en un laboratorio CHR/GNS3 antes de aplicarlo en producción.
- No apliques cambios directos al router. Entrega el script y el plan de reversión.
- Indica diferencias de sintaxis entre v6 y v7. El objetivo es RouterOS 7.15 o superior.

## Pasos

1. **Lee el export.** Guarda el contexto en `router-lab/exports/config-AAAA-MM-DD.rsc`. Anota versión de RouterOS y si es CHR.
2. **Valida sintaxis y rutas.** Usa `tikoci/restraml` por versión y `tikoci/rosetta` para confirmar comandos. Evita mezclar sintaxis v6 y v7.
3. **Revisa la superficie de ataque.** Lista `/ip service`, `/ip firewall filter` (cadena input), `/ip firewall nat`, `/user`, `/snmp`, `/tool mac-server`, VLANs, VPN (WireGuard, OpenVPN, L2TP, SSTP) y reglas de reenvío.
4. **Compara con el hardening.** Usa las buenas prácticas de `tikoci/routeros-skills` y comprueba cada punto del checklist de superficie de ataque.
5. **Scripts auxiliares.** Revisa los `.rsc` de `eworm-de/routeros-scripts` antes de copiar. No copies scripts sin leerlos.
6. **Propuesta.** Da reglas concretas y ordenadas, con comentario en cada una, y un plan de reversión.
7. **Prueba.** Describe la prueba en CHR/GNS3 y qué mirar en `log print` y `fetch`.
8. **Producción.** Si hay Ansible, propón `ansible-collections/community.routeros` para cambios repetibles. Para métricas, `nshttpd/mikrotik-exporter`.

## Herramientas de referencia

| Repo | Para qué |
|---|---|
| tikoci/restraml | Esquema REST por versión: valida rutas y parámetros |
| tikoci/rosetta | Docs, comandos y changelogs: evita mezclar v6 y v7 |
| tikoci/lsp-routeros-ts | Autocompletado y validación de `.rsc` en VS Code |
| tikoci/routeros-skills | Buenas prácticas de RouterOS v7 |
| eworm-de/routeros-scripts | Scripts de producción: backup, update, firewall |
| ansible-collections/community.routeros | Configuración idempotente y auditable |
| nshttpd/mikrotik-exporter | Métricas Prometheus del router |
| GNS3/gns3-server | Laboratorio de red virtual antes de producción |

## Salida

Informe con: estado actual, riesgos encontrados (servicios expuestos, reglas sin comentar, usuarios sin revisar) y script propuesto con plan de reversión.
