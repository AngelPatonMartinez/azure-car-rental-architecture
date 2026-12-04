# Arquitectura Cloud en Azure: Plataforma Web de Alquiler de Coches

Diseño de arquitectura de referencia para la migración y modernización de una aplicación web monolítica (**PHP + MySQL**) hacia un entorno **PaaS gestionado, seguro y altamente disponible** en Microsoft Azure.

![Diagrama de Arquitectura](./arquitectura-azure.png)

---

## 🎯 Contexto y Objetivos

El sistema original operaba bajo un esquema tradicional (servidor único alojando tanto el servidor web PHP como la base de datos MySQL), presentando puntos únicos de fallo, exposición directa a internet y mantenimiento manual del sistema operativo.

La arquitectura propuesta resuelve estas limitaciones bajo los pilares del **Azure Well-Architected Framework**:
* **Seguridad perimetral y aislamiento:** Protección frente a ataques OWASP Top 10 y eliminación total de exposición pública en la capa de datos.
* **Alta disponibilidad y elasticidad:** Capacidad para absorber picos estacionales de reservas mediante autoescalado horizontal.
* **Operación simplificada (PaaS):** Reducción de carga operativa delegando el parcheo de SO y copias de seguridad a servicios gestionados.

---

## 🏗️ Decisiones de Arquitectura (ADR)

| Componente | Servicio Elegido | Justificación Técnica |
| :--- | :--- | :--- |
| **Entrada y Seguridad** | Azure Application Gateway (WAF v2) | Filtra ataques web (SQL Injection, XSS) en capa 7 antes de alcanzar el código PHP y gestiona la terminación SSL/TLS. |
| **Capa de Aplicación** | Azure App Service (Plan Linux - PHP) | Permite ejecutar el código PHP existente sin administrar servidores virtuales, ofreciendo autoescalado basado en CPU/HTTP y *deployment slots* para despliegues sin caída. |
| **Base de Datos** | Azure Database for MySQL (Flexible Server) | Mantiene compatibilidad nativa con el esquema relacional existente añadiendo backups automáticos (*Point-in-Time Restore*) y redundancia zonal. |
| **Aislamiento de Red** | Private Endpoints + Private DNS Zones | El tráfico entre la web y MySQL viaja exclusivamente por la red troncal privada de Microsoft; la base de datos carece de IP pública. |
| **Gestión de Secretos** | Azure Key Vault | Desacopla las credenciales de conexión del código fuente mediante *Managed Identities*. |
| **Observabilidad** | Azure Monitor & Log Analytics | Centraliza logs del WAF, métricas de rendimiento de PHP y consultas lentas de MySQL con alertas proactivas. |

---

## 💰 Estimación de Costes (FinOps)

Cálculo realizado mediante la **Calculadora de Precios de Azure** (Región: *West Europe*, pago por uso en entorno de producción moderado):

| Servicio | Configuración Estimada | Coste Mensual Aprox. |
| :--- | :--- | :---: |
| **Application Gateway (WAF v2)** | 1 instancia fija + unidades de capacidad medias | ~165,00 € |
| **App Service Plan (Linux)** | Nivel Standard S1 / Premium v3 (1-2 instancias) | ~65,00 € |
| **Azure Database for MySQL** | Flexible Server (Burstable B2s, 32 GB almacenamiento) | ~38,00 € |
| **Private Endpoints + DNS** | 2 Private Endpoints (MySQL + Key Vault) + 1 zona DNS | ~15,50 € |
| **Key Vault y Log Analytics** | Operaciones estándar + 5 GB ingesta mensual | ~5,00 € |
| **Total Estimado** | | **~288,50 € / mes** |

> **Nota de optimización:** Para entornos de desarrollo/pruebas se sustituye el *Application Gateway WAF* por reglas NSG básicas y se aplica apagado programado, reduciendo el coste a **~35 €/mes**.
