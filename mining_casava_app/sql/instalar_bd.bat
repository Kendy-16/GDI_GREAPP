@echo off
REM ======================================================================
REM  MINING CASAVA GRE - INSTALACION AUTOMATICA DE LA BASE DE DATOS
REM  Ejecuta los scripts A01 a A06, en orden, con el cliente de MySQL.
REM  Uso: doble clic en este archivo (debe estar junto a los scripts).
REM  Opcional: instalar_bd.bat 3307   (si MySQL usa otro puerto)
REM ======================================================================
setlocal DisableDelayedExpansion
title Mining Casava GRE - Instalacion de la base de datos
cd /d "%~dp0"

set "HOST=localhost"
set "PORT=3306"
if not "%~1"=="" set "PORT=%~1"
set "LOG=%CD%\instalacion_bd.log"
set "TMP_SQL=%TEMP%\mc_instalar.sql"
set "TMP_OUT=%TEMP%\mc_instalar.out"
set "TMP_ERR=%TEMP%\mc_instalar.err"

echo.
echo ==============================================================
echo   MINING CASAVA GRE - Instalacion de la base de datos
echo ==============================================================
echo.

REM ---- 1. Verificar que esten los 6 scripts junto a este archivo
for %%F in (A01_creacion_mining_casava.sql A02_insercion_mining_casava.sql A03_procedimientos_mining_casava.sql A04_triggers_mining_casava.sql A05_reportes_mining_casava.sql A06_roles_mining_casava.sql) do if not exist "%%F" (
    echo [ERROR] No se encontro el script %%F en esta carpeta.
    echo         Este archivo debe estar en la misma carpeta que A01 a A06.
    goto :fallo
)

REM ---- 2. Buscar mysql.exe (primero MySQL Server 8.x, luego el PATH)
set "MYSQL="
for /d %%D in ("%ProgramFiles%\MySQL\MySQL Server 8.*") do if exist "%%D\bin\mysql.exe" set "MYSQL=%%D\bin\mysql.exe"
if not defined MYSQL for /f "delims=" %%M in ('where mysql 2^>nul') do if not defined MYSQL set "MYSQL=%%M"
if not defined MYSQL (
    echo No se encontro mysql.exe automaticamente.
    set /p "MYSQL=Escriba la ruta completa de mysql.exe y pulse Enter: "
)
if not exist "%MYSQL%" (
    echo [ERROR] La ruta indicada no existe. Instale MySQL Server 8.0 y vuelva a ejecutar.
    goto :fallo
)
echo MySQL encontrado: %MYSQL%

REM ---- 3. Pedir la clave de root (no se muestra al escribir)
set "MYSQL_PWD="
echo.
echo Escriba la clave del usuario root de MySQL y pulse Enter.
echo (No se vera lo que escribe. Si root no tiene clave, solo pulse Enter.)
for /f "usebackq delims=" %%P in (`powershell -NoProfile -Command "$s = Read-Host 'Clave de root' -AsSecureString; [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($s))"`) do set "MYSQL_PWD=%%P"

REM ---- 4. Probar la conexion
"%MYSQL%" --host=%HOST% --port=%PORT% --user=root --default-character-set=utf8mb4 -N -B -e "SELECT VERSION()" > "%TMP_OUT%" 2> "%TMP_ERR%"
if errorlevel 1 (
    echo.
    echo [ERROR] No se pudo conectar con MySQL en %HOST%:%PORT%.
    type "%TMP_ERR%"
    echo.
    echo Revise que el servicio MySQL80 este encendido, el puerto y la clave de root.
    goto :fallo
)
set /p VERSION=<"%TMP_OUT%"
echo Conectado a MySQL %VERSION%
echo %VERSION% | findstr /b "8\." >nul
if errorlevel 1 echo [AVISO] El aplicativo se probo con MySQL 8.0. Su version es %VERSION%.

REM ---- 5. Avisar si la base ya existe (A01 la borra y la crea de nuevo)
"%MYSQL%" --host=%HOST% --port=%PORT% --user=root --default-character-set=utf8mb4 -N -B -e "SELECT COUNT(*) FROM information_schema.SCHEMATA WHERE SCHEMA_NAME='mining_casava'" > "%TMP_OUT%" 2> "%TMP_ERR%"
set /p EXISTE=<"%TMP_OUT%"
if "%EXISTE%"=="1" (
    echo.
    echo [ADVERTENCIA] Ya existe la base mining_casava.
    echo Si continua, se BORRARA con todos sus datos y se creara de nuevo.
    choice /c SN /n /m "Desea continuar? [S/N]: "
    if errorlevel 2 goto :cancelado
)

