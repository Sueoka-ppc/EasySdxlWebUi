@echo off
chcp 65001 > NUL

if not exist %~dp0SdxlWebUi\stable-diffusion-webui\ (
	call %~dp0SdxlWebUi\setup\Setup-SdxlWebUi-a1111.bat
)
if not exist %~dp0SdxlWebUi\venv-a1111\ (
	call %~dp0SdxlWebUi\setup\Setup-SdxlWebUi-a1111.bat
)
if %errorlevel% neq 0 ( exit /b %errorlevel% )

pushd %~dp0SdxlWebUi\stable-diffusion-webui\

export PYTHON=%~dp0SdxlWebUi\venv-a1111\Scripts\python.exe
export VENV_DIR=%~dp0SdxlWebUi\venv-a1111
export GIT=
where /Q git
if %ERRORLEVEL% neq 0 (
	export GIT=%~dp0SdxlWebUi\setup\lib\PortableGit\bin\git.exe
)

export PYTORCH_CUDA_ALLOC_CONF=garbage_collection_threshold:0.75,max_split_size_mb:128

@# VRAM が足りない場合に以下を COMMANDLINE_ARGS 追加。生成が数割遅くなり、メインメモリの消費量も数GB増える。
@# --medvram-sdxl

export COMMANDLINE_ARGS=^
--styles-file ../styles.csv ^
--gradio-allowed-path .. ^
--xformers

@# 起動時に操作不能になる件への対策
if "%DISABLE_LISTEN_AUTOLAUNCH%" == "" (
	echo http://localhost:7860/
	export COMMANDLINE_ARGS=%COMMANDLINE_ARGS% --listen --autolaunch --enable-insecure-extension-access
)

export COMMANDLINE_ARGS=%COMMANDLINE_ARGS% %*

@# 手元で優位性を確認できず。
@# --opt-sdp-no-mem-attention --opt-sdp-attention --opt-channelslast

if not exist config.json ( copy /Y %~dp0SdxlWebUi\setup\res\config-a1111.json config.json )
%PYTHON% %~dp0SdxlWebUi\setup\update_json.py %~dp0SdxlWebUi\config.json config.json
if %errorlevel% neq 0 ( pause & popd & exit /b %errorlevel% )

if not exist ui-config.json ( copy /Y %~dp0SdxlWebUi\setup\res\ui-config-a1111.json ui-config.json )
%PYTHON% %~dp0SdxlWebUi\setup\update_json.py %~dp0SdxlWebUi\ui-config.json ui-config.json
if %errorlevel% neq 0 ( pause & popd & exit /b %errorlevel% )

echo webui.bat %COMMANDLINE_ARGS%
call webui.bat

popd rem %~dp0SdxlWebUi\stable-diffusion-webui\
