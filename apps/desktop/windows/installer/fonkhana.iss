; The Windows installer, built by .github/workflows/windows.yml:
;   iscc /DVersion=0.1.0 /DSource=<release folder> /DOutput=<folder> fonkhana.iss
; Uninstalling keeps the shop's data, which is in %APPDATA%\com.fonkhana\Fonkhana.

[Setup]
AppId={{B6CEA5E5-6FBB-442D-A375-9346D246C246}
AppName=Fonkhana
AppVersion={#Version}
AppPublisher=Fonkhana
DefaultDirName={autopf}\Fonkhana
DefaultGroupName=Fonkhana
DisableProgramGroupPage=yes
PrivilegesRequired=admin
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
AppMutex=FonkhanaDesktop
SetupIconFile=..\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\Fonkhana.exe
VersionInfoVersion={#Version}
OutputDir={#Output}
OutputBaseFilename=fonkhana-desktop-{#Version}-windows-setup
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
Name: "{group}\Fonkhana"; Filename: "{app}\Fonkhana.exe"
Name: "{autodesktop}\Fonkhana"; Filename: "{app}\Fonkhana.exe"; Tasks: desktopicon

; Phones reach the program over the shop's own network only.
[Run]
Filename: "{sys}\netsh.exe"; Parameters: "advfirewall firewall delete rule name=""Fonkhana"""; Flags: runhidden
Filename: "{sys}\netsh.exe"; Parameters: "advfirewall firewall add rule name=""Fonkhana"" dir=in action=allow program=""{app}\Fonkhana.exe"" enable=yes profile=any protocol=TCP remoteip=localsubnet"; Flags: runhidden
Filename: "{app}\Fonkhana.exe"; Description: "{cm:LaunchProgram,Fonkhana}"; Flags: nowait postinstall skipifsilent

[UninstallRun]
Filename: "{sys}\netsh.exe"; Parameters: "advfirewall firewall delete rule name=""Fonkhana"""; Flags: runhidden; RunOnceId: "Firewall"