REM ---- 6. Ejecutar A01 a A06 en orden
echo ---- Instalacion %DATE% %TIME% ---- > "%LOG%"
echo.
call :correr 1 A01_creacion_mining_casava.sql "Crear la base de datos y las 10 tablas" || goto :fallo
call :correr 2 A02_insercion_mining_casava.sql "Cargar los datos de prueba (602 guias, 7 usuarios)" || goto :fallo
call :correr 3 A03_procedimientos_mining_casava.sql "Crear los procedimientos almacenados" || goto :fallo
call :correr 4 A04_triggers_mining_casava.sql "Crear los triggers" || goto :fallo
call :correr 5 A05_reportes_mining_casava.sql "Crear los reportes" || goto :fallo
call :correr 6 A06_roles_mining_casava.sql "Crear los roles y las cuentas de MySQL" || goto :fallo

REM ---- 7. Comprobar el resultado: tablas, procedimientos, triggers, guias, cuentas
> "%TMP_SQL%" echo SELECT CONCAT_WS(',',(SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA='mining_casava'),(SELECT COUNT(*) FROM information_schema.ROUTINES WHERE ROUTINE_SCHEMA='mining_casava'),(SELECT COUNT(*) FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA='mining_casava'),(SELECT COUNT(*) FROM mining_casava.GUIA_DE_REMISION),(SELECT COUNT(*) FROM mysql.user WHERE User IN ('app_login','u_externo','u_empleado','u_gestor','u_admin')));
"%MYSQL%" --host=%HOST% --port=%PORT% --user=root --default-character-set=utf8mb4 -N -B < "%TMP_SQL%" > "%TMP_OUT%" 2> "%TMP_ERR%"
set /p RESULTADO=<"%TMP_OUT%"
echo.
echo Comprobacion (tablas, procedimientos, triggers, guias, cuentas): %RESULTADO%
if "%RESULTADO%"=="13,40,41,602,5" (
    echo.
    echo ==============================================================
    echo   LISTO: la base de datos quedo instalada correctamente.
    echo ==============================================================
    echo.
    echo Siguiente paso: abra MiningCasavaGRE.exe desde la carpeta
    echo MiningCasavaGRE_v1.0, junto a su archivo config.ini.
    echo Usuario de prueba: admin   Clave: Adm#2026
    goto :fin
)
echo.
echo [AVISO] Se esperaba 13,40,41,602,5. Revise el archivo %LOG%
echo         Si hay diferencias, vuelva a ejecutar este archivo para empezar de cero.
goto :fallo

REM ----------------------------------------------------------------------
REM  Subrutina: ejecuta un script. Parametros: numero, archivo, descripcion
REM  Se ignora lo que sigue a la linea "@@FIN_INSTALACION@@" (pruebas
REM  manuales que fallan a proposito y no forman parte de la instalacion).
REM ----------------------------------------------------------------------
:correr
echo [%~1/6] %~3 ...
powershell -NoProfile -Command "$t = [IO.File]::ReadAllText('%CD%\%~2', [Text.Encoding]::UTF8); $m = [regex]::Match($t, '(?m)^.*@@FIN_INSTALACION@@.*$'); if ($m.Success) { $t = $t.Substring(0, $m.Index) }; [IO.File]::WriteAllText('%TMP_SQL%', $t, (New-Object Text.UTF8Encoding $false))"
if errorlevel 1 (
    echo [ERROR] No se pudo leer el script %~2.
    exit /b 1
)
echo ---- %~2 ---- >> "%LOG%"
"%MYSQL%" --host=%HOST% --port=%PORT% --user=root --default-character-set=utf8mb4 < "%TMP_SQL%" >> "%LOG%" 2> "%TMP_ERR%"
if errorlevel 1 (
    echo.
    echo [ERROR] Fallo el script %~2:
    type "%TMP_ERR%"
    exit /b 1
)
echo        listo.
exit /b 0

:cancelado
echo.
echo Instalacion cancelada. No se hizo ningun cambio.
goto :fin

:fallo
echo.
echo LA INSTALACION NO SE COMPLETO. Corrija el problema indicado arriba y
echo vuelva a ejecutar este archivo (A01 borra y crea la base de nuevo,
echo por lo que se puede repetir sin problema).

:fin
set "MYSQL_PWD="
echo.
pause
endlocal
