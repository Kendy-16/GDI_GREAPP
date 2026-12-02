# Mining Casava GRE · Guías de Remisión Electrónica

Aplicativo de escritorio para gestionar las Guías de Remisión Electrónica de **Inversiones Mining Casava E.I.R.L.**

## IMPORTANTE: cómo abrir el ejecutable descargado

Si descargaste el repositorio como ZIP desde GitHub, **no ejecutes el archivo `MiningCasavaGRE.exe` que aparece directamente dentro de `mining_casava_app/dist/`**. Ese es un ejecutable suelto y no tiene al lado su archivo de configuración.

Para abrir la versión empaquetada correctamente:

1. Descomprime el ZIP del repositorio.
2. Abre `GDI_GREAPP-main/mining_casava_app/dist/`.
3. Entra en la carpeta `MiningCasavaGRE_v1.0/`.
4. Comprueba que dentro estén `MiningCasavaGRE.exe` y `config.ini`.
5. Ejecuta **ese** `MiningCasavaGRE.exe`.

La ruta completa será:

```text
GDI_GREAPP-main
└── mining_casava_app
    └── dist
        └── MiningCasavaGRE_v1.0
            ├── MiningCasavaGRE.exe   <-- EJECUTAR ESTE
            ├── config.ini            <-- debe estar junto al .exe
            ├── config.ini.example
            └── LEEME.txt
```

También puedes descargar `MiningCasavaGRE_v1.0.zip` desde la sección **Releases** de GitHub. En ese caso, descomprime ese ZIP y ejecuta el `.exe` que queda junto a `config.ini`.

> Regla importante: el archivo `config.ini` debe permanecer en la misma carpeta que `MiningCasavaGRE.exe`. No muevas el `.exe` por separado.

## Requisitos previos

- Windows 10 u 11 de 64 bits.
- MySQL Server 8.0 instalado y en ejecución.
- Base de datos `mining_casava` instalada con `instalar_bd.bat`, que ejecuta los scripts SQL A01–A06 en orden.

## Preparar la base de datos (automático)

Este paso se hace **una sola vez por equipo y antes de abrir el aplicativo**. Se ejecuta con un solo archivo:

1. Asegúrate de que el servicio **MySQL80** esté encendido.
2. Abre la carpeta `mining_casava_app/sql/` (o extrae `SCRIPTS_MEJORADOS_GREAPP.zip` del Release). El archivo `instalar_bd.bat` debe quedar **junto a los scripts A01–A06**.
3. Haz doble clic en `instalar_bd.bat` y escribe la clave del usuario **root** de MySQL cuando la pida (no se ve al escribir).
4. Si la base `mining_casava` ya existe, el programa avisa que se borrará con todos sus datos y pide confirmación.
5. Espera el mensaje **LISTO**. La comprobación final debe mostrar `13,40,41,602,5` (tablas, procedimientos, triggers, guías y cuentas de MySQL).

El detalle queda en `instalacion_bd.log`. Si MySQL usa otro puerto, ejecuta `instalar_bd.bat 3307` desde una terminal.

**Alternativa manual:** en MySQL Workbench, con el usuario root, ejecuta completos `A01` → `A02` → `A03` → `A04` → `A05` → `A06`. Las secciones de pruebas al final de A02 y A04 fallan a propósito y no hacen falta para instalar.

### Usuarios de prueba (creados por A02)

| Usuario | Clave | Rol |
|---|---|---|
| externo1 | Ext#2026 | Externo: reportes 01 y 07 |
| empleado1 | Emp#2026 | Empleado: consulta de todo |
| gestor1 | Ges#2026 | Gestor: alta, cambio y baja de registros |
| admin | Adm#2026 | Administrador: todos los permisos, usuarios y auditoría |

## Configuración

El paquete del ejecutable incluye `config.ini` y `config.ini.example`. Antes de iniciar, abre `config.ini` y verifica el host, puerto, nombre de base de datos y las credenciales de las cuentas MySQL. Los valores deben corresponder con la instalación local y con los usuarios creados por los scripts SQL.

Si por alguna razón falta `config.ini`, haz una copia de `config.ini.example`, renómbrala exactamente como `config.ini` y completa los datos de conexión. Asegúrate de que Windows no haya agregado la extensión `.txt`.

## Ejecutar desde el código fuente

Consulta [`mining_casava_app/README.md`](mining_casava_app/README.md) para instalar dependencias, configurar Python, probar la conexión y ejecutar `main.py`.

## Contenido del repositorio

- `mining_casava_app/`: código fuente, configuración de ejemplo, scripts SQL, pruebas y documentación.
- `backups/`: respaldos de la base de datos.
- `mining_casava_app/sql/`: scripts SQL `A01`–`A06` e instalador automático `instalar_bd.bat`.

## Funcionalidades principales

- Gestión de guías, ítems, traslados y documentos relacionados.
- Gestión de empresa, transportista, vehículo, conductor, producto y usuarios.
- Reportes con filtros y exportación a CSV.
- Acceso diferenciado según el rol de usuario.
- Auditoría de accesos y cambios.
