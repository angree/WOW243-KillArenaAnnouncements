@echo off
REM Mirror KillArenaAnnouncements/ into the WoW 2.4.3 AddOns folder.

set SRC=%~dp0KillArenaAnnouncements
set DEST=C:\Gry\World of WarcraftOLD\Interface\AddOns\KillArenaAnnouncements

robocopy "%SRC%" "%DEST%" /MIR /NFL /NDL /NJH /NJS /NP /XF *.bak

echo.
echo Synced %SRC% -^> %DEST%
echo Type /reload in-game to pick up changes.
