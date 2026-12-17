@echo off
rem Start the MCP launcher the Mixar desktop app installs for the current user,
rem with Mixar's per-operation tool catalog (--generation-operations).
rem Windows counterpart of bin/mixar-mcp: Hermes runs ./bin/mixar-mcp, which
rem the MCP SDK resolves to this file through PATHEXT. stdout carries MCP
rem messages only; every message here goes to stderr. MIXAR_MCP_LAUNCHER
rem overrides the path (a development or QA build) and skips the installation
rem record check, whose file a development build may keep elsewhere.
rem No parenthesised blocks: a path such as "Program Files (x86)" would end
rem one early.
setlocal
set "LAUNCHER=%MIXAR_MCP_LAUNCHER%"
if not "%LAUNCHER%"=="" goto start
if "%USERPROFILE%"=="" goto nohome
set "LAUNCHER=%USERPROFILE%\.mixar\connector\mixar-mcp.cmd"
if not exist "%LAUNCHER%" goto missing
rem Mixar 4.5.10 and later list the per-operation catalog in this record.
"%SystemRoot%\System32\findstr.exe" /l /c:"\"generation_operations_v1\"" "%USERPROFILE%\.mixar\connector\installation.json" >nul 2>&1 || goto old

:start
if not exist "%LAUNCHER%" goto missing
call "%LAUNCHER%" --generation-operations %*
exit /b %ERRORLEVEL%

:nohome
>&2 echo mixar-mcp: USERPROFILE is not set, so Mixar's launcher cannot be found.
exit /b 1

:missing
>&2 echo mixar-mcp: Mixar's MCP launcher was not found at %LAUNCHER%.
>&2 echo Install Mixar from https://www.mixar.app, open it, sign in, and turn on
>&2 echo profile menu ^> Connect MCP. Then reload MCP in Hermes (/reload mcp).
exit /b 1

:old
>&2 echo mixar-mcp: the installed Mixar lacks the per-operation tool catalog (generation_operations_v1).
>&2 echo Update Mixar to 4.5.10 or newer, open it once, then reload MCP in Hermes (/reload mcp).
exit /b 1
