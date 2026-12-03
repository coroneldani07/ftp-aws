# Servidor FTP en AWS

## Descripción

Instalación y configuración de un servidor ProFTPD
en AWS con autenticación mediante una base de datos
MariaDB alojada en una segunda instancia.

## Escenario

| Servidor | Dirección IP |
|---|---|
| FTP privada | 172.31.33.155 |
| FTP pública | 100.55.160.62 |
| MariaDB privada | 172.31.44.98 |

## Características configuradas

- Virtualización mediante AWS EC2.
- Acceso anónimo de solo lectura.
- Modo pasivo.
- Puerto de control TCP 21.
- Puertos pasivos TCP 49152-65534.
- Cortafuegos UFW y grupos de seguridad AWS.
- Mensaje de bienvenida personalizado.
- Autenticación mediante MariaDB.
- Usuarios virtuales enjaulados.
- Cifrado obligatorio mediante FTPS.

## Instalación

Consultar el archivo [MANUAL.md](MANUAL.md).

Los archivos necesarios se encuentran en la carpeta config.

Las contraseñas y claves privadas no se incluyen
por motivos de seguridad.

## Estado

Servidor instalado y activo. Conectividad comprobada.
Pendiente de completar las pruebas de autenticación
y transferencia mediante FTPS.
