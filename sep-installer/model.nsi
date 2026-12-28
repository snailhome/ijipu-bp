; 爱扒谱・iJipu BP 模型包・分离模型 安装脚本（2026-12-28 共享目录）
;
; 模型 302 MB + onnxruntime.dll 30 MB 单独打包，装到所有应用共用的
; `%LOCALAPPDATA%\iJipuData\models\bp`；卸载交给共享卸载器 ijipu-resource.exe。
;
; 打：node ../scripts/build-model-installer.mjs
; 产物：../dist-model/ijipu-bp-sep-model-setup.exe

Unicode true
!include "MUI2.nsh"

!ifndef HELPER_SRC
  !error "缺少 -DHELPER_SRC=<共享卸载器路径>"
!endif

!define APPNAME "爱扒谱・iJipu BP 模型包・分离模型"
!define APPID "ijipu-bp-sep-model"
!define UNINSTKEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\${APPID}"
!define DATA_ROOT "$LOCALAPPDATA\iJipuData"
!define MODEL_DIR "${DATA_ROOT}\models\bp"
!define HELPER "${DATA_ROOT}\bin\ijipu-resource.exe"
!define MANIFEST "${DATA_ROOT}\manifests\${APPID}.manifest.json"

Name "${APPNAME}"
OutFile "..\dist-model\ijipu-bp-sep-model-setup.exe"
InstallDir "${DATA_ROOT}"
RequestExecutionLevel user
SetCompressor /SOLID lzma

!define MUI_ABORTWARNING
!define MUI_FINISHPAGE_NOAUTOCLOSE
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_LINK "打开模型发布页（HuggingFace）"
!define MUI_FINISHPAGE_LINK_LOCATION "https://huggingface.co/StemSplitio/htdemucs-ft-vocals-onnx"
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_LANGUAGE "SimpChinese"
!insertmacro MUI_LANGUAGE "English"

Section "分离模型（htdemucs，MIT）" SecModel
  SectionIn RO
  SetOutPath "${MODEL_DIR}"
  ; payload 由 scripts/build-model-installer.mjs 从 .cache 里拷过来
  File "payload\htdemucs_ft_vocals.onnx"
  File "payload\onnxruntime.dll"
  FileOpen $0 "${MODEL_DIR}\model.version" w
  FileWrite $0 "htdemucs-ft-vocals-onnx / opset17 / MIT$\r$\n"
  FileClose $0
SectionEnd

Section "-共享卸载器" SecHelper
  SetOutPath "${DATA_ROOT}\bin"
  File "/oname=ijipu-resource.exe" "${HELPER_SRC}"
SectionEnd

Section "-共享清单与卸载信息" SecManifest
  SetOutPath "${DATA_ROOT}\manifests"
  FileOpen $0 "${MANIFEST}" w
  FileWrite $0 "{$\r$\n"
  FileWrite $0 '  "schemaVersion": 1,$\r$\n'
  FileWrite $0 '  "id": "${APPID}",$\r$\n'
  FileWrite $0 '  "displayName": "${APPNAME}",$\r$\n'
  FileWrite $0 '  "version": "1.0.0",$\r$\n'
  FileWrite $0 '  "publisher": "iJipu BP",$\r$\n'
  FileWrite $0 '  "uninstallKey": "${APPID}",$\r$\n'
  FileWrite $0 '  "files": [$\r$\n'
  FileWrite $0 '    "models/bp/htdemucs_ft_vocals.onnx",$\r$\n'
  FileWrite $0 '    "models/bp/onnxruntime.dll",$\r$\n'
  FileWrite $0 '    "models/bp/model.version"$\r$\n'
  FileWrite $0 '  ]$\r$\n'
  FileWrite $0 "}$\r$\n"
  FileClose $0

  WriteRegStr HKCU "${UNINSTKEY}" "DisplayName" "${APPNAME}"
  WriteRegStr HKCU "${UNINSTKEY}" "DisplayVersion" "1.0.0"
  WriteRegStr HKCU "${UNINSTKEY}" "Publisher" "iJipu BP"
  WriteRegStr HKCU "${UNINSTKEY}" "InstallLocation" "${DATA_ROOT}"
  WriteRegStr HKCU "${UNINSTKEY}" "DisplayIcon" "${HELPER},0"
  WriteRegStr HKCU "${UNINSTKEY}" "UninstallString" '"${HELPER}" uninstall ${APPID}'
  WriteRegStr HKCU "${UNINSTKEY}" "QuietUninstallString" '"${HELPER}" uninstall ${APPID} --quiet'
  WriteRegDWORD HKCU "${UNINSTKEY}" "NoModify" 1
  WriteRegDWORD HKCU "${UNINSTKEY}" "NoRepair" 1
SectionEnd
