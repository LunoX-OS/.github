; Ein Setup fuer alle Lunox-Programme: fragt, was man haben will, und fuehrt dann die Setups dieser Programme still aus.
; Es bringt selbst kein Programm mit und steht nicht in der Liste der installierten Apps. Jedes Programm behaelt sein eigenes „Entfernen“,
; und wer schon eins hat, bekommt es hier einfach erneuert.
; Uebersetzt mit Inno Setup 7: ISCC /DOrdner=<Ordner mit Lunox-Deck-Setup.exe, Lunox-Files-Setup.exe, Lunox-Capture-Setup.exe> /DFassung=<Zahl.Zahl.Zahl.Zahl> lunox-alle.iss
;
; Ohne Fenster: /VERYSILENT /SUPPRESSMSGBOXES /PROGRAMME=deck,files,capture

#if Ver < EncodeVer(7, 0, 0)
  #error Diese Vorlage braucht Inno Setup 7
#endif

[Setup]
AppId=Lunox-Setup
AppName=Lunox
AppVersion={#Fassung}
AppVerName=Lunox
AppPublisher=LunoX OS
DefaultDirName={autopf}\Lunox OS
DirExistsWarning=no
UsePreviousAppDir=no
DisableProgramGroupPage=yes
DisableReadyPage=yes
; Alle drei zusammen, samt ihren Setups im Temp-Ordner
ExtraDiskSpaceRequired=170000000
; Nur die Programme selbst sind installiert, nicht dieses Setup
Uninstallable=no
CreateUninstallRegKey=no
PrivilegesRequired=lowest
MinVersion=10.0
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
SetupArchitecture=x86
CloseApplications=no
RestartApplications=no
SetupIconFile=symbol.ico
OutputBaseFilename=Lunox-Setup
WizardStyle=modern dynamic
WizardImageFile=seite.png
WizardSmallImageFile=klein.png
WizardSmallImageBackColor=none
; Ohne diese Zeilen kaeme im dunklen Windows das Standardbild von Inno Setup
WizardImageFileDynamicDark=seite.png
WizardSmallImageFileDynamicDark=klein.png
WizardSmallImageBackColorDynamicDark=none
VersionInfoVersion={#Fassung}
VersionInfoOriginalFileName=Lunox-Setup.exe

[Languages]
Name: "en"; MessagesFile: "compiler:Default.isl"
Name: "de"; MessagesFile: "compiler:Languages\German.isl"

[CustomMessages]
de.Wahl=Was möchtest du haben?
en.Wahl=What would you like?
de.WahlText=Jedes läuft für sich allein. Mehr holst du später mit diesem Setup nach.
en.WahlText=Every app works on its own. You can add the others later with this setup.
de.deck=Die Kommandozentrale: dein Tag, deine Projekte, deine Musik und dein PC auf einer Seite.
en.deck=The command center: your day, your projects, your music and your PC on one page.
de.files=Der Dateimanager: findet Dateien, während du tippst, und zeigt, was deinen Speicher frisst.
en.files=The file manager: finds things while you type and shows what eats your disk.
de.capture=Die Aufnahme: speichert die letzten 30 Sekunden deines Spiels, nimmt auf und macht Bildschirmfotos.
en.capture=The recorder: saves the last 30 seconds of your game, records and takes screenshots.
de.Da=ist schon da
en.Da=already installed
de.Aelter=wird erneuert
en.Aelter=will be updated
de.Nichts=Wähle mindestens ein Programm aus.
en.Nichts=Choose at least one app.
de.Laeuft=%1 läuft noch. Beende es ganz, auch neben der Uhr, falls dort ein Symbol ist. Geh dann zurück und versuch es noch einmal. Es wurde nichts geändert.
en.Laeuft=%1 is still running. Quit it, including the icon next to the clock if there is one, then go back and try again. Nothing has been changed.
de.Schliessen=%1 läuft noch. Soll das Setup es jetzt schließen? Danach geht es gleich weiter, deine Einstellungen bleiben.
en.Schliessen=%1 is still running. Should the setup close it now? Then it goes right on, your settings stay.
de.Richtet=%1 wird installiert und startet dann. Auf langsamen PCs dauert das bis zu 3 Minuten.
en.Richtet=Installing and starting %1. On slow PCs this can take up to 3 minutes.
de.Fertig=Installiert: %1.
en.Fertig=Installed: %1.
de.FertigText=Alles läuft schon. Später startest du es über das Startmenü, und entfernen kannst du jedes Programm einzeln unter „Installierte Apps“.
en.FertigText=Everything is already running. Later you can open it from the Start menu, and you can remove each app on its own under “Installed apps”.
de.OhneFenster=%1 ist installiert, zeigt aber kein Fenster.
en.OhneFenster=%1 is installed but did not show a window.
de.GingNicht=%1 wurde nicht installiert (Fehler %2). Läuft es vielleicht noch?
en.GingNicht=%1 was not installed (error %2). Is it perhaps still running?

[Files]
Source: "symbol-deck.png"; Flags: dontcopy
Source: "symbol-files.png"; Flags: dontcopy
Source: "symbol-capture.png"; Flags: dontcopy
; Deck zuletzt, dann liegt sein Fenster oben
Source: "{#Ordner}\Lunox-Files-Setup.exe"; DestDir: "{tmp}"; Flags: nocompression; Check: Gewaehlt(1)
Source: "{#Ordner}\Lunox-Capture-Setup.exe"; DestDir: "{tmp}"; Flags: nocompression; Check: Gewaehlt(2)
Source: "{#Ordner}\Lunox-Deck-Setup.exe"; DestDir: "{tmp}"; Flags: nocompression; Check: Gewaehlt(0)

[Code]
const
  ZAHL = 3;
  SCHLIESSEN = 16;     // WM_CLOSE
  KEIN_FENSTER = 20;   // Endwert der einzelnen Setups, siehe lunox.iss

var
  Seite: TWizardPage;
  Haken: array[0..2] of TNewCheckBox;
  // Ordner und Fassung, falls das Programm schon da ist
  Wo, Alt: array[0..2] of String;
  Schluss: String;
  Endwert: Integer;

function IsWindowVisible(H: HWND): BOOL; external 'IsWindowVisible@user32.dll stdcall';

function Kurz(N: Integer): String;
begin
  case N of 0: Result := 'deck'; 1: Result := 'files'; else Result := 'capture'; end;
end;
function Name(N: Integer): String;
begin
  case N of 0: Result := 'Lunox Deck'; 1: Result := 'Lunox Files'; else Result := 'Lunox Capture'; end;
end;
function Kennung(N: Integer): String;
begin
  case N of 0: Result := 'Lunox-PC'; 1: Result := 'Lunox-Files'; else Result := 'Lunox-Capture'; end;
end;
function Sperre(N: Integer): String;
begin
  Result := 'Local\' + Kennung(N);
  if N = 2 then Result := Result + ',Local\Lunox-Capture-Fenster';
end;
function Neue(N: Integer): String;
begin
  case N of
    0: Result := '{#GetVersionNumbersString(Ordner + "\Lunox-Deck-Setup.exe")}';
    1: Result := '{#GetVersionNumbersString(Ordner + "\Lunox-Files-Setup.exe")}';
  else Result := '{#GetVersionNumbersString(Ordner + "\Lunox-Capture-Setup.exe")}';
  end;
end;
// Fensterklassen, die ein gewoehnliches Schliessen bekommen. Files hat keinen Weg, sich so zu beenden.
function Fenster(N: Integer): String;
begin
  case N of 0: Result := 'Lunox-PC'; 2: Result := 'Lunox-Capture-Fenster|LunoxCaptureDienst'; else Result := ''; end;
end;
// Kleiner 0: die vorhandene ist aelter als die hier mitgebrachte
function Vergleich(N: Integer): Integer;
var
  A, B: Int64;
  Stufe: Cardinal;
begin
  Result := -1;
  if StrToVersion(Alt[N], A) and StrToVersion(Neue(N), B) then Result := ComparePackedVersion(A, B);
  // Gleiche Fassung, aber noch das alte Entfernen: Das scheiterte bei Capture, solange es lief (bis 1.1.2027)
  if (N = 2) and (Result = 0) and not RegQueryDWordValue(HKCU64, 'Software\Microsoft\Windows\CurrentVersion\Uninstall\' + Kennung(N) + '_is1', 'Lunox Setup', Stufe) then Result := -1;
end;
function Gewaehlt(N: Integer): Boolean;
begin
  Result := Haken[N].Checked;
end;
function Anzahl: Integer;
var
  N: Integer;
begin
  Result := 0;
  for N := 0 to ZAHL - 1 do if Gewaehlt(N) then Result := Result + 1;
end;

procedure Umschalten(Sender: TObject);
var
  N: Integer;
begin
  N := TComponent(Sender).Tag;
  if Haken[N].Enabled then Haken[N].Checked := not Haken[N].Checked;
end;
procedure InitializeWizard;
var
  N, Y, X, H: Integer;
  Bild: TBitmapImage;
  T: TNewStaticText;
  S, Liste: String;
begin
  Seite := CreateCustomPage(wpWelcome, CustomMessage('Wahl'), CustomMessage('WahlText'));
  H := ScaleY(68);
  X := ScaleX(26);
  Liste := ',' + Lowercase(ExpandConstant('{param:PROGRAMME|}')) + ',';
  for N := 0 to ZAHL - 1 do begin
    S := 'Software\Microsoft\Windows\CurrentVersion\Uninstall\' + Kennung(N) + '_is1';
    if not RegQueryStringValue(HKCU64, S, 'Inno Setup: App Path', Wo[N]) or not FileExists(AddBackslash(Wo[N]) + Name(N) + '.exe') then Wo[N] := ''
    else RegQueryStringValue(HKCU64, S, 'DisplayVersion', Alt[N]);
    if (Wo[N] <> '') and ((N = 0) or (Wo[0] = '')) then WizardForm.DirEdit.Text := Wo[N];

    Y := N * H;
    Haken[N] := TNewCheckBox.Create(Seite);
    Haken[N].Parent := Seite.Surface;
    Haken[N].SetBounds(0, Y + ScaleY(14), ScaleX(20), ScaleY(20));
    Haken[N].Caption := '';

    ExtractTemporaryFile('symbol-' + Kurz(N) + '.png');
    Bild := TBitmapImage.Create(Seite);
    Bild.Parent := Seite.Surface;
    Bild.SetBounds(X, Y, ScaleX(48), ScaleY(48));
    Bild.Stretch := True;
    Bild.PngImage.LoadFromFile(ExpandConstant('{tmp}\symbol-' + Kurz(N) + '.png'));
    Bild.Tag := N;
    Bild.OnClick := @Umschalten;

    T := TNewStaticText.Create(Seite);
    T.Parent := Seite.Surface;
    T.Font.Style := [fsBold];
    T.Font.Size := T.Font.Size + 1;
    T.SetBounds(X + ScaleX(60), Y, Seite.SurfaceWidth - X - ScaleX(60), ScaleY(18));
    S := Name(N);
    if Wo[N] <> '' then begin
      if Vergleich(N) < 0 then S := S + ' (' + CustomMessage('Aelter') + ')' else S := S + ' (' + CustomMessage('Da') + ')';
    end;
    T.Caption := S;
    T.Tag := N;
    T.OnClick := @Umschalten;

    T := TNewStaticText.Create(Seite);
    T.Parent := Seite.Surface;
    T.AutoSize := False;
    T.WordWrap := True;
    T.SetBounds(X + ScaleX(60), Y + ScaleY(19), Seite.SurfaceWidth - X - ScaleX(60), ScaleY(34));
    T.Caption := CustomMessage(Kurz(N));
    T.Tag := N;
    T.OnClick := @Umschalten;

    // Nie eine neuere Version durch eine aeltere ersetzen
    Haken[N].Enabled := (Wo[N] = '') or (Vergleich(N) <= 0);
    if Liste <> ',,' then Haken[N].Checked := Haken[N].Enabled and (Pos(',' + Kurz(N) + ',', Liste) > 0)
    else if Wo[N] <> '' then Haken[N].Checked := Vergleich(N) < 0
    else Haken[N].Checked := N = 0;
  end;
end;

function ShouldSkipPage(PageID: Integer): Boolean;
begin
  // Ist schon eins da, kommen die anderen daneben: So finden sie sich gegenseitig
  Result := (PageID = wpSelectDir) and (Wo[0] + Wo[1] + Wo[2] <> '');
end;
function NextButtonClick(CurPageID: Integer): Boolean;
begin
  Result := (CurPageID <> Seite.ID) or (Anzahl > 0);
  if not Result then SuppressibleMsgBox(CustomMessage('Nichts'), mbInformation, MB_OK, IDOK);
end;
// BOOL ist in Inno kein Boolean
function Zusehen(H: HWND): Boolean;
begin
  if IsWindowVisible(H) then Result := True else Result := False;
end;
// Wie ein Klick auf das X, jedes Fenster nur einmal: Das Programm speichert selbst und darf auch Nein sagen
procedure Zumachen(N: Integer);
var
  Teile: TArrayOfString;
  H: HWND;
  I, K: Integer;
  Sichtbar: Boolean;
begin
  Teile := StringSplit(Fenster(N), ['|'], stExcludeEmpty);
  for I := 0 to GetArrayLength(Teile) - 1 do begin
    H := FindWindowByClassName(Teile[I]);
    if H = 0 then Continue;
    Sichtbar := Zusehen(H);
    PostMessage(H, SCHLIESSEN, 0, 0);
    for K := 1 to 75 do begin
      if FindWindowByClassName(Teile[I]) = 0 then Break;
      if Sichtbar and (K > 25) and not Zusehen(H) then Exit;
      Sleep(200);
    end;
    if FindWindowByClassName(Teile[I]) <> 0 then Exit;
  end;
  // Das Fenster ist weg, das Programm vielleicht noch nicht ganz
  for K := 1 to 25 do if CheckForMutexes(Sperre(N)) then Sleep(200);
end;
function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  N: Integer;
begin
  Result := '';
  if Anzahl = 0 then Result := CustomMessage('Nichts');
  for N := 0 to ZAHL - 1 do
    if (Result = '') and Gewaehlt(N) and CheckForMutexes(Sperre(N)) then begin
      if (Fenster(N) <> '') and (SuppressibleMsgBox(FmtMessage(CustomMessage('Schliessen'), [Name(N)]), mbConfirmation, MB_YESNO, IDNO) = IDYES) then Zumachen(N);
      if CheckForMutexes(Sperre(N)) then Result := FmtMessage(CustomMessage('Laeuft'), [Name(N)]);
    end;
end;

procedure Einrichten(N: Integer; var Gut, Schlecht: String);
var
  Wert: Integer;
  S: String;
begin
  WizardForm.StatusLabel.Caption := FmtMessage(CustomMessage('Richtet'), [Name(N)]);
  WizardForm.FilenameLabel.Caption := '';
  S := '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /LANG=' + ActiveLanguage;
  // Wer es schon hat, behaelt seinen Ordner
  if Wo[N] = '' then S := S + ' /DIR="' + RemoveBackslashUnlessRoot(ExpandConstant('{app}')) + '"';
  if not Exec(ExpandConstant('{tmp}\Lunox-') + Copy(Name(N), 7, 9) + '-Setup.exe', S, '', SW_SHOWNORMAL, ewWaitUntilTerminated, Wert) then Wert := -1;
  Log(Name(N) + ': Endwert ' + IntToStr(Wert));
  if Wert = 0 then begin
    if Gut <> '' then Gut := Gut + ', ';
    Gut := Gut + Name(N);
    Exit;
  end;
  Endwert := Wert;
  if Schlecht <> '' then Schlecht := Schlecht + #13#10;
  if Wert = KEIN_FENSTER then Schlecht := Schlecht + FmtMessage(CustomMessage('OhneFenster'), [Name(N)])
  else Schlecht := Schlecht + FmtMessage(CustomMessage('GingNicht'), [Name(N), IntToStr(Wert)]);
end;
procedure CurStepChanged(CurStep: TSetupStep);
var
  Gut, Schlecht: String;
  N: Integer;
begin
  if CurStep <> ssPostInstall then Exit;
  WizardForm.ProgressGauge.Style := npbstMarquee;
  // Leer angelegt von diesem Setup. Legen ihn die Programme selbst an, nehmen sie ihn beim Entfernen auch wieder mit
  RemoveDir(ExpandConstant('{app}'));
  // Deck zuletzt, dann liegt sein Fenster oben
  for N := ZAHL - 1 downto 0 do if Gewaehlt(N) then Einrichten(N, Gut, Schlecht);
  WizardForm.ProgressGauge.Style := npbstNormal;
  if Gut <> '' then Schluss := FmtMessage(CustomMessage('Fertig'), [Gut]);
  if Schlecht <> '' then begin
    if Schluss <> '' then Schluss := Schluss + #13#10#13#10;
    Schluss := Schluss + Schlecht;
  end else Schluss := Schluss + #13#10#13#10 + CustomMessage('FertigText');
end;
procedure CurPageChanged(CurPageID: Integer);
begin
  // Ohne Seite „Bereit“: Auf der letzten Frage geht es schon los
  if (CurPageID = wpSelectDir) or (CurPageID = Seite.ID) and ShouldSkipPage(wpSelectDir) then WizardForm.NextButton.Caption := SetupMessage(msgButtonInstall);
  if CurPageID <> wpFinished then Exit;
  WizardForm.FinishedLabel.Caption := Schluss;
  // Alles gut: Die Programme sind offen und begruessen selbst, die Schlussseite laege nur dahinter. Ging etwas schief, muss man es sehen.
  if Endwert = 0 then WizardForm.NextButton.OnClick(WizardForm.NextButton)
  else begin
    WizardForm.FormStyle := fsStayOnTop;
    BringToFrontAndRestore;
  end;
end;
function GetCustomSetupExitCode: Integer;
begin
  Result := Endwert;
end;
