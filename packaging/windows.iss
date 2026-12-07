[Setup]
AppId=ECORESCUE.SCI.ICS.International
AppName=ECORESCUE
AppVersion=0.4.0
AppPublisher=Fundacion Ecopiensa Evolution
DefaultDirName={localappdata}\Programs\ECORESCUE
DefaultGroupName=ECORESCUE
PrivilegesRequired=lowest
OutputDir=..\dist
OutputBaseFilename=ECORESCUE-Setup-Windows-x64
SetupIconFile=stage\ECORESCUE.ico
UninstallDisplayIcon={app}\ECORESCUE.exe
Compression=lzma2
SolidCompression=yes
ArchitecturesAllowed=x64compatible
WizardStyle=modern
[Languages]
Name: "spanish"; MessagesFile: "compiler:Languages\Spanish.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"
[Files]
Source: "stage\*"; DestDir: "{app}"; Flags: recursesubdirs createallsubdirs ignoreversion
[Tasks]
Name: "desktopicon"; Description: "Crear acceso directo / Create desktop shortcut"; Flags: checkedonce
[Icons]
Name: "{group}\ECORESCUE"; Filename: "{app}\ECORESCUE.exe"
Name: "{autodesktop}\ECORESCUE"; Filename: "{app}\ECORESCUE.exe"; Tasks: desktopicon
[Run]
Filename: "{app}\ECORESCUE.exe"; Description: "Abrir ECORESCUE"; Flags: postinstall nowait skipifsilent
