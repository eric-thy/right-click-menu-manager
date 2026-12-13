#define Product "RightClickMenuManager"
#define Exe "right_click_menu_manager.exe"
#define Repo "https://github.com/eric-thy/right-click-menu-manager"

[Setup]
AppId={{D3942779-9953-42FB-94AD-8CC2E09B3969}
AppName={cm:ProductName}
AppVersion={#Version}
AppPublisher=eric-thy
AppPublisherURL={#Repo}
AppSupportURL={#Repo}/issues
AppUpdatesURL={#Repo}/releases
VersionInfoVersion={#Version}.0
VersionInfoCompany=eric-thy
VersionInfoDescription={#Product} Setup ({#Arch})
VersionInfoProductName={#Product}
DefaultDirName={autopf}\{#Product}
DisableDirPage=no
DisableWelcomePage=no
DisableProgramGroupPage=yes
PrivilegesRequired=admin
ArchitecturesAllowed={#Architecture}
ArchitecturesInstallIn64BitMode={#Architecture}
MinVersion=10.0.22000
WizardStyle=modern
SetupIconFile=..\flutter_app\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#Exe}
UninstallDisplayName={cm:ProductName} {#Version}
OutputBaseFilename={#Product}-{#Version}-{#Arch}-Setup
Compression=lzma2/max
SolidCompression=yes
CloseApplications=yes
RestartApplications=no
AllowUNCPath=no
AllowRootDirectory=no
UsePreviousTasks=yes
ShowLanguageDialog=yes

[Languages]
Name: "zh"; MessagesFile: "{#ChineseMessages}"
Name: "en"; MessagesFile: "compiler:Default.isl"

[CustomMessages]
zh.ProductName=右键菜单管理器
en.ProductName=RightClickMenuManager
zh.LaunchApp=启动右键菜单管理器（需要管理员权限）
en.LaunchApp=Launch RightClickMenuManager as administrator
zh.UseOwnFolder=请选择一个空文件夹或已有的右键菜单管理器安装目录。
en.UseOwnFolder=Choose an empty folder or an existing RightClickMenuManager installation.

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "{#Bundle}\{#Exe}"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Bundle}\cmm_helper.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Bundle}\*.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Bundle}\data\*"; DestDir: "{app}\data"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "..\LICENSE"; DestDir: "{app}"; DestName: "LICENSE.txt"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\{cm:ProductName}"; Filename: "{app}\{#Exe}"; WorkingDir: "{app}"
Name: "{autodesktop}\{cm:ProductName}"; Filename: "{app}\{#Exe}"; WorkingDir: "{app}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#Exe}"; WorkingDir: "{app}"; Description: "{cm:LaunchApp}"; Flags: postinstall nowait skipifsilent runascurrentuser

[Code]
function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  Folder: String;
  Entry: TFindRec;
begin
  Result := '';
  Folder := AddBackslash(ExpandConstant('{app}'));
  if FileExists(Folder + '{#Exe}') and FileExists(Folder + 'unins000.dat') then Exit;
  if FindFirst(Folder + '*', Entry) then
  try
    repeat
      if (Entry.Name <> '.') and (Entry.Name <> '..') then begin
        Result := CustomMessage('UseOwnFolder');
        Exit;
      end;
    until not FindNext(Entry);
  finally
    FindClose(Entry);
  end;
end;
