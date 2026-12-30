; Pokreće ga izrada.sh: SRC je mapa s programom, a VERSION broj verzije.
Unicode true
!include MUI2.nsh
!include LogicLib.nsh
!include FileFunc.nsh
!ifndef VERSION
  !error "makensis -DVERSION=... -DSRC=..."
!endif
!define UNKEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\Titlomat"
Var WantIcon      ; 1 when the icon on the desktop is wanted
Var IconBox
Name "Titlomat"
OutFile "Titlomat-Setup.exe"
RequestExecutionLevel user
InstallDir "$LOCALAPPDATA\Programs\Titlomat"
SetCompressor /SOLID lzma
BrandingText "Shoxi Labs"
ManifestDPIAware true
VIProductVersion ${VERSION}.0.0
VIAddVersionKey ProductName "Titlomat"
VIAddVersionKey CompanyName "Shoxi Labs"
VIAddVersionKey LegalCopyright "© 2026 Shoxi Labs"
VIAddVersionKey FileDescription "Titlomat Setup"
VIAddVersionKey FileVersion "${VERSION}"
VIAddVersionKey ProductVersion "${VERSION}"

!define MUI_ICON "titlomat.ico"
!define MUI_UNICON "titlomat.ico"
!define MUI_ABORTWARNING
!define MUI_WELCOMEFINISHPAGE_BITMAP "side.bmp"
!define MUI_WELCOMEFINISHPAGE_BITMAP_STRETCH FitControl
!define MUI_UNWELCOMEFINISHPAGE_BITMAP "side.bmp"
!define MUI_WELCOMEPAGE_TITLE "Titlomat ${VERSION}"
!define MUI_WELCOMEPAGE_TEXT "$(Welcome)"
!define MUI_PAGE_CUSTOMFUNCTION_SHOW ShowWelcome
!define MUI_PAGE_CUSTOMFUNCTION_LEAVE LeaveWelcome
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_RUN "$INSTDIR\Titlomat.exe"
!define MUI_FINISHPAGE_TEXT "$(Finish)"
!define MUI_FINISHPAGE_TEXT_LARGE
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"
!insertmacro MUI_LANGUAGE "Croatian"

LangString Welcome ${LANG_CROATIAN} "Titlomat pretvara .txt iz Sonioxa u titlove .srt za video.$\r$\n$\r$\nInstalira se samo za tebe i ne treba administratorsku lozinku. Naći ćeš ga i u izborniku Start.$\r$\n$\r$\nTitlomat je besplatan. Koristiš ga na vlastitu odgovornost. Nije službeni proizvod tvrtke Soniox."
LangString Welcome ${LANG_ENGLISH} "Titlomat turns a .txt from Soniox into .srt subtitles for your video.$\r$\n$\r$\nIt is installed only for you and needs no administrator password. You will also find it in the Start menu.$\r$\n$\r$\nTitlomat is free. You use it at your own risk. It is not an official Soniox product."
LangString DesktopIcon ${LANG_CROATIAN} "Ikona na radnoj površini"
LangString DesktopIcon ${LANG_ENGLISH} "Icon on the desktop"
LangString Finish ${LANG_CROATIAN} "Titlomat je instaliran.$\r$\n$\r$\nŽeliš ga i na programskoj traci? Otvori Titlomat, desnom tipkom klikni njegovu ikonu na traci pri dnu zaslona i odaberi „Pin to taskbar” (na hrvatskom „Prikvači na programsku traku” ili slično)."
LangString Finish ${LANG_ENGLISH} "Titlomat is installed.$\r$\n$\r$\nWant it on the taskbar too? Open Titlomat, right-click its icon on the bar at the bottom of the screen and choose “Pin to taskbar”."
LangString Running ${LANG_CROATIAN} "Titlomat je otvoren. Zatvori ga, pa klikni Retry."
LangString Running ${LANG_ENGLISH} "Titlomat is open. Close it, then click Retry."

!macro WaitClosed
  ${If} ${FileExists} "$INSTDIR\Titlomat.exe"
    again:
    ClearErrors
    FileOpen $0 "$INSTDIR\Titlomat.exe" a ; fails while the program runs
    ${If} ${Errors}
      MessageBox MB_RETRYCANCEL|MB_ICONEXCLAMATION "$(Running)" /SD IDCANCEL IDRETRY again
      Abort
    ${EndIf}
    FileClose $0
  ${EndIf}
!macroend

; Croatian also when only the region of Windows is Croatian, Bosnian or Serbian, as in the program itself.
!macro PickLanguage
  StrCpy $LANGUAGE ${LANG_ENGLISH}
  ReadRegStr $0 HKCU "Control Panel\International" "LocaleName"
  StrCpy $0 $0 2
  System::Call 'kernel32::GetUserDefaultUILanguage() i.r1'
  IntOp $1 $1 & 0x3FF
  ${If} $0 == "hr"
  ${OrIf} $0 == "bs"
  ${OrIf} $0 == "sr"
  ${OrIf} $1 = 26
    StrCpy $LANGUAGE ${LANG_CROATIAN}
  ${EndIf}
!macroend

Function .onInit
  !insertmacro PickLanguage
  ; The link on the first page starts the installer again with /LANG.
  ${GetParameters} $0
  ClearErrors
  ${GetOptions} $0 "/LANG=" $1
  ${IfNot} ${Errors}
    ${If} $1 == "hr"
      StrCpy $LANGUAGE ${LANG_CROATIAN}
    ${ElseIf} $1 == "en"
      StrCpy $LANGUAGE ${LANG_ENGLISH}
    ${EndIf}
  ${EndIf}
  ; The icon is on by default. An update keeps the choice: no icon now means it was not wanted.
  StrCpy $WantIcon 1
  ${If} ${FileExists} "$INSTDIR\Titlomat.exe"
  ${AndIfNot} ${FileExists} "$DESKTOP\Titlomat.lnk"
    StrCpy $WantIcon 0
  ${EndIf}
