@echo off
:: ============================================================
:: Make-BaseList.bat - writes Z_Replace_Base.txt: the list of files
:: setup.bat downloads from the Z_Replace_Base folder on the
:: download server (the server cannot be listed, so setup reads it).
::
:: Put it next to your local copy of the folder (named Z_Replace_Base
:: or (Z_Replace_Base)) and double-click, or give the folder:
::     Make-BaseList.bat "D:\Setup\Z_Replace_Base"
:: Z_Replace_Base.txt is written next to the folder. Upload the
:: folder's contents to Z_Replace_Base/ on the server and the list
:: next to it (zml-installer/Z_Replace_Base.txt).
::
:: Run it again only when a file is added, removed or renamed.
:: Replacing a file (a new Zeymal.jar, say) needs no new list: just
:: upload the file over the old one.
:: ============================================================
setlocal enabledelayedexpansion
set "BL_DIR=%~1"
if not defined BL_DIR if exist "%~dp0Z_Replace_Base\" set "BL_DIR=%~dp0Z_Replace_Base"
if not defined BL_DIR if exist "%~dp0(Z_Replace_Base)\" set "BL_DIR=%~dp0(Z_Replace_Base)"
if not defined BL_DIR (
    echo   [ERROR] No Z_Replace_Base folder next to this file. Give the folder as an argument.
    pause
    exit /b 1
)
if not exist "!BL_DIR!\" (
    echo   [ERROR] Folder not found: !BL_DIR!
    pause
    exit /b 1
)
powershell -NoProfile -ExecutionPolicy Bypass -Command "$d = [IO.Path]::GetFullPath($env:BL_DIR).TrimEnd('\'); $out = Join-Path (Split-Path -Parent $d) 'Z_Replace_Base.txt'; $lines = New-Object System.Collections.Generic.List[string]; $lines.Add('# Files in the Z_Replace_Base folder on the download server, one per line; a line ending in / is an empty folder.'); $lines.Add('# Made by Make-BaseList.bat on ' + (Get-Date -Format 'yyyy-MM-dd') + '. setup.bat downloads exactly these.'); [IO.Directory]::EnumerateFileSystemEntries($d, '*', [IO.SearchOption]::AllDirectories) | Sort-Object | ForEach-Object { $name = [IO.Path]::GetFileName($_); if ($name -in @('Thumbs.db', 'desktop.ini') -or $name -like '*.part') { return }; $rel = $_.Substring($d.Length + 1) -replace '\\', '/'; if ([IO.Directory]::Exists($_)) { if (-not ([IO.Directory]::EnumerateFileSystemEntries($_) | Select-Object -First 1)) { $lines.Add($rel + '/') } } else { $lines.Add($rel) } }; [IO.File]::WriteAllLines($out, $lines); Write-Host ('  Wrote ' + $out + ': ' + ($lines.Count - 2) + ' entries.')"
if errorlevel 1 (
    echo   [ERROR] The list was not written.
) else (
    echo   Upload the folder's contents to Z_Replace_Base/ and this list next to it.
)
pause
