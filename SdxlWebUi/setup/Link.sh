@echo off
chcp 65001 > NUL
setlocal
export LINK_DST=%~1
export LINK_DST_DIR=%~dp1
export LINK_DST_NAME=%~nx1
export LINK_SRC=%~2

@# DST がリンク済みなら何もしない
for /f "delims=" %%A in ('dir /aL /b "%LINK_DST_DIR%" 2^>NUL') do (
	if /i "%%~A"=="%LINK_DST_NAME%" ( exit /b 0 )
)

@# リンク済みでない DST があればリネームで保護
export NEW_NAME=%LINK_DST_NAME%
:FIND_NAME
if exist "%LINK_DST_DIR%\%NEW_NAME%" (
	export NEW_NAME=%NEW_NAME%_
	goto :FIND_NAME
)

if exist "%LINK_DST%" ( ren "%LINK_DST%" "%NEW_NAME%" )
if %errorlevel% neq 0 ( pause & exit /b %errorlevel% )

mklink /j "%LINK_DST%" "%LINK_SRC%" >NUL
if %errorlevel% neq 0 ( pause & exit /b %errorlevel% )

endlocal