FunctionEnd
Function un.onInit
  !insertmacro PickLanguage
  ReadRegStr $0 HKCU "${UNKEY}" "SetupLanguage"
  ${If} $0 == "hr"
    StrCpy $LANGUAGE ${LANG_CROATIAN}
  ${ElseIf} $0 == "en"
    StrCpy $LANGUAGE ${LANG_ENGLISH}
  ${EndIf}
FunctionEnd

; The first page also has the box for the desktop icon and, at the bottom, HR / EN: the current one is plain text and the other one is a link.
Function ShowWelcome
  ; Shorten the text so that it does not lie under the box.
  System::Call '*(i,i,i,i)p.r2'
  System::Call 'user32::GetClientRect(p $mui.WelcomePage.Text, p r2)'
  System::Call '*$2(i,i,i.r3,i.r4)'
  System::Free $2
  IntOp $4 $4 * 105
  IntOp $4 $4 / 130
  System::Call 'user32::SetWindowPos(p $mui.WelcomePage.Text, p 0, i 0, i 0, i r3, i r4, i 0x16)'
  ${NSD_CreateCheckbox} 120u 155u 195u 12u "$(DesktopIcon)"
  Pop $IconBox
  SetCtlColors $IconBox "" "${MUI_BGCOLOR}"
  ${NSD_SetState} $IconBox $WantIcon
  ${If} $LANGUAGE == ${LANG_CROATIAN}
    ${NSD_CreateLabel} 120u 177u 22u 12u "HR  /"
    Pop $0
    ${NSD_CreateLink} 143u 177u 60u 12u "English"
  ${Else}
    ${NSD_CreateLabel} 120u 177u 22u 12u "EN  /"
    Pop $0
    ${NSD_CreateLink} 143u 177u 60u 12u "Hrvatski"
  ${EndIf}
  Pop $1
  SetCtlColors $0 "" "${MUI_BGCOLOR}"
  SetCtlColors $1 "0000EE" "${MUI_BGCOLOR}"
  ${NSD_OnClick} $1 OtherLanguage
FunctionEnd

Function LeaveWelcome
  ${NSD_GetState} $IconBox $WantIcon
FunctionEnd

Function OtherLanguage
  Pop $0
  ${If} $LANGUAGE == ${LANG_CROATIAN}
    Exec '"$EXEPATH" /LANG=en'
  ${Else}
    Exec '"$EXEPATH" /LANG=hr'
  ${EndIf}
  Quit
FunctionEnd

Section
  !insertmacro WaitClosed
  SetOutPath "$INSTDIR"
  File "${SRC}/Titlomat.exe"
  File "${SRC}/Titlomat.exe.config"
  File "${SRC}/README.txt"
  ${If} $WantIcon == 1
    CreateShortcut "$DESKTOP\Titlomat.lnk" "$INSTDIR\Titlomat.exe"
  ${Else}
    Delete "$DESKTOP\Titlomat.lnk"
  ${EndIf}
  CreateShortcut "$SMPROGRAMS\Titlomat.lnk" "$INSTDIR\Titlomat.exe"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  WriteRegStr HKCU "${UNKEY}" "DisplayName" "Titlomat"
  WriteRegStr HKCU "${UNKEY}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${UNKEY}" "Publisher" "Shoxi Labs"
  WriteRegStr HKCU "${UNKEY}" "URLInfoAbout" "https://shoxi-labs.github.io/titlomat/"
  WriteRegStr HKCU "${UNKEY}" "DisplayIcon" "$INSTDIR\Titlomat.exe"
  WriteRegStr HKCU "${UNKEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNKEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegStr HKCU "${UNKEY}" "QuietUninstallString" '"$INSTDIR\Uninstall.exe" /S'
  WriteRegDWORD HKCU "${UNKEY}" "NoModify" 1
  WriteRegDWORD HKCU "${UNKEY}" "NoRepair" 1
  StrCpy $1 "en"
  ${If} $LANGUAGE == ${LANG_CROATIAN}
    StrCpy $1 "hr"
  ${EndIf}
  WriteRegStr HKCU "${UNKEY}" "SetupLanguage" $1
  ; A first installation starts the program in the same language. The file is read by MainWindow.LoadSettings.
  ${IfNot} ${FileExists} "$APPDATA\Shoxi Labs\Titlomat\jezik.txt"
    CreateDirectory "$APPDATA\Shoxi Labs\Titlomat"
    FileOpen $0 "$APPDATA\Shoxi Labs\Titlomat\jezik.txt" w
    FileWrite $0 "$1"
    FileClose $0
  ${EndIf}
  SectionGetSize 0 $0
  WriteRegDWORD HKCU "${UNKEY}" "EstimatedSize" $0
SectionEnd

; Removes only what was installed; the subtitles stay.
Section Uninstall
  !insertmacro WaitClosed
  Delete "$INSTDIR\Titlomat.exe"
  Delete "$INSTDIR\Titlomat.exe.config"
  Delete "$INSTDIR\README.txt"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
  Delete "$DESKTOP\Titlomat.lnk"
  Delete "$SMPROGRAMS\Titlomat.lnk"
  Delete "$APPDATA\Shoxi Labs\Titlomat\jezik.txt"
  RMDir "$APPDATA\Shoxi Labs\Titlomat"
  RMDir "$APPDATA\Shoxi Labs"
  DeleteRegKey HKCU "${UNKEY}"
SectionEnd
