; Installer Windows JConnect Demo (Inno Setup 6).
; Dibangun otomatis oleh .github/workflows/windows.yml:
;   iscc /DAppVersion=1.3.0 windows\installer\jconnect_demo.iss
; Instal per pengguna (tanpa hak admin), offline, runtime VC++ sudah ikut di folder aplikasi.

#ifndef AppVersion
  #define AppVersion "1.3.0"
#endif
#define AppName "JConnect Demo"
#define AppExe "JConnectDemo.exe"
#define BuildDir "..\..\build\windows\x64\runner\Release"

[Setup]
AppId={{EC704EA4-118D-418E-BF0F-C8606E9C0DFA}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName={#AppName} {#AppVersion}
AppPublisher=Bank Jatim - Divisi Dana Jasa (Demo Edukasi)
AppComments=Aplikasi demo edukasi offline. Semua data fiktif.
DefaultDirName={autopf}\{#AppName}
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
DisableDirPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\..\build\installer
OutputBaseFilename=JConnect-Demo-Setup-v{#AppVersion}
SetupIconFile=..\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#AppExe}
UninstallDisplayName={#AppName}
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
CloseApplications=force

[Tasks]
Name: "desktopicon"; Description: "Buat ikon di Desktop"; GroupDescription: "Ikon tambahan:"

[Files]
Source: "{#BuildDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#AppName}"; Filename: "{app}\{#AppExe}"
Name: "{group}\{#AppName} (jendela biasa)"; Filename: "{app}\{#AppExe}"; Parameters: "--windowed"
Name: "{group}\Hapus {#AppName}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExe}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#AppExe}"; Description: "Jalankan {#AppName} sekarang"; Flags: nowait postinstall skipifsilent
