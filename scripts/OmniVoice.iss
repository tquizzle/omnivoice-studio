; Inno Setup script for OmniVoice Windows installer.
; Compile with: iscc OmniVoice.iss  (requires Inno Setup on Windows CI)

#define MyAppName "OmniVoice"
#define MyAppVersion "0.2.1"
#define MyAppPublisher "k2-fsa"
#define MyAppExeName "python.exe"

[Setup]
AppId={{{K2FSA-OMNIVOICE-0000-0000-000000000001}}}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={pf}\{#MyAppName}
DefaultGroupName={#MyAppName}
AllowNoIcons=yes
OutputDir=installer
OutputBaseFilename=OmniVoice-Setup-{#MyAppVersion}
Compression=lzma
SolidCompression=yes
PrivilegesRequired=admin

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
; NOTE: The venv is produced by scripts/install-windows.ps1 at build time and
; staged into dist/ before this ISS is compiled. See release-binaries.yml.
Source: "dist\OmniVoice\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\.venv\Scripts\python.exe"; Parameters: "-m omnivoice.cli.demo"; WorkingDir: "{app}"
Name: "{commondesktop}\{#MyAppName}"; Filename: "{app}\.venv\Scripts\python.exe"; Parameters: "-m omnivoice.cli.demo"; WorkingDir: "{app}"; Tasks: desktopicon

[Run]
Filename: "{app}\.venv\Scripts\python.exe"; Parameters: "-m omnivoice.cli.demo"; WorkingDir: "{app}"; Description: "{cm:LaunchProgram,{#StringChange(MyAppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent

