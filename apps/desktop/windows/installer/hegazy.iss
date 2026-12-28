; The Windows installer, built by .github/workflows/windows.yml:
;   iscc /DVersion=0.1.0 /DSource=<release folder> /DOutput=<folder> hegazy.iss
; Uninstalling keeps the shop's data, which is in %APPDATA%\com.hegazy\Hegazy.

[Setup]
AppId={{B7C1E2A4-58D3-4F0E-9A6B-1D47C93E60F2}
AppName=Hegazy
AppVersion={#Version}
AppPublisher=Hegazy
DefaultDirName={autopf}\Hegazy
DefaultGroupName=Hegazy
DisableProgramGroupPage=yes
PrivilegesRequired=admin
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
AppMutex=HegazyDesktop
SetupIconFile=..\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\Hegazy.exe
VersionInfoVersion={#Version}
OutputDir={#Output}
OutputBaseFilename=hegazy-desktop-{#Version}-windows-setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern

[Languages]
#if FileExists(AddBackslash(CompilerPath) + "Languages\Arabic.isl")
Name: "ar"; MessagesFile: "compiler:Languages\Arabic.isl"
#endif
Name: "en"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"

[InstallDelete]
Type: filesandordirs; Name: "{app}\data"
Type: files; Name: "{app}\*.dll"

[Files]
Source: "{#Source}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs

[Icons]
Name: "{group}\Hegazy"; Filename: "{app}\Hegazy.exe"
Name: "{autodesktop}\Hegazy"; Filename: "{app}\Hegazy.exe"; Tasks: desktopicon

; Phones reach the program over the shop's own network only.
[Run]
Filename: "{sys}\netsh.exe"; Parameters: "advfirewall firewall delete rule name=""Hegazy"""; Flags: runhidden
Filename: "{sys}\netsh.exe"; Parameters: "advfirewall firewall add rule name=""Hegazy"" dir=in action=allow program=""{app}\Hegazy.exe"" enable=yes profile=any protocol=TCP remoteip=localsubnet"; Flags: runhidden
Filename: "{app}\Hegazy.exe"; Description: "{cm:LaunchProgram,Hegazy}"; Flags: nowait postinstall skipifsilent

[UninstallRun]
Filename: "{sys}\netsh.exe"; Parameters: "advfirewall firewall delete rule name=""Hegazy"""; Flags: runhidden; RunOnceId: "Firewall"
