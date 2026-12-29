# SideStore con Salud

Compilación **no oficial** de [SideStore](https://github.com/SideStore/SideStore) (AGPL-3.0) con unos pocos parches encima. No está hecha ni respaldada por el equipo de SideStore: no les pidas ayuda por fallos de esta versión.

Cada día se comprueba si SideStore ha cambiado. Si los parches encajan, se compila, se publica en *Releases* y `source.json` se actualiza; la propia app usa esa fuente, así que las novedades llegan con el botón **Update** sin perder los parches.

| Parche | Qué hace |
|---|---|
| `healthkit` | Pide la capacidad HealthKit al preparar el App ID (el cambio de SideStore/SideSign#3). |
| `app` | Botón «Activar Salud» en la ficha del App ID, no revoca certificados ajenos en cuentas gratuitas, y sigue funcionando si otro firmador quita el App Group. |
| `login` | [SideStore/SideStore#1809](https://github.com/SideStore/SideStore/pull/1809), de Johnzx07, sin cambios. |
| `signin` | Se identifica ante Apple igual que iloader. Desde el 25-12-2026, sin eso el inicio de sesión falla con -20970, -29004 o 503. Basado en [SideSign#13](https://github.com/SideStore/SideSign/pull/13). |
| `anisette` | Crea la identidad del dispositivo con los mismos datos que luego usa al iniciar sesión (si no, -29004) y usa de serie el servidor de iloader, porque otros dan -20970. |
| `minimuxer`, `remote` | Modo «Remote Endpoint» sin exigir Wi-Fi y con tiempos de espera más largos. Si la dirección es de Tailscale (100.x) se usa mientras Tailscale está encendido, y LocalDevVPN cuando no. |
| `source` | La app se actualiza desde este repositorio. Las apps instaladas desde un archivo reciben actualizaciones al añadir una fuente que las tenga. |

El modo remoto necesita un equipo de la red de Tailscale que devuelva al iPhone sus propias conexiones, como [tailrpproxy](https://github.com/eseiker/tailrpproxy).

Código: el de SideStore en el commit indicado en cada versión, más `patches/`. Licencia AGPL-3.0.
