# 🛡️ Red corporativa descentralizada con enfoque en la tríada CID

**Universidad del Valle · Sede Pacífico · Curso de Ciberseguridad · 2026**

![Estado](https://img.shields.io/badge/estado-en%20desarrollo-orange)
![Metodología](https://img.shields.io/badge/metodolog%C3%ADa-Scrumban-blue)
![Virtualización](https://img.shields.io/badge/virtualizaci%C3%B3n-Hyper--V-0078D4)
![Firewall](https://img.shields.io/badge/firewall-pfSense%20HA-informational)
![SO](https://img.shields.io/badge/SO-Ubuntu%20Server%2024.04-E95420)
![Marco](https://img.shields.io/badge/marco-ISO%2027001%20%C2%B7%20NIST%20CSF%202.0%20%C2%B7%20CIS%20v8-lightgrey)

> Diseño, implementación y administración de una red corporativa **descentralizada y segura**, donde cada control se demuestra con una prueba reproducible de **Confidencialidad**, **Integridad** o **Disponibilidad**.

---

## 📌 Sobre el proyecto

Red para una empresa del sector agroindustrial con **sede principal en Buenaventura** y sedes en **Cali** y **Guapi**, **120 usuarios** y tres procesos críticos: **facturación**, **correo corporativo** y **portal de clientes**.

La descentralización permite reparar, actualizar y atender fallas sin afectar todos los servicios a la vez. Pero no basta con que los servicios funcionen: cada uno debe cumplir la tríada de la seguridad de la información.

| Pilar | Qué garantiza | Cómo lo logramos |
|---|---|---|
| 🔒 **Confidencialidad** | Solo accede quien está autorizado | Segmentación por VLAN con *default-deny*, cifrado en tránsito y en reposo, VPN con doble factor, mínimo privilegio |
| ✅ **Integridad** | Nada cambia sin que se detecte | Replicación con checksums, monitoreo de integridad de archivos, logs centralizados con NTP, respaldos restaurables, configuración versionada |
| ⚡ **Disponibilidad** | El servicio responde cuando se necesita | Firewall, portal web y DNS/DHCP redundantes, réplica de base de datos con *failover*, RAIDZ, monitoreo con alertas |

---

## 🗺️ Arquitectura

<img width="1482" height="853" alt="topologia red drawio" src="https://github.com/user-attachments/assets/750ffe7b-524a-4fea-ba22-82bba56b54fd" />


El laboratorio usa **15 máquinas virtuales** repartidas en **3 PCs con Hyper-V**, conectados a un **switch administrable con VLAN 802.1Q** (un cable por PC). Las sedes de Cali y Guapi se representan como zonas de usuarios aisladas por pfSense.

### Zonas y direccionamiento

| VLAN | Zona | Red |
|---|---|---|
| 10 | Usuarios Buenaventura | `10.10.10.0/24` |
| 11 | Usuarios Cali | `10.10.11.0/24` |
| 12 | Usuarios Guapi | `10.10.12.0/24` |
| 20 | Servidores internos | `10.10.20.0/24` |
| 30 | DMZ | `10.10.30.0/24` |
| 99 | Gestión | `10.10.99.0/24` |
| 100 | WAN (laboratorio) | `192.168.100.0/24` |
| — | Sincronización de pfSense (vSwitch privado) | `10.10.98.0/24` |
| — | Clientes VPN | `10.10.60.0/24` |

La VLAN 99 no tiene estaciones: la administración se hace **solo por VPN con doble factor**. Todo lo que no esté permitido de forma explícita en la matriz de flujos está denegado.

---

## 🧰 Servicios y herramientas

| Servicio | Herramienta | Dónde | Pilar |
|---|---|---|---|
| Perímetro y alta disponibilidad | pfSense, CARP y pfsync | `fw1`, `fw2` | C · D |
| WebFilter por categorías | pfBlockerNG (DNSBL) | `fw1` | C |
| IDS y protección anti-DoS | Suricata (modo IDS), límites de estados, synproxy | `fw1` | D |
| Acceso administrativo | OpenVPN con TOTP | `fw1` | C |
| DNS con transferencias autenticadas | BIND9 (`empresa.local`, TSIG) | `dns1` `10.10.20.10` · `dns2` `10.10.20.11` | D |
| DHCP con respaldo | Kea, con relay desde pfSense | `dns1` · `dns2` | D |
| Portal web en alta disponibilidad | nginx + keepalived, IP virtual `10.10.30.10` | `web1` · `web2` | D |
| Correo | Mailcow, SPF, DKIM, DMARC y MX2 con Postfix | `mail` · `web2` | C · I · D |
| Base de datos | PostgreSQL 16, replicación *streaming* con checksums | `pg1` · `pg2` | I · D |
| Almacenamiento | TrueNAS con RAIDZ, snapshots y copias 3-2-1 (nas1, pg2 y Backblaze B2) | `nas1` `10.10.20.30` | I · D |
| Monitoreo y alertas | Zabbix | `zabbix` `10.10.20.41` | D |
| Logs centralizados y FIM | Wazuh | `wazuh` `10.10.20.40` | I |
| Certificados internos | CA propia con OpenSSL | `dns1` | C |
| Trazabilidad de cambios | Git y GitHub | este repositorio | I |

---

## ✔️ Cómo se demuestra la tríada

Cada control tiene un **caso de prueba** (`CP-xx`) y una **evidencia** (`EV-xx`). Un control sin prueba reproducible se considera no implementado.

| Pilar | Control | Qué se demuestra | Caso |
|---|---|---|---|
| C | Segmentación con *default-deny* | La conexión desde la VLAN de usuarios a la base de datos es denegada y queda en el log | `CP-01` |
| C | Cifrado en tránsito | El portal presenta un certificado válido de la CA interna | `CP-02` |
| C | Cifrado en reposo | El volumen de la base de datos aparece cifrado (`crypto_LUKS`) | `CP-03` |
| C | VPN con doble factor | El panel de administración no responde desde Internet; por VPN con TOTP sí | `CP-04` |
| I | Réplica con checksums | Escritura de prueba en `pg1` que aparece en `pg2` con el lag medido | `CP-05` |
| I | Monitoreo de integridad | Alerta con host, ruta y hora al modificar un archivo | `CP-06` |
| I | Logs y sincronización horaria | Eventos de varios nodos con marcas de tiempo que difieren menos de 1 s | `CP-07` |
| I | Respaldo restaurable | Restauración con hash idéntico y RTO y RPO medidos | `CP-08` |
| D | Portal en HA | El servicio sigue respondiendo al detener un nodo | `CP-09` |
| D | *Failover* de la base de datos | `pg2` acepta escrituras sin perder transacciones confirmadas | `CP-10` |
| D | Perímetro en HA | La IP virtual pasa de `fw1` a `fw2` con pérdida mínima de paquetes | `CP-11` |
| D | Monitoreo con umbrales | Llega una alerta al superar un umbral | `CP-12` |

---

## 📁 Estructura del repositorio

```text
.
├── pfsense/       # Reglas, interfaces, CARP, VPN, pfBlockerNG y Suricata (exportaciones sin secretos)
├── switch/        # Configuración del switch y tabla de VLAN
├── hyperv/        # Scripts de vSwitch, VLAN por VM y creación de VMs
├── dns/           # BIND: named.conf.options, named.conf.local y zonas (sin llaves)
├── kea/           # Configuración de DHCP
├── nginx/         # Portal web y keepalived
├── postgres/      # Replicación, failover y configuración
├── wazuh/         # Reglas de FIM y syslog
├── scripts/       # Automatización y pruebas
├── evidencias/    # Capturas y salidas de las pruebas (EV-xx)
└── docs/          # Actas, control de cambios y diagramas fuente
```

---

## 🔐 Seguridad del repositorio

Este repositorio **nunca** contiene contraseñas, llaves privadas, tokens, códigos TOTP ni datos reales. El `.gitignore` excluye:

```text
*.key  *.pem  *.p12  *.ovpn  .env  transfer.key
```

Las capturas de evidencia se revisan antes de subirse para que no muestren credenciales.

---

## 🔁 Metodología: Scrumban

El trabajo se organiza con **Scrumban**: iteraciones semanales de Scrum y un tablero Kanban con límites de trabajo en curso (WIP). El backlog y el tablero están en Trello.

| Sprint | Fechas | Foco |
|---|---|---|
| 1 | hasta el 28 nov | Gestión: tablero, backlog, riesgos y métricas |
| 2 | 29 nov – 5 dic | Red base, perímetro, CA interna, DNS y réplica |
| 3 | 6 – 12 dic | Servicios: web en HA, correo, DHCP, TrueNAS y logs |
| 4 | 13 – 19 dic | Validación, continuidad, hardening e informe final |

**Sustentación: 19 de diciembre de 2026.**

**Identificadores usados en todo el proyecto:** `EP-xx` épicas · `HU-xx` historias · `TK-xx` tareas · `R-xx` riesgos · `AV-xx` amenazas y vulnerabilidades · `CP-xx` casos de prueba · `EV-xx` evidencias · `CC-xx` cambios.

### Convenciones de commits

- Un commit por cambio, con el ID de la historia en el mensaje: `HU-12: configura BIND secundario con recursión restringida`.
- Todo cambio entra por *pull request* revisado por otro integrante.
- Nada de secretos en el historial.

---

## 👥 Equipo

| Integrante | Pilar | Responsabilidades |
|---|---|---|
| **Keni** | 🔒 Confidencialidad | Responsable de producto · perímetro, VLAN, VPN y CA interna |
| **Ronald** | ✅ Integridad | Repositorio y evidencias · PostgreSQL, TrueNAS y Wazuh |
| **Samuel** | ⚡ Disponibilidad | Facilitador ágil · DNS, DHCP, portal web en HA, correo y Zabbix |

---

## 🧪 Requisitos del laboratorio

- 3 equipos con **Windows Pro** y **Hyper-V** habilitado.
- 1 **switch administrable** con VLAN 802.1Q y cables Ethernet.
- ISO de **Ubuntu Server 24.04 LTS** (y las imágenes de pfSense y TrueNAS).
- Todas las pruebas se realizan en el laboratorio autorizado, **sin datos ni credenciales reales**.

---

## 📚 Referencias

- ISO/IEC 27001:2022 · Sistemas de gestión de la seguridad de la información
- NIST Cybersecurity Framework (CSF) 2.0
- CIS Critical Security Controls v8
- Documentación oficial de pfSense, PostgreSQL, BIND, Kea, Zabbix, Wazuh, TrueNAS, Mailcow y Suricata

---
