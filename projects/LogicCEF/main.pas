unit main;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Buttons, Graphics, Dialogs, ComCtrls,
  Menus,StrHolder, ScreenCapture, chatgridpcodeSmall,
  janSimLogic,AdvancedPropertyGridComponent, IniFiles,LCLIntf,LCLType,
  TypInfo, LCLProc, ExtCtrls, StdCtrls, UTF8Process,  uHelpManager, uAbout, Clipbrd, uloep,
  // De help opent in een ingebouwde CEF-browser (MiniBrowser): onder Windows
  // uMiniBrowser, onder Linux (GTK2) uMiniBrowserLinux als de map ceflib er
  // is; anders in de standaardbrowser van het systeem.
  {$IFDEF WINDOWS}uMiniBrowser,{$ENDIF}
  {$IF DEFINED(LINUX) AND DEFINED(LCLGTK2)}uMiniBrowserLinux,{$ENDIF}
  // Frames om in te laden
  FSettings, uLogicRun, uUpdate, uLangPo, uWaarheid, uTijddiagram, uOefening, uWelkom, uBoard, uNiveau, uK8055;
const
  IniFileName = 'taal.ini';

type

  { TmainForm }

  TmainForm = class(TForm)
    BCapture2: TSpeedButton;
    Box: TjanSimLogicBox;
    BSettings2: TSpeedButton;
    btClearConnectors: TSpeedButton;
    btClose1: TSpeedButton;
    btDelCurObject: TSpeedButton;
    btGrid: TSpeedButton;
    btGridguidelines: TSpeedButton;
    btGridkaders: TSpeedButton;
    btGridPanelTitel: TSpeedButton;
    btStatusBalk: TSpeedButton;
    btSimulate: TSpeedButton;
    btInfo2: TSpeedButton;
    btnSavePanel1: TSpeedButton;
    Grid: TjanGridS;
    ImageList2: TImageList;
    LGPanels1: TSpeedButton;
    btOpenPaneel1: TSpeedButton;
    beslissen1: TStrHolder;
    DataGeheugenN: TStrHolder;
    DataTellerN: TStrHolder;
    Data_beslissen_en_tellerN: TStrHolder;
    beslissenN: TStrHolder;
    Panel1: TPanel;
    Panel2: TPanel;
    brInfo1: TSpeedButton;
    StatusBar1: TStatusBar;
    Taal: TComboBox;
    test: TStrHolder;
    StringHolderTranslations: TStrHolder;
    Flags: TImageList;
    ImageList1: TImageList;
    janScreenCapture1: TjanScreenCapture;
    PPanels: TPopupMenu;
    MBeslissen: TMenuItem;
    MGeheugenpaneel: TMenuItem;
    MNieuwStandaardpaneel: TMenuItem;
    MTeller: TMenuItem;
    TitelBar2: TPanel;
    FObject: TComponent;



    procedure BCapture2MouseEnter(Sender: TObject);
    procedure BCaptureClick(Sender: TObject);
    procedure brInfo1Click(Sender: TObject);
    procedure brInfo1MouseEnter(Sender: TObject);
    procedure BSettings2MouseEnter(Sender: TObject);

    procedure BSettingsClick(Sender: TObject);
    procedure btClearConnectorsClick(Sender: TObject);
    procedure btClearConnectorsMouseEnter(Sender: TObject);

    procedure btCloseClick(Sender: TObject);
    procedure btDelCurObjectClick(Sender: TObject);
    procedure btDelCurObjectMouseEnter(Sender: TObject);


    procedure btGridClick(Sender: TObject);
    procedure btGridguidelinesClick(Sender: TObject);
    procedure btGridguidelinesMouseEnter(Sender: TObject);
    procedure btGridkadersClick(Sender: TObject);
    procedure btGridkadersMouseEnter(Sender: TObject);
    procedure btGridMouseEnter(Sender: TObject);
    procedure btGridPanelTitelMouseEnter(Sender: TObject);
    procedure btInfo2ChangeBounds(Sender: TObject);
    procedure btInfo2Click(Sender: TObject);
    procedure btInfo2MouseEnter(Sender: TObject);
    procedure btnSimulateClick(Sender: TObject);
    procedure btnSavePanelClick(Sender: TObject);
    procedure btOpenPaneelClick(Sender: TObject);
    procedure btGridPanelTitelClick(Sender: TObject);
    procedure btStatusBalkClick(Sender: TObject);
    procedure btSimulateMouseEnter(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormShow(Sender: TObject);

    procedure GridMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure GridMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure GridMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure GridTitleClick(Sender: TObject);

    procedure LGPanelsClick(Sender: TObject);//openen van PPanels: TPopupMenu;
     //akties van PPanels popup items
    procedure MBeslissenClick(Sender: TObject);
    procedure MGeheugenpaneelClick(Sender: TObject);
    procedure MNieuwStandaardpaneelClick(Sender: TObject);
    procedure MTellerClick(Sender: TObject);

    procedure RemoveSettingsFrame(Sender: TObject);
    procedure maaksettingsframe;

    procedure killframes;
    procedure SpeedButton1MouseEnter(Sender: TObject);
    procedure StatusBar1DrawPanel(StatusBar: TStatusBar; Panel: TStatusPanel;
      const Rect: TRect);
    procedure DrawPanelIconAndShift(var AR: TRect; AImageIndex: Integer);
    procedure StatusBar1MouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer);
    procedure TaalChange(Sender: TObject);
    procedure TaalDrawItem(Control: TWinControl; Index: Integer; ARect: TRect;
      State: TOwnerDrawState);
    procedure SaveLanguageSetting;
    procedure LoadLanguageSetting;
    function StrHolderToStream(StrHolder: TStrHolder): TMemoryStream;
    function GetStatusBarPanelHint(APanelIndex: Integer): string;


    function TranslateTab(const TabName: string; Lang: chatgridpcodeSmall.TLanguage): string;
  private
    FBrowserProc: TProcessUTF8;
    FSBIcon: array[0..3] of Integer;  // -1 = geen icoon
     FRunMode: Boolean;
     FPanel0KindColor: TColor;   // kleur-indicator voor panel 0  afhankelijk van object-soort
     FPanel0HasKind  : Boolean;  // of we hem moeten tekenen
     FLastHelpObject: TObject;
     FGroup: TjanGroupSelect;    // meerdere objecten selecteren/verplaatsen
     FKlembord: TStringList;     // gekopieerde objecten (paneelregels)
     FPlakKeer: Integer;         // hoe vaak al geplakt: telkens verder opschuiven
     // Welk ingebouwd paneel is open (0 = geen / extern bestand), zodat de
     // titel bij een taalwissel mee vertaald wordt.
     FBuiltinPanel: Integer;
     // Niet-bewaarde wijzigingen: vingerafdruk van het paneel bij het laatste
     // laden/bewaren, de titel zonder sterretje, en het bijbehorende bestand.
     FCleanSignature: string;
     FPanelTitleBase: string;
     FCurrentFile: string;      // '' = ingebouwd of nog niet bewaard paneel
     FDirtyTimer: TTimer;
     FcbSymbolen: TComboBox;      // keuze IEC / ANSI in TitelBar2
     // Ongedaan maken / opnieuw: momentopnamen van het paneel (tekst zoals
     // in een .lpl-bestand). FUndoCur is de huidige toestand; FUndoKill
     // onthoudt Box.KillCount, zodat laden of een nieuw paneel de lijsten leegt.
     FUndoList, FRedoList: TStringList;
     FUndoCur, FUndoCurSorted: string;
     FWelkom: TWelkomForm;
     FRond: TRondleiding;
     FMWelkom: TMenuItem;
     // niveau van de onderdelenbalk (uNiveau)
     FNiveau: TNiveau;
     FNiveauBekend: Boolean;        // de sleutel Niveau staat in taal.ini
     FNiveauGelezen: Boolean;
     FTaalGelezen: Boolean;         // de taal uit taal.ini is gelezen
     FNietVragenTot: TNiveau;       // niveauvraag bij een paneel al met Nee beantwoord
     FCaptionBasis: string;         // venstertitel zonder het niveau
     FMNiveau: TMenuItem;
     FMNiveauItem: array[TNiveau] of TMenuItem;
     FUndoKill: Integer;
     btUndo, btRedo: TSpeedButton;
     btLogicRun: TSpeedButton;          // LogicRun-venster openen
     FLogicRunForm: TLogicRunForm;
     btWaarheid: TSpeedButton;          // waarheidstabel van het paneel
     FWaarheidForm: TWaarheidForm;
     btTijd: TSpeedButton;              // tijddiagram van het paneel
     FTijdForm: TTijdForm;
     btOefening: TSpeedButton;          // opdracht van een oefening + controle
     FOefForm: TOefForm;
     btLoep: TSpeedButton;              // loep aan/uit (F7); rechtsklik: 2x, 3x, 4x
     btBoard: TSpeedButton;             // verbinding met een echt Arduino-board
     lbK8055: TLabel;                   // Velleman K8055: groen = verbonden, grijs = gezocht
     lbBoard: TLabel;                   // Arduino: groen = verbonden (UNO of MEGA), grijs = nodig maar niet verbonden
     tmBoardInd: TTimer;                // kijkt af en toe of er Arduino-onderdelen op het paneel staan
     FBoard: TBoard;
     FBoardForm: TBoardForm;
     FK8055: TK8055;      // Velleman K8055: verbindt vanzelf als er K8055-onderdelen zijn
     FLoep: TLoep;
     FpmLoep: TPopupMenu;
     // extra talen uit lang\*.po (uLangPo), in de taalkeuze na de vier
     // vaste talen: FPoCodes[i] hoort bij Taal.Items[4 + i]
     FPoCodes: TStringList;
     FPoFlags: array of TPicture;
     procedure AddPoLanguages;
     function TaalIndex: Integer;
     procedure SyncPropGridLanguageCombos;
     procedure btLogicRunClick(Sender: TObject);
     procedure btWaarheidClick(Sender: TObject);
     procedure btTijdClick(Sender: TObject);
     procedure btOefeningClick(Sender: TObject);
     procedure btLoepClick(Sender: TObject);
     procedure btBoardClick(Sender: TObject);
     procedure K8055Status(Sender: TObject);
     procedure lbK8055Click(Sender: TObject);
     procedure BoardIndicator(Sender: TObject);
     procedure lbBoardClick(Sender: TObject);
     function BoardNodig: Boolean;
     procedure LoepZoomClick(Sender: TObject);
     procedure LoepMenuPopup(Sender: TObject);
     procedure ZetLoep(AAan: Boolean);
     // na het openen van een paneel: oefening? dan het venster tonen
     procedure ToonOefening;
     procedure GridKLogicRunChange(Sender: TObject);
     procedure GridKStatusBalkChange(Sender: TObject);
     procedure LogicRunEdit(Sender: TObject);
     function LogicRunTaal: string;
     // welkomstvenster en rondleiding (uWelkom)
     procedure ToonWelkom;
     procedure WelkomBijStart(Data: PtrInt);
     procedure WelkomTaal(AIndex: Integer);
     procedure StartRondleiding;
     procedure StartLes1(Sender: TObject);
     procedure MWelkomClick(Sender: TObject);
     function IniBestand: string;
     function GetoondNiveau: TNiveau;
     procedure ZetNiveau(N: TNiveau; ABewaar: Boolean = True);
     procedure UpdateNiveauUI;
     procedure MNiveauClick(Sender: TObject);
     procedure WelkomNiveau(AIndex: Integer);
     procedure VraagNiveauVoorPaneel;
     procedure CreateUndoButtons;
     procedure UpdateUndoHints;
     procedure UpdateUndoButtons;
     procedure UndoReset;
     procedure UndoCheck;
     procedure UndoRestore(const AText: string);
     procedure DoUndo;
     procedure DoRedo;
     procedure btUndoClick(Sender: TObject);
     procedure btRedoClick(Sender: TObject);
     function BuiltinPanelName(AKind: Integer): string;
     procedure ShowBuiltinPanelTitle(AKind: Integer);
     procedure SetPanelTitle(const ATitle: string);
     procedure MarkPanelClean;
     procedure GridPaintOverlay(Sender: TObject);
     function PanelModified: Boolean;
     procedure DirtyTimerTick(Sender: TObject);
     function SavePanelAs: Boolean;
     function ConfirmDiscardPanel: Boolean;
     procedure MainFormCloseQuery(Sender: TObject; var CanClose: Boolean);
     procedure OpenPanelFromHelp(const AFileName: string);
     // keuze IEC / ANSI bovenaan in TitelBar2
     procedure cbSymbolenChange(Sender: TObject);
     procedure SyncSymbolenCombo;
     procedure SaveSymbolenSetting;
     procedure FocusPanel;
     function GetProjectHelpText(const AKeyword, ABTaal: string): string;
     procedure UpdateLastHelpObject(AObj: TObject);
     procedure OpenHelpInMiniBrowser(const FileName: string);
    {AppShowHint onderdrukt tijdens de simulatie de hints op het paneel: de
      X/Y-waarden bij de muis en de hints van de objecten}
     procedure AppShowHint(var HintStr: string; var CanShow: Boolean;
       var HintInfo: THintInfo);
  //  procedure StartBrowser(const AUrl: string);
  //  procedure StopBrowser;

    procedure BoxSelected(Sender: TObject; SelectedObj: TObject);
    procedure UpdateDeleteButtonVisual;
    procedure FreeObjAsync(Data: PtrInt);
    procedure GroepVerwijderen;
    procedure GroepKopieren;
    procedure GroepPlakken(Naast: Boolean = False);

    procedure BoxObjectMove(Sender: TObject; Obj: TControl; X, Y: Integer);
    procedure StatusFromLogicBox(Sender: TObject; const AText: string; APanel: Integer);
    function GetSoortFromObj(AObj: TObject): string;//newtest
    function IsSimObj(AObj: TObject): Boolean;
  public
     destructor Destroy; override;
     procedure LaadGridsettings;
     procedure LaadBoxsettings;
     procedure BewaarInstellingen;
   public
    SettingsFrame:TSettingsFrame;
    // allerlei variable
    fr_Settingsbestaat:Boolean;
    moduscurrent:String;
    FCurrentSender: TObject;// testnu
  end;

var
  mainForm: TmainForm;
  Beweeg:Boolean;
  temp:String;
  OpslagFileName:String;

implementation

function BuildSimulateHint(
  ALanguage: chatgridpcodeSmall.TLanguage;
  ARunMode: Boolean): string;
begin
  case ALanguage of

    chatgridpcodeSmall.lgDutch:
      if ARunMode then
        Result := 'Stop simulatie'
      else
        Result := 'Start simulatie';

    chatgridpcodeSmall.lgEnglish:
      if ARunMode then
        Result := 'Stop simulation'
      else
        Result := 'Start simulation';

    chatgridpcodeSmall.lgFrench:
      if ARunMode then
        Result := 'Arrêter la simulation'
      else
        Result := 'Démarrer la simulation';

    chatgridpcodeSmall.lgGerman:
      if ARunMode then
        Result := 'Simulation stoppen'
      else
        Result := 'Simulation starten';

  else
    if ARunMode then
      Result := 'Stop simulation'
    else
      Result := 'Start simulation';
  end;
end;

function LangToBTaal(L: chatgridpcodeSmall.TLanguage): string;
begin
  case L of
    chatgridpcodeSmall.lgDutch:   Result := 'NL';
    chatgridpcodeSmall.lgEnglish: Result := 'ENG';
    chatgridpcodeSmall.lgFrench:  Result := 'FR';
    chatgridpcodeSmall.lgGerman:  Result := 'DU';
  else
    Result := 'NL';
  end;
end;

function MyTr(const ABTaal, NL, ENG, FR, DU: string): string;
begin
  if ABTaal = 'NL' then
    Result := NL
  else if ABTaal = 'ENG' then
    Result := PoTr(ENG)   // of een extra taal (uLangPo)
  else if ABTaal = 'FR' then
    Result := FR
  else if ABTaal = 'DU' then
    Result := DU
  else
    Result := PoTr(ENG);
end;

{$R *.lfm}

{ TmainForm }

function TmainForm.GetProjectHelpText(const AKeyword, ABTaal: string): string;
begin
  if SameText(AKeyword, 'logicbox') then
  begin
    Result := TrHelp(ABTaal,
      'LogicBox'#13#10#13#10 +
      '- Centrale container voor simulatie-objecten.'#13#10 +
      '- Beheert selectie, events en statusmeldingen.'#13#10 +
      '- Kan child-objecten blokkeren in runmode.',
      'LogicBox'#13#10#13#10 +
      '- Central container for simulation objects.'#13#10 +
      '- Manages selection, events and status messages.'#13#10 +
      '- Can block child objects in run mode.',
      'LogicBox'#13#10#13#10 +
      '- Conteneur central pour les objets de simulation.'#13#10 +
      '- Gère la sélection, les événements et les messages d''état.'#13#10 +
      '- Peut bloquer les objets enfants en mode exécution.',
      'LogicBox'#13#10#13#10 +
      '- Zentraler Container für Simulationsobjekte.'#13#10 +
      '- Verwaltet Auswahl, Ereignisse und Statusmeldungen.'#13#10 +
      '- Kann Kindobjekte im Run-Modus sperren.');
    Exit;
  end;

  Result := '';
end;

procedure TmainForm.UpdateLastHelpObject(AObj: TObject);
begin
  if Assigned(AObj) then
    FLastHelpObject := AObj;
end;

function TMainForm.StrHolderToStream(StrHolder: TStrHolder): TMemoryStream;
 var
  StringStream: TStringStream;

begin
  Result := TMemoryStream.Create; // Maak een nieuwe geheugenstream
  try
    StringStream := TStringStream.Create(StrHolder.Strings.Text, TEncoding.UTF8);
    try
      StringStream.Position := 0;
      Result.CopyFrom(StringStream, StringStream.Size);
      Result.Position := 0; // Reset de stream naar het begin
    finally
      StringStream.Free;
    end;
  except
    Result.Free; // Voorkom geheugenlekken bij fouten
    raise;
  end;
end;

function TmainForm.GetStatusBarPanelHint(APanelIndex: Integer): string;
var
  BTaalCode: string;
begin
  BTaalCode := LangToBTaal(Grid.Language);

  case APanelIndex of
    0:
      Result := MyTr(BTaalCode,
        'Toont de naam of info van het actieve object',
        'Shows the name or info of the active object',
        'Affiche le nom ou les infos de l''objet actif',
        'Zeigt den Namen oder die Infos des aktiven Objekts');
    1:
      Result := MyTr(BTaalCode,
        'Toont de actuele status of functie',
        'Shows the current status or function',
        'Affiche l''état actuel ou la fonction',
        'Zeigt den aktuellen Status oder die Funktion');
    2:
      Result := MyTr(BTaalCode,
        'Toont de X- en Y-positie van het huidige object',
        'Displays the X and Y position of the current object',
        'Affiche la position X et Y de l'+'objet actuel',
        'ZZeigt die X- und Y-Position des aktuellen Objekts an');
    3:
      Result := MyTr(BTaalCode,
        'Toont het type van het object',
        'Shows the object type',
        'Affiche le type de l''objet',
        'Zeigt den Typ des Objekts');
    4:
      Result := MyTr(BTaalCode,
        'Toont extra debuginformatie',
        'Shows extra debug information',
        'Affiche des informations de débogage supplémentaires',
        'Zeigt zusätzliche Debug-Informationen');


  else
    Result := MyTr(BTaalCode,
        'Statusbalk',
        'Status bar',
        'Barre d''état',
        'Statusleiste');
  end;
end;

function TmainForm.TranslateTab(const TabName: string; Lang: chatgridpcodeSmall.TLanguage): string;
begin
  case Lang of
    chatgridpcodeSmall.lgDutch:
      begin
        if TabName = 'Algemeen' then Result := 'Algemeen'
        else if TabName = 'SchakelElementen' then Result := 'Schakelelementen'
        else if TabName = 'Hints' then Result := 'Hints';
      end;
    chatgridpcodeSmall.lgEnglish:
      begin
        if TabName = 'Algemeen' then Result := 'General'
        else if TabName = 'SchakelElementen' then Result := 'Switch Elements'
        else if TabName = 'Hints' then Result := 'Hints';
      end;
    chatgridpcodeSmall.lgFrench:
      begin
        if TabName = 'Algemeen' then Result := 'Général'
        else if TabName = 'SchakelElementen' then Result := 'Éléments de commutation'
        else if TabName = 'Hints' then Result := 'Conseils';
      end;
    chatgridpcodeSmall.lgGerman:
      begin
        if TabName = 'Algemeen' then Result := 'Allgemein'
        else if TabName = 'SchakelElementen' then Result := 'Schaltereinheiten'
        else if TabName = 'Hints' then Result := 'Hinweise';
      end;
  else
    Result := TabName; // Fallback
  end;
end;

procedure TmainForm.BoxObjectMove(Sender: TObject; Obj: TControl; X, Y: Integer);
begin
  // Naam van het object + positie tonen
  StatusBar1.Panels.Items[2].Text := Format('%s  X=%d  Y=%d', [Obj.ClassName, X, Y]);
end;


procedure TmainForm.StatusFromLogicBox(Sender: TObject; const AText: string; APanel: Integer);
var
  src    : TObject;
  soortN : string;
  isClear: Boolean;
begin
  UpdateLastHelpObject(Sender);
  if (StatusBar1 = nil) then Exit;

  isClear := (Trim(AText) = '');

  // -----------------------------
  // 0) bron bepalen (1x, voor alle panels)
  // -----------------------------
  src := nil;
  if Sender is TjanSimLogicBox then
    src := TjanSimLogicBox(Sender).LastStatusSender
  else
    src := Sender;

  // -----------------------------
  // 1) Altijd eerst: state resetten bij leegmaken
  // -----------------------------
  if isClear then
  begin
    // Kleurblok panel 0 uit (BELANGRIJK: anders blijft blokje staan)
    FPanel0HasKind := False;
    FPanel0KindColor := clNone;

    // Icons resetten (optioneel maar meestal gewenst)
    if (APanel >= Low(FSBIcon)) and (APanel <= High(FSBIcon)) then
      FSBIcon[APanel] := -1;

    // Panel 3 leeg bij clear
    if (StatusBar1.Panels.Count > 3) then
      StatusBar1.Panels[3].Text := '';
  end;

  // -----------------------------
  // 2) Tekst zetten
  // -----------------------------
  if StatusBar1.Panels.Count > 0 then
  begin
    if (APanel >= 0) and (APanel < StatusBar1.Panels.Count) then
      StatusBar1.Panels[APanel].Text := AText;
  end
  else
    StatusBar1.SimpleText := AText;

  // -----------------------------
  // 2b) Panel 3: altijd ClassName tonen (bij niet-clear)
  // -----------------------------
  if (StatusBar1.Panels.Count > 3) then
  begin
    if not isClear then
    begin
      if Assigned(src) then
        StatusBar1.Panels[3].Text := src.ClassName
      else
        StatusBar1.Panels[3].Text := '';
    end
    else
      StatusBar1.Panels[3].Text := '';
  end;

  // -----------------------------
  // 3) Panel 0: kleur bepalen (alleen als er iets te tonen is)
  // -----------------------------
  if (APanel = 0) and (not isClear) then
  begin
    FSBIcon[0] := -1;

    FPanel0HasKind := False;
    FPanel0KindColor := clNone;
    soortN := '';
    if src is TjanSimButton then
      soortN := Trim(TjanSimButton(src).Soort)
    else if src is TjanSimKnop then
      soortN := Trim(TjanSimKnop(src).Soort)
    else if src is TjanSimSensor then
      soortN := Trim(TjanSimSensor(src).Soort)
    else if src is TjanSimWarm then
      soortN := Trim(TjanSimWarm(src).Soort)
    else if src is TjanSimPuls then
      soortN := Trim(TjanSimPuls(src).Soort)
    else if src is TjanDipSwitsh then
      soortN := Trim(TjanDipSwitsh(src).Soort)
    else if src is TjanLogic then
      soortN := Trim(TjanLogic(src).Soort)
    else if src is TjanTeller then
      soortN := Trim(TjanTeller(src).Soort)
    else if src is TjanMemory then
      soortN := Trim(TjanMemory(src).Soort)
    else if src is TjanSimLight then
      soortN := Trim(TjanSimLight(src).Soort)
    else if src is TjanSimRelais then
      soortN := Trim(TjanSimRelais(src).Soort)
    else if src is TjanSimBuzzer then
      soortN := Trim(TjanSimBuzzer(src).Soort)
    else if src is TjanDisplay then
      soortN := Trim(TjanDisplay(src).Soort);
          // aanpassen uibreiden type



    if SameText(soortN, 'Invoer') then
    begin
      FPanel0KindColor := Grid.ColorInput;
      FPanel0HasKind := True;
    end
    else if SameText(soortN, 'Verwerking') then
    begin
      FPanel0KindColor := Grid.ColorProcessing;
      FPanel0HasKind := True;
    end
    else if SameText(soortN, 'Uitvoer') then
    begin
      FPanel0KindColor := Grid.ColorOutput;
      FPanel0HasKind := True;
    end;
  end;

  // -----------------------------
  // 4) Icons panel 1..3 (alleen als er iets te tonen is)
  // -----------------------------
  if not isClear then
  begin
    case APanel of
      1:
        begin
          if (Trim(AText) = '1') or (Pos('= 1', AText) > 0) then
            FSBIcon[1] := 47
          else
            FSBIcon[1] := 48;
        end;
      2: FSBIcon[2] := 1;
      3: FSBIcon[3] := -1;
    end;
  end;
  StatusBar1.Invalidate;
end;

function TmainForm.GetSoortFromObj(AObj: TObject): string;
begin
  Result := '';
  if AObj is TjanSimButton then Exit(Trim(TjanSimButton(AObj).Soort));
  if AObj is TjanSimKnop   then Exit(Trim(TjanSimKnop(AObj).Soort));
  if AObj is TjanSimSensor then Exit(Trim(TjanSimSensor(AObj).Soort));
  if AObj is TjanSimWarm   then Exit(Trim(TjanSimWarm(AObj).Soort));
  if AObj is TjanSimPuls  then Exit(Trim(TjanSimPuls(AObj).Soort));
  if AObj is TjanDipSwitsh  then Exit(Trim(TjanDipSwitsh(AObj).Soort));
  if AObj is TjanLogic  then Exit(Trim(TjanLogic(AObj).Soort));
  if AObj is TjanTeller  then Exit(Trim(TjanTeller(AObj).Soort));
  if AObj is TjanMemory  then Exit(Trim(TjanMemory(AObj).Soort));
  if AObj is TjanSimLight  then Exit(Trim(TjanSimLight(AObj).Soort));
  if AObj is TjanSimRelais  then Exit(Trim(TjanSimRelais(AObj).Soort));
  if AObj is TjanSimBuzzer  then Exit(Trim(TjanSimBuzzer(AObj).Soort));
  if AObj is TjanDisplay  then Exit(Trim(TjanDisplay(AObj).Soort));
  // aanpassen
end;

function TmainForm.IsSimObj(AObj: TObject): Boolean;
begin
  Result :=
    (AObj is TjanSimButton) or
    (AObj is TjanSimKnop) or
    (AObj is TjanSimSensor) or
    (AObj is TjanSimWarm)or
    (AObj is TjanSimPuls) or
    (AObj is TjanDipSwitsh) or
    (AObj is TjanLogic)or
    (AObj is TjanTeller)or
    (AObj is TjanMemory) or
    (AObj is TjanSimLight)or
    (AObj is TjanSimRelais)or
    (AObj is TjanSimBuzzer)or
    (AObj is TjanDisplay);
  // aanpassen voor ander type
end;


procedure TmainForm.BewaarInstellingen;
var
  Dir, EigenLR, Msg: string;
  Ini: TIniFile;
begin
  // Instellingen van de tabbladen Algemeen en SchakelElementen bewaren in de
  // bestanden die LaadGridsettings/LaadBoxsettings bij het starten inlezen.
  // De hintteksten (tabblad Hints) volgen de gekozen taal en worden niet bewaard.
  if not Assigned(SettingsFrame) then Exit;
  Dir := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)) + 'ini');

  // Een niveau is actief en in Instellingen zijn zelf knoppen aan- of
  // uitgezet: dat wordt de eigen keuze, maar alleen na een duidelijk Ja.
  // Eerst beslissen, dan pas bewaren.
  if (FNiveau <> nvEigen) and not NiveauKlopt(Box, Grid, FNiveau) then
  begin
    Msg := Format(MyTr(LogicRunTaal,
        'Je hebt onderdelen aan- of uitgezet terwijl het niveau "%s" actief is.',
        'You switched components on or off while the level "%s" is active.',
        'Vous avez activé ou désactivé des composants alors que le niveau « %s » est actif.',
        'Sie haben Bauteile ein- oder ausgeschaltet, während die Stufe „%s“ aktiv ist.'),
        [NiveauNaam(LogicRunTaal, FNiveau)]) + LineEnding +
      MyTr(LogicRunTaal,
        'Wil je dit bewaren als je eigen keuze? Je vorige eigen keuze wordt dan vervangen.',
        'Do you want to save this as your own selection? Your previous own selection is then replaced.',
        'Voulez-vous l''enregistrer comme votre choix personnel ? Votre choix personnel précédent sera remplacé.',
        'Möchten Sie das als Ihre eigene Auswahl speichern? Ihre vorherige eigene Auswahl wird dann ersetzt.');
    if MessageDlg(Msg, mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    begin
      FNiveau := nvEigen;
      FNiveauBekend := True;
      Box.KBoard := True;   // hoort bij Eigen keuze (staat niet in Instellingen)
      SchrijfNiveau(IniBestand, nvEigen);
    end
    else
      PasNiveauToe(Box, Grid, FNiveau);   // terug naar het niveau
  end;

  try
    ForceDirectories(Dir);
    if FNiveau = nvEigen then
    begin
      SettingsFrame.PropB2.SaveToIniFile(Dir + 'defaultgrid.ini');
      SettingsFrame.PropB22.SaveToIniFile(Dir + 'defaultschakel.ini');
    end
    else
    begin
      // Een niveau is actief: kleuren, titel en raster (tabblad Algemeen) wel
      // bewaren, maar de knoppen niet: ini\defaultschakel.ini en KLogicRun
      // blijven de eigen keuze van de gebruiker.
      EigenLR := 'True';
      if FileExists(Dir + 'defaultgrid.ini') then
      begin
        Ini := TIniFile.Create(Dir + 'defaultgrid.ini');
        try
          EigenLR := Ini.ReadString('Properties', 'KLogicRun', 'True');
        finally
          Ini.Free;
        end;
      end;
      SettingsFrame.PropB2.SaveToIniFile(Dir + 'defaultgrid.ini');
      Ini := TIniFile.Create(Dir + 'defaultgrid.ini');
      try
        Ini.WriteString('Properties', 'KLogicRun', EigenLR);
      finally
        Ini.Free;
      end;
    end;
  except
    // bewaren mag het sluiten van het venster niet tegenhouden
  end;
  // het menu Niveau volgt wat er nu in de balk staat
  UpdateNiveauUI;
end;

procedure TMainForm.RemoveSettingsFrame(Sender: TObject);
begin
  if Sender = SettingsFrame then
  begin
    BewaarInstellingen;
    FreeAndNil(SettingsFrame); // Zorgt ervoor dat het object correct wordt vrijgegeven
    SaveSymbolenSetting;   // de Box is de waarheid (ook na een keuze bovenaan)
    SyncSymbolenCombo;
  end;
end;

// keuzelijst bovenaan volgt de eigenschap KSymbolen van de Box
procedure TmainForm.SyncSymbolenCombo;
begin
  if Assigned(FcbSymbolen) then
    FcbSymbolen.ItemIndex := Ord(Box.KSymbolen) - Ord(IEC);   // 0 = IEC, 1 = ANSI
end;

procedure TmainForm.cbSymbolenChange(Sender: TObject);
begin
  if FcbSymbolen.ItemIndex < 0 then Exit;
  Box.KSymbolen := TjanSymbolen(FcbSymbolen.ItemIndex + Ord(IEC));
  SaveSymbolenSetting;
  FocusPanel;
end;

// KSymbolen meteen in ini\defaultschakel.ini zetten (zelfde vorm als het
// instellingenscherm: RowN_Name + waarde), zodat de keuze blijft na herstarten
procedure TmainForm.SaveSymbolenSetting;
var
  Ini: TIniFile;
  FileName: string;
  i, N: Integer;
  Found: Boolean;
begin
  FileName := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) + 'ini' +
    PathDelim + 'defaultschakel.ini';
  try
    // ontbreekt het bestand, dan wordt het hier aangemaakt (alleen de rij
    // KSymbolen): LaadBoxsettings vindt het dan bij de volgende start
    ForceDirectories(ExtractFilePath(FileName));
    Ini := TIniFile.Create(FileName);
    try
      N := Ini.ReadInteger('Settings', 'RowCount', 0);
      Found := False;
      for i := 1 to N do
        if SameText(Ini.ReadString('Properties', 'Row' + IntToStr(i) + '_Name', ''), 'KSymbolen') then
          Found := True;
      if not Found then
      begin
        Inc(N);
        Ini.WriteInteger('Settings', 'RowCount', N);
        Ini.WriteString('Properties', 'Row' + IntToStr(N) + '_Name', 'KSymbolen');
        Ini.WriteInteger('RowTags', 'Row' + IntToStr(N) + '_IntValue', 0);
        Ini.WriteString('RowTags', 'Row' + IntToStr(N) + '_StrValue', '');
      end;
      Ini.WriteString('Properties', 'KSymbolen',
        GetEnumName(TypeInfo(TjanSymbolen), Ord(Box.KSymbolen)));
    finally
      Ini.Free;
    end;
  except
    // bewaren mag de keuze niet tegenhouden
  end;
end;



procedure TmainForm.killframes;
begin
 if fr_Settingsbestaat = True then
  begin
    BewaarInstellingen;
    SettingsFrame.Parent := self;
    SettingsFrame.Free;
    SettingsFrame := nil;
    fr_Settingsbestaat := False;
    SaveSymbolenSetting;
    SyncSymbolenCombo;
    Grid.Repaint;
  end;

end;


procedure TmainForm.SpeedButton1MouseEnter(Sender: TObject);
begin
 UpdateLastHelpObject(Sender);

end;

procedure TmainForm.StatusBar1DrawPanel(StatusBar: TStatusBar;
  Panel: TStatusPanel; const Rect: TRect);
var
  idx : Integer;
  R, RTxt, CBox : TRect;
  s   : string;
begin
  idx := Panel.Index;
  R   := Rect;
  s   := Panel.Text;

  // achtergrond + font per panel
  case idx of
    0:
    begin
      StatusBar.Canvas.Brush.Color := clCream;
      StatusBar.Canvas.FillRect(R);
      StatusBar.Canvas.Font.Color := clNavy;
      StatusBar.Canvas.Font.Style := [fsBold];
    end;

    1:
    begin
      StatusBar.Canvas.Brush.Color := clCream;
      StatusBar.Canvas.FillRect(R);
      StatusBar.Canvas.Font.Color := clRed;
      StatusBar.Canvas.Font.Style := [fsBold];
    end;

    2:
    begin
      StatusBar.Canvas.Brush.Color := clCream;
      StatusBar.Canvas.FillRect(R);
      StatusBar.Canvas.Font.Color := clGreen;
      StatusBar.Canvas.Font.Style := [fsBold];
    end;

    3:
    begin
      StatusBar.Panels.Items[3].Alignment:=taCenter;
      StatusBar.Canvas.Brush.Color := clYellow;
      StatusBar.Canvas.FillRect(R);
      StatusBar.Canvas.Font.Color := clGreen;
      StatusBar.Canvas.Font.Style := [fsBold];
    end;
  end;

  RTxt := R;

  // Panel 0: kleurblokje tekenen
  if (idx = 0) and FPanel0HasKind and (Trim(Panel.Text) <> '') then
  begin
    CBox.Left   := R.Left + 6;
    CBox.Right  := CBox.Left + 14;
    CBox.Top    := R.Top + 4;
    CBox.Bottom := R.Bottom - 4;

    StatusBar.Canvas.Brush.Color := FPanel0KindColor;
    StatusBar.Canvas.Pen.Color := clBlack;
    StatusBar.Canvas.Rectangle(CBox);
    //reset default color
    StatusBar.Canvas.Brush.Color:=clYellow;
    RTxt.Left := CBox.Right + 8; // tekst na blokje
  end;

  // Icons alleen voor panel 1..3 (panel 0 is kleurblokje)
  if (idx <> 0) and (idx >= Low(FSBIcon)) and (idx <= High(FSBIcon)) then
    DrawPanelIconAndShift(RTxt, FSBIcon[idx]);

  // tekst tekenen
  if idx = 3 then
    DrawText(StatusBar.Canvas.Handle, PChar(s), Length(s), RTxt,
      DT_LEFT or DT_VCENTER or DT_WORDBREAK)
  else
    DrawText(StatusBar.Canvas.Handle, PChar(s), Length(s), RTxt,
      DT_LEFT or DT_VCENTER or DT_SINGLELINE);

end;

 procedure TmainForm.DrawPanelIconAndShift(var AR: TRect; AImageIndex: Integer);
 var
   x, y: Integer;
 begin
   if (AImageIndex < 0) or (AImageIndex >= ImageList1.Count) then Exit;

   x := AR.Left + 4;
   y := AR.Top + ((AR.Bottom - AR.Top) - ImageList1.Height) div 2;

   ImageList1.Draw(StatusBar1.Canvas, x, y, AImageIndex);

   // schuif tekstgebied naar rechts
   Inc(AR.Left, ImageList1.Width + 8);
 end;



 procedure TmainForm.StatusBar1MouseMove(Sender: TObject; Shift: TShiftState; X,
   Y: Integer);
 var
   i, Accumulator: Integer;
 begin
   Accumulator := 0;

   for i := 0 to StatusBar1.Panels.Count - 1 do
   begin
     Accumulator := Accumulator + StatusBar1.Panels[i].Width;
     if X < Accumulator then
     begin
       StatusBar1.Hint := GetStatusBarPanelHint(i);
       Break;
     end;
   end;
 end;




procedure TmainForm.maaksettingsframe;
var
  centerleft: integer;
  WR: TRect;
Begin
  SettingsFrame := TSettingsFrame.Create(nil);
  SettingsFrame.Hide;
  // zo hoog als het werkvlak (de lijsten schuiven als ze toch te lang zijn),
  // 18 breder dan de kolommen voor de schuifbalk
  WR := Grid.GetWorkAreaRect;
  SettingsFrame.Height := WR.Bottom - WR.Top - 10;
  if SettingsFrame.Height < 500 then SettingsFrame.Height := 500;
  SettingsFrame.Width := 384;
  SettingsFrame.Parent := Grid;
  SettingsFrame.Note.SetBounds(0, 0, SettingsFrame.Width, SettingsFrame.Height);

  SettingsFrame.Left := (Grid.Width  - SettingsFrame.Width)  div 2;
  if WR.Bottom - WR.Top - 10 >= 500 then
    SettingsFrame.Top := WR.Top + 5
  else
    SettingsFrame.Top  := (Grid.Height - SettingsFrame.Height +80) div 2;

  // Stel de verwijdercallback in
  SettingsFrame.OnRemove := @RemoveSettingsFrame;

     SettingsFrame.LinkCloseButton(settingsFrame.PropB2.FCloseButton);
     SettingsFrame.LinkCloseButton(SettingsFrame.PropB22.FCloseButton);
     SettingsFrame.LinkCloseButton(SettingsFrame.PropB222.FCloseButton);


  //  PropB2.InfoTextHolder:=InfoTextHolder_DU;
    SettingsFrame.PropB2.Note:= SettingsFrame.Note;  // Belangrijk om een capture te doen van PropB2
    SettingsFrame.PropB2.DefaultPropHolder:=SettingsFrame.iniGrid;
    SettingsFrame.PropB2.TranslationHolder:= SettingsFrame.StringHolderTranslations;
    SettingsFrame.PropB2.AddRelevantProperties('Color,ColorInput,ColorOutput,ColorProcessing,GridX,GridY,'+
                                  'DotColor,Titel,SavePicFormat,ShowGrid,Capture,KLogicRun,KStatusBalk');
    SettingsFrame.PropB2.ConnectObject := mainForm.Grid;
    SettingsFrame.PropB2.Cols[0];
    //__________________________________
 //   PropB22.InfoTextHolder:=InfoTextHolder_NL;
    SettingsFrame.PropB22.Note:= SettingsFrame.Note;  // Belangrijk om een capture te doen van PropB22
    SettingsFrame.PropB22.DefaultPropHolder:=SettingsFrame.iniBox_schakellelementen;
    SettingsFrame.PropB22.TranslationHolder:=SettingsFrame.StringHolderTranslations;
    SettingsFrame.PropB22.AddRelevantProperties('KColor,KBuzzer,KMotor,KDisplay,KDraad,KLamp,'+
                                  'KLogicAnd,KLogicNot,KLogicOr,KLogicNand,KLogicNor,KLogicXor,KMemory,KRelais,'+
                                  'KTeller,KStappen,KFlipFlop,KStopwatch,KSlagboom,KVoeding,KBron,KWisselbron,KZekering,KAmpMeter,KWattMeter,KWeerstand,KLamp2,KSchakelaar2,KWisselschakelaar,KPuls2,KDip2,KVoltmeter2,KScoop,KLed2,KDiode,KCondensator,KPotmeter,KLDR,KNTC,KTransistor,KMagnetisme,KMotoren,KMeter,KSymbolen');
    SettingsFrame.PropB22.ConnectObject :=mainForm.Box;
    SettingsFrame.PropB22.Cols[0];
    //__________________________________
 //  PropB222.InfoTextHolder:=InfoTextHolder_NL;
    SettingsFrame.PropB222.Note:= SettingsFrame.Note;  // Belangrijk om een capture te doen van PropB222
    SettingsFrame.PropB222.DefaultPropHolder:=SettingsFrame.iniBox_Hints;
    SettingsFrame.PropB222.TranslationHolder:= SettingsFrame.StringHolderTranslations;
    SettingsFrame.PropB222.AddRelevantProperties('HBuzzer,HMotor,HDisplay,HDraad,HLamp,'+
                                  'HLogicAnd,HLogicNot,HLogicOr,HLogicNand,HLogicNor,HLogicXor,HMemory,HRelais,'+
                                  'HTeller,HStappen,HFlipFlop,HStopwatch,HMeter,HRailPlus,HRailMin,HBron,HWisselbron,HZekering,HAmpMeter,HWattMeter,HWeerstand,HLamp2,HSchakelaar2,HWisselschakelaar,HPuls2,HDip2,HVoltmeter2,HScoop,HLed2,HDiode,HCondensator,HPotmeter,HLDR,HNTC,HTransistor,HMagneet,HKompas,HVeldplaat,HSpoel,HIJzer,HRelaisModel,HSchommel,HElektromotor,HNulmeter,HDraaimagneet,HTransformator,HStappenmotor,HServo,HVentilator,'+
                                  'HPersoon,HWagen,HMuziek,HVerkeer,HSlagboom,ShowHint');
    SettingsFrame.PropB222.ConnectObject := mainForm.Box;
    SettingsFrame.PropB222.Cols[0];
    SettingsFrame.Note.ActivePageIndex:=0;
    SettingsFrame.Note.Pages[0].Show;// Propertys van TJanGridS(Grid)

    moduscurrent:='Settings';
    mainform.StatusBar1.Panels.Items[2].Text:=moduscurrent;
    SettingsFrame.Note.ShowTabs:=true;
    fr_settingsbestaat := True;
    SyncPropGridLanguageCombos;
    SettingsFrame.Show;


end;

// De taalkeuze onderaan in de instellingen (AdvancedPropertyGrid) kent alleen
// Nederlands/Engels/Frans/Duits. Bij een extra taal (uLangPo) heet de
// tweede keuze (Engels, waarop de extra taal steunt) bv. 'Italiano'.
procedure TmainForm.SyncPropGridLanguageCombos;

  procedure Scan(AParent: TWinControl);
  var
    I: Integer;
    C: TControl;
    Cb: TComboBox;
  begin
    for I := 0 to AParent.ControlCount - 1 do
    begin
      C := AParent.Controls[I];
      if (C is TComboBox) and (TComboBox(C).Items.Count = 4) and
         (TComboBox(C).Items[0] = 'Nederlands') then
      begin
        Cb := TComboBox(C);
        if PoActive then
          Cb.Items[1] := Taal.Items[Taal.ItemIndex]
        else
          Cb.Items[1] := 'Engels';
        Cb.ItemIndex := TaalIndex;
      end
      else if C is TWinControl then
        Scan(TWinControl(C));
    end;
  end;

begin
  if Assigned(SettingsFrame) then
    Scan(SettingsFrame);
end;


procedure TmainForm.SaveLanguageSetting;
var
  Ini: TIniFile;
begin
  // Naast het programma, niet in de huidige map (onder Linux is dat vaak ~).
  // Een map die niet schrijfbaar is, mag de taalwissel niet tegenhouden.
  try
    Ini := TIniFile.Create(ExtractFilePath(ParamStr(0)) + IniFileName);
    try
      // Language = 0..3 (vaste talen); bij een extra taal 1 (Engels, voor een
      // oudere versie van Logic) en de code in LanguageCode
      Ini.WriteInteger('Settings', 'Language', TaalIndex);
      if PoActive then
        Ini.WriteString('Settings', 'LanguageCode', PoCode)
      else
        Ini.DeleteKey('Settings', 'LanguageCode');
    finally
      Ini.Free;
    end;
  except
  end;
end;

// Extra talen uit lang\*.po achteraan in de taalkeuze zetten, met hun vlag
// (lang\<code>.png) als die er is.
procedure TmainForm.AddPoLanguages;
var
  Names: TStringList;
  I: Integer;
  F: string;
begin
  if not Assigned(FPoCodes) then FPoCodes := TStringList.Create;
  Names := TStringList.Create;
  try
    PoListLanguages(FPoCodes, Names);
    SetLength(FPoFlags, FPoCodes.Count);
    for I := 0 to FPoCodes.Count - 1 do
    begin
      Taal.Items.Add(Names[I]);
      FPoFlags[I] := nil;
      F := PoLangDir + FPoCodes[I] + '.png';
      if FileExists(F) then
      try
        FPoFlags[I] := TPicture.Create;
        FPoFlags[I].LoadFromFile(F);
      except
        FreeAndNil(FPoFlags[I]);
      end;
    end;
  finally
    Names.Free;
  end;
  if Taal.Items.Count > Taal.DropDownCount then
    Taal.DropDownCount := Taal.Items.Count;
end;

// Index van de vaste taal: 0 = NL, 1 = EN, 2 = FR, 3 = DE. Een extra taal
// werkt intern als Engels.
function TmainForm.TaalIndex: Integer;
begin
  Result := Taal.ItemIndex;
  if Result > 3 then Result := 1
  else if Result < 0 then Result := 0;
end;

procedure TmainForm.LaadBoxsettings;
var
  Ini: TIniFile;
  IniPath, FileName: string;
  i, RowCount: Integer;
  PropName, PropValue: string;
begin
  // Pad naar .\ini\defaultgrid.ini
  IniPath  := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) + 'ini';
  FileName := IncludeTrailingPathDelimiter(IniPath) + 'defaultschakel.ini';
  if not FileExists(FileName) then
  begin
    ShowMessage('defaultschakel.ini niet gevonden: ' + FileName);
    Exit;
  end;
  Ini := TIniFile.Create(FileName);
  try
    // Aantal properties lezen
    RowCount := Ini.ReadInteger('Settings', 'RowCount', 0);
    for i := 1 to RowCount do
    begin
      // Naam van de property
      PropName := Ini.ReadString('Properties',
                                 'Row' + IntToStr(i) + '_Name',
                                 '');
      if PropName = '' then
        Continue;
      // Waarde van de property
      PropValue := Ini.ReadString('Properties', PropName, '');

      if PropValue = '' then
        Continue;

      try
        // Zet de property direct op je Grid
        SetPropValue(Box, PropName, PropValue);
      except
        // ongeldige property negeren
      end;
    end;
    // Box direct hertekenen
    Box.Invalidate;
  finally
    Ini.Free;
  end;
end;
{
procedure TmainForm.StartBrowser(const AUrl: string);
var
  ExePath: string;
begin
  ExePath := IncludeTrailingPathDelimiter(ExtractFilePath(Application.ExeName)) + 'browser.exe';

  if not FileExists(ExePath) then
  begin
    ShowMessage('browser.exe niet gevonden: ' + ExePath);
    Exit;
  end;

  // Als hij al draait: eventueel niets doen, of opnieuw starten.
  if Assigned(FBrowserProc) and FBrowserProc.Running then
    Exit;

  FreeAndNil(FBrowserProc);

  FBrowserProc := TProcessUTF8.Create(nil);
  FBrowserProc.Executable := ExePath;
  FBrowserProc.Parameters.Add('--url=' + AUrl);

  // poNoConsole alleen als het bestaat (optioneel)
  {$IFDEF Windows}
  {$IF DECLARED(poNoConsole)}
  FBrowserProc.Options := [poNoConsole];
  {$ENDIF}
  {$ENDIF}

  FBrowserProc.Execute;
end;}
{
procedure TmainForm.StopBrowser;
begin
  if Assigned(FBrowserProc) then
  begin
    try
      if FBrowserProc.Running then
        FBrowserProc.Terminate(0); // forceert beëindigen van browser.exe
    except
      // negeren: afsluiten hoofdapp moet doorlopen
    end;

    FreeAndNil(FBrowserProc);
  end;
end;}
procedure TmainForm.LaadGridsettings;
var
  Ini: TIniFile;
  IniPath, FileName: string;
  i, RowCount: Integer;
  PropName, PropValue: string;
begin
  // Pad naar .\ini\defaultgrid.ini
  IniPath  := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) + 'ini';
  FileName := IncludeTrailingPathDelimiter(IniPath) + 'defaultgrid.ini';

  if not FileExists(FileName) then
  begin
    ShowMessage('defaultgrid.ini niet gevonden: ' + FileName);
    Exit;
  end;

  Ini := TIniFile.Create(FileName);
  try
    // Aantal properties lezen
    RowCount := Ini.ReadInteger('Settings', 'RowCount', 0);

    for i := 1 to RowCount do
    begin
      // Naam van de property
      PropName := Ini.ReadString('Properties',
                                 'Row' + IntToStr(i) + '_Name',
                                 '');
      if PropName = '' then
        Continue;

      // Waarde van de property
      PropValue := Ini.ReadString('Properties', PropName, '');

      if PropValue = '' then
        Continue;

      try
        // Zet de property direct op je Grid
        SetPropValue(Grid, PropName, PropValue);
      except
        // ongeldige property negeren
      end;
    end;

    // Grid direct hertekenen
    Grid.Invalidate;
  finally
    Ini.Free;
  end;
end;


procedure TmainForm.LoadLanguageSetting;
var
  Ini: TIniFile;
  LanguageIndex: Integer;
begin
  Ini := TIniFile.Create(ExtractFilePath(ParamStr(0)) + IniFileName);
  try
    LanguageIndex := Ini.ReadInteger('Settings', 'Language', 0);
    if (LanguageIndex >= 0) and (LanguageIndex <= 3) then
      Taal.ItemIndex := LanguageIndex
    else
      Taal.ItemIndex := 0;
    // extra taal (lang\<code>.po)
    if Assigned(FPoCodes) and
       (FPoCodes.IndexOf(Ini.ReadString('Settings', 'LanguageCode', '')) >= 0) then
      Taal.ItemIndex := 4 + FPoCodes.IndexOf(Ini.ReadString('Settings', 'LanguageCode', ''));
    // Roep direct de change event aan zodat alles wordt bijgewerkt
    TaalChange(Taal);
  finally
    Ini.Free;
  end;
end;

function ConvertTLanguage(lang: chatgridpcodeSmall.TLanguage): advancedPropertyGridComponent.TLanguage;
begin
  case lang of
    chatgridpcodeSmall.lgDutch:  Result := advancedPropertyGridComponent.lgDutch;
    chatgridpcodeSmall.lgEnglish: Result := advancedPropertyGridComponent.lgEnglish;
    chatgridpcodeSmall.lgFrench:  Result := advancedPropertyGridComponent.lgFrench;
    chatgridpcodeSmall.lgGerman:  Result := advancedPropertyGridComponent.lgGerman;
  else
    Result := advancedPropertyGridComponent.lgEnglish; // Standaardwaarde als failsafe
  end;
end;

// Taalkeuze: alleen het vlaggetje uit Flags tonen (de naam staat in de hint);
// een extra taal toont lang\<code>.png of anders de code (IT, ES ...)
procedure TmainForm.TaalDrawItem(Control: TWinControl; Index: Integer;
  ARect: TRect; State: TOwnerDrawState);
var
  C: TCanvas;
  P: Integer;
  R: TRect;
begin
  C := TComboBox(Control).Canvas;
  if odSelected in State then
    C.Brush.Color := clHighlight
  else
    C.Brush.Color := TComboBox(Control).Color;
  C.FillRect(ARect);
  if (Index >= 0) and (Index <= 3) and (Index < Flags.Count) then
    Flags.Draw(C, ARect.Left + 4, ARect.Top + (ARect.Bottom - ARect.Top - Flags.Height) div 2, Index)
  else if Assigned(FPoCodes) and (Index - 4 >= 0) and (Index - 4 < FPoCodes.Count) then
  begin
    P := Index - 4;
    if (P < Length(FPoFlags)) and Assigned(FPoFlags[P]) then
    begin
      R := Rect(0, 0, Flags.Width, Flags.Height);
      OffsetRect(R, ARect.Left + 4, ARect.Top + (ARect.Bottom - ARect.Top - Flags.Height) div 2);
      C.StretchDraw(R, FPoFlags[P].Graphic);
    end
    else
    begin
      C.Brush.Style := bsClear;
      C.TextOut(ARect.Left + 4, ARect.Top + (ARect.Bottom - ARect.Top - C.TextHeight('W')) div 2,
        UpperCase(FPoCodes[P]));
      C.Brush.Style := bsSolid;
    end;
  end;
end;

 procedure TmainForm.TaalChange(Sender: TObject);
 var
   NieuweTaalChat: chatgridpcodeSmall.TLanguage;
   NieuweTaalPropGrid: AdvancedPropertyGridComponent.TLanguage;
   NieuweTaalStat: TStatTaal;
 begin
   // Extra taal (lang\<code>.po): Logic werkt dan intern in het Engels en
   // uLangPo vertaalt de Engelse teksten
   chatgridpcodeSmall.LangTrHook := @PoTr;
   if (Taal.ItemIndex > 3) and Assigned(FPoCodes) and (Taal.ItemIndex - 4 < FPoCodes.Count) then
   begin
     if not PoLoad(FPoCodes[Taal.ItemIndex - 4]) then
       Taal.ItemIndex := 1;
   end
   else
     PoUnload;

   // Converteer ComboBox selectie naar `TLanguage`
   case TaalIndex of
     0: NieuweTaalChat := chatgridpcodeSmall.lgDutch;
     1: NieuweTaalChat := chatgridpcodeSmall.lgEnglish;
     2: NieuweTaalChat := chatgridpcodeSmall.lgFrench;
     3: NieuweTaalChat := chatgridpcodeSmall.lgGerman;
   else
     NieuweTaalChat := chatgridpcodeSmall.lgDutch;
   end;

   // Zet de taal van Grid (WCIMGCBO.TLanguage)
   Grid.Language := NieuweTaalChat;

   // Wijs InfoTextHolder toe
   If fr_Settingsbestaat then
   Begin
     case NieuweTaalChat of
       chatgridpcodeSmall.lgDutch:
         begin
           SettingsFrame.PropB2.InfoTextHolder   := SettingsFrame.InfoTextHolder_NL;
           SettingsFrame.PropB22.InfoTextHolder  := SettingsFrame.InfoTextHolder_NL;
           SettingsFrame.PropB222.InfoTextHolder := SettingsFrame.InfoTextHolder_NL;
         end;
       chatgridpcodeSmall.lgEnglish:
         begin
           SettingsFrame.PropB2.InfoTextHolder   := SettingsFrame.InfoTextHolder_EN;
           SettingsFrame.PropB22.InfoTextHolder  := SettingsFrame.InfoTextHolder_EN;
           SettingsFrame.PropB222.InfoTextHolder := SettingsFrame.InfoTextHolder_EN;
         end;
       chatgridpcodeSmall.lgFrench:
         begin
           SettingsFrame.PropB2.InfoTextHolder   := SettingsFrame.InfoTextHolder_FR;
           SettingsFrame.PropB22.InfoTextHolder  := SettingsFrame.InfoTextHolder_FR;
           SettingsFrame.PropB222.InfoTextHolder := SettingsFrame.InfoTextHolder_FR;
         end;
       chatgridpcodeSmall.lgGerman:
         begin
           SettingsFrame.PropB2.InfoTextHolder   := SettingsFrame.InfoTextHolder_DU;
           SettingsFrame.PropB22.InfoTextHolder  := SettingsFrame.InfoTextHolder_DU;
           SettingsFrame.PropB222.InfoTextHolder := SettingsFrame.InfoTextHolder_DU;
         end;
     end;
   end;

   // Zet de taal van Box (TStatTaal)
   case NieuweTaalChat of
     chatgridpcodeSmall.lgDutch:   NieuweTaalStat := stDutch;
     chatgridpcodeSmall.lgEnglish: NieuweTaalStat := stEnglish;
     chatgridpcodeSmall.lgFrench:  NieuweTaalStat := stFrench;
     chatgridpcodeSmall.lgGerman:  NieuweTaalStat := stGerman;
   end;

   Box.SetBoxTaal(NieuweTaalStat);
   Box.ZetTaal;
     //  Box.RefreshStatusBarLanguage;
     Box.ApplyLanguageToGridChildren(NieuweTaalStat, Grid);
   // Converteer naar `TAdvancedPropertyGrid.TLanguage`
   NieuweTaalPropGrid := ConvertTLanguage(NieuweTaalChat);

   If fr_Settingsbestaat then
   Begin
     SettingsFrame.PropB2.SetLanguage(NieuweTaalPropGrid);
     SettingsFrame.PropB22.SetLanguage(NieuweTaalPropGrid);
     SettingsFrame.PropB222.SetLanguage(NieuweTaalPropGrid);
     // Engels en een extra taal zijn voor het rooster allebei lgEnglish: dan
     // vult SetLanguage de lijst niet opnieuw, en blijven de oude waarden
     // (bv. de hints) staan
     SettingsFrame.PropB2.UpdateHeaders;
     SettingsFrame.PropB22.UpdateHeaders;
     SettingsFrame.PropB222.UpdateHeaders;
     SettingsFrame.PropB2.PopulateGridWithProperties;
     SettingsFrame.PropB22.PopulateGridWithProperties;
     SettingsFrame.PropB222.PopulateGridWithProperties;

     if Assigned(SettingsFrame.PropB2) then SettingsFrame.PropB2.UpdateLanguageSelection(Taal.Items[TaalIndex]);
     if Assigned(SettingsFrame.PropB22) then SettingsFrame.PropB22.UpdateLanguageSelection(Taal.Items[TaalIndex]);
     if Assigned(SettingsFrame.PropB222) then SettingsFrame.PropB222.UpdateLanguageSelection(Taal.Items[TaalIndex]);
     SyncPropGridLanguageCombos;

     SettingsFrame.Note.Pages[0].Caption := TranslateTab('Algemeen', NieuweTaalChat);
     SettingsFrame.Note.Pages[1].Caption := TranslateTab('SchakelElementen', NieuweTaalChat);
     SettingsFrame.Note.Pages[2].Caption := TranslateTab('Hints', NieuweTaalChat);
   end;

   // ... rest van je hints/captions:
  case NieuweTaalChat of
  chatgridpcodeSmall.lgDutch:
  begin
    Caption := 'Logisch Schakelen';
    Taal.Hint:='Kies taal...';
    BCapture2.Hint  := 'Schermkopie van paneel op het klembord...';
    btGrid.Hint    := 'Raster Ja/Nee'+ #13#10 +'Ga naar instellingen voor extra mogelijkheden...';
    btGridguidelines.Hint:= 'Richtlijnen op raster Ja/Nee...';
    btGridkaders.hint := 'Teken kader op raster...';
    btGridPanelTitel.hint:= 'Titel van paneel wijzigen...';
    btStatusBalk.Hint := 'Balk Invoer / Verwerken / Uitvoer Ja/Nee';
    if Assigned(FcbSymbolen) then FcbSymbolen.Hint := 'Schemasymbolen: IEC (Europees) of ANSI (Amerikaans)';
    BSettings2.Hint := 'Instellingen openen';
    btClose1.Hint   := 'Programma afsluiten';
    btInfo2.Hint    := 'Over Logic...';
    brInfo1.Hint    := 'Help openen (F1)';
    btOpenPaneel1.Hint:='Open bewaard paneel...';
    btnSavePanel1.hint:= 'Bewaar paneel...';
    LGPanels1.Hint:='Klik hier voor paneel keuze...';
    btClearConnectors.Hint:= 'Verwijder verbindingen...';
    btDelCurObject.Hint:= 'Verwijder geselecteerd object...';
    btSimulate.Hint:='Start simulatie';

  end;

  chatgridpcodeSmall.lgEnglish:
  begin
    Caption := 'Logic Circuits';
    Taal.Hint:='Choose language...';
    BCapture2.Hint  := 'Copy the panel to the clipboard...';

    btGrid.Hint    := 'Grid Yes/No'+ #13#10 +'Go to open settings for additional options...';
    btGridguidelines.Hint:= 'Guidelines on grid YES/NO...';
    btGridkaders.hint := 'Draw frame on grid...';
    btGridPanelTitel.hint:= 'Change panel title...';
    btStatusBalk.Hint := 'Bar Input / Processing / Output on/off';
    if Assigned(FcbSymbolen) then FcbSymbolen.Hint := 'Schematic symbols: IEC (European) or ANSI (American)';

    BSettings2.Hint := 'Open settings';
    btClose1.Hint   := 'Close application';
    btInfo2.Hint    := 'About Logic...';
    brInfo1.Hint    := 'Open help (F1)';
    btOpenPaneel1.Hint:='Open saved panel...';
    btnSavePanel1.hint:= 'Save panel...';
    LGPanels1.Hint:='Click here to select the panel...';
    btClearConnectors.Hint:= 'Remove connections...';
    btDelCurObject.Hint:= 'Delete selected object...';
    btSimulate.Hint:='Start simulation';
  end;

  chatgridpcodeSmall.lgFrench:
  begin
    Caption := 'Circuits logiques';
    Taal.Hint:='Choisissez la langue...';
    BCapture2.Hint  := 'Copiez le panneau dans le presse-papiers...';

    btGrid.Hint    := 'Grille Oui/Non'+ #13#10 +'Accéder aux paramètres pour plus options...';
    btGridguidelines.Hint:= 'Lignes directrices sur la grille OUI/NON...';
    btGridkaders.hint := 'Tracer un cadre sur la grille...';
    btGridPanelTitel.hint:= 'Changer le titre du panneau...';
    btStatusBalk.Hint := 'Barre Entrée / Traitement / Sortie oui/non';
    if Assigned(FcbSymbolen) then FcbSymbolen.Hint := 'Symboles de schéma : IEC (européen) ou ANSI (américain)';

    BSettings2.Hint := 'Ouvrir les paramètres';
    btClose1.Hint   := 'Fermer l''application';
    btInfo2.Hint    := 'À propos de Logic...';
    brInfo1.Hint    := 'Ouvrir l''aide (F1)';
    btOpenPaneel1.Hint:='Ouvrir le panneau enregistré...';
    btnSavePanel1.hint:= 'Enregistrer le panneau...';
    LGPanels1.Hint:='Cliquez ici pour sélectionner le panneau...';
    btClearConnectors.Hint:= 'Supprimer les connexions...';
    btDelCurObject.Hint:= 'Supprimer l''objet sélectionné...';
    btSimulate.Hint:='Démarrer la simulation';
  end;

  chatgridpcodeSmall.lgGerman:
  begin
    Caption := 'Logische Schaltungen';
    Taal.Hint:='Sprache wählen...';
    BCapture2.Hint  := 'Kopieren Sie das Bedienfeld in die Zwischenablage...';

    btGrid.Hint    := 'Raster Ja/Nein'+ #13#10 +'Gehen Sie zu den Einstellungen, um weitere Optionen zu erhalten...';
    btGridguidelines.Hint:= 'Richtlinien zum Raster JA/NEIN...';
    btGridkaders.hint := 'Zeichne einen Rahmen auf das Raster...';
    btGridPanelTitel.hint:= 'Paneltitel ändern...';
    btStatusBalk.Hint := 'Leiste Eingabe / Verarbeitung / Ausgabe ein/aus';
    if Assigned(FcbSymbolen) then FcbSymbolen.Hint := 'Schaltzeichen: IEC (europäisch) oder ANSI (amerikanisch)';

    BSettings2.Hint := 'Einstellungen öffnen...';
    btClose1.Hint   := 'Anwendung schließen...';
    btInfo2.Hint    := 'Über Logic...';
    brInfo1.Hint    := 'Hilfe öffnen (F1)';
    btOpenPaneel1.Hint:='Gespeichertes Panel öffnen...';
    btnSavePanel1.hint:= 'Panel speichern...';
    LGPanels1.Hint:='Klicken Sie hier, um das Bedienfeld auszuwählen...';
    btClearConnectors.Hint:= 'Verbindungen entfernen...';
    btDelCurObject.Hint:= 'Ausgewähltes Objekt löschen...';
    btSimulate.Hint:='Simulation starten';
  end;
end;

  if Assigned(AppHelpManager) then
  AppHelpManager.BTaal := LangToBTaal(Grid.Language);
  if Assigned(FGroup) then
    FGroup.BTaal := LangToBTaal(Grid.Language);
  UpdateUndoHints;

  // menu met de ingebouwde panelen, en de titel van het open ingebouwde paneel
  MBeslissen.Caption            := BuiltinPanelName(1);
  MTeller.Caption               := BuiltinPanelName(2);
  MGeheugenpaneel.Caption       := BuiltinPanelName(3);
  MNieuwStandaardpaneel.Caption := BuiltinPanelName(4);
  if Assigned(FMWelkom) then
    FMWelkom.Caption := MyTr(LogicRunTaal, 'Welkom en rondleiding...', 'Welcome and guided tour...',
      'Bienvenue et visite guidée...', 'Willkommen und Rundgang...');
  if Assigned(FMNiveau) then
  begin
    FMNiveau.Caption := MyTr(LogicRunTaal, 'Niveau', 'Level', 'Niveau', 'Stufe');
    FMNiveauItem[nvBasis].Caption := NiveauNaam(LogicRunTaal, nvBasis);
    FMNiveauItem[nvUitgebreid].Caption := NiveauNaam(LogicRunTaal, nvUitgebreid);
    FMNiveauItem[nvGevorderden].Caption := NiveauNaam(LogicRunTaal, nvGevorderden);
    FMNiveauItem[nvEigen].Caption := NiveauNaam(LogicRunTaal, nvEigen);
  end;
  if Assigned(FWelkom) and FWelkom.Visible then
    FWelkom.SetTaal(LogicRunTaal, Taal.ItemIndex);
  if Assigned(FRond) then
    FRond.SetTaal(LogicRunTaal);
  if FBuiltinPanel > 0 then
    ShowBuiltinPanelTitle(FBuiltinPanel);

   // statusbalk opnieuw (een extra taal kan hem vertaald hebben)
   if moduscurrent <> '' then
     StatusBar1.Panels.Items[2].Text := moduscurrent;
   // extra taal: de Engelse teksten op de vensters meteen vertalen
   PoTranslateScreen;
   // de venstertitel is nu weer de kale titel in de nieuwe taal: het niveau erachter
   FCaptionBasis := Caption;
   UpdateNiveauUI;
   SaveLanguageSetting;
 end;

// Naam van een ingebouwd paneel in de gekozen taal.
// 1 = beslissen, 2 = teller, 3 = geheugen, 4 = nieuw standaardpaneel
function TmainForm.BuiltinPanelName(AKind: Integer): string;
const
  Names: array[1..4, 0..3] of string = (
    ('Beslissingspaneel',     'Decision panel',     'Panneau de décision',      'Entscheidungspanel'),
    ('Tellerpaneel',          'Counter panel',      'Panneau compteur',         'Zählerpanel'),
    ('Geheugenpaneel',        'Memory panel',       'Panneau mémoire',          'Speicherpanel'),
    ('Nieuw standaardpaneel', 'New standard panel', 'Nouveau panneau standard', 'Neues Standardpanel'));
var
  L: Integer;
begin
  Result := '';
  if (AKind < 1) or (AKind > 4) then Exit;
  L := TaalIndex;
  if (L < 0) or (L > 3) then L := 0;
  Result := Names[AKind, L];
  if L = 1 then Result := PoTr(Result);   // of een extra taal (uLangPo)
end;

procedure TmainForm.ShowBuiltinPanelTitle(AKind: Integer);
begin
  FBuiltinPanel := AKind;
  SetPanelTitle(BuiltinPanelName(AKind));
end;

// ============================================================
// Waarschuwing bij niet-bewaarde wijzigingen
// ============================================================

// Titel zonder sterretje; het sterretje zet DirtyTimerTick erbij.
procedure TmainForm.SetPanelTitle(const ATitle: string);
begin
  FPanelTitleBase := ATitle;
  Grid.Titel := ''; Grid.Titel := ATitle;
  DirtyTimerTick(nil);
end;

procedure TmainForm.MarkPanelClean;
begin
  btStatusBalk.Down := Grid.ShowStatusBar;   // na laden: knop volgt het paneel
  FCleanSignature := Box.PanelSignature(Grid);
  DirtyTimerTick(nil);
end;

function TmainForm.PanelModified: Boolean;
begin
  Result := Box.PanelSignature(Grid) <> FCleanSignature;
end;

{ ---------------------------------------------------------------------------
  Ongedaan maken / opnieuw
  Na elke afgeronde wijziging (muis los, geen object meer aan de muis)
  bewaart UndoCheck een momentopname van het paneel. Ongedaan maken laadt de
  vorige momentopname, opnieuw de volgende. Alleen in de ontwerpmodus.
  --------------------------------------------------------------------------- }
const
  MaxUndo = 50;

// Volgorde van de regels doet er niet toe: bij de simulatie verandert
// BringToFront de volgorde van de objecten zonder dat er iets gewijzigd is.
function SortedPanelText(const S: string): string;
var
  L: TStringList;
begin
  L := TStringList.Create;
  try
    L.Text := S;
    L.Sort;
    Result := L.Text;
  finally
    L.Free;
  end;
end;

// Pijl in een halve cirkel; ARedo spiegelt hem (pijl naar rechts).
function MakeUndoGlyph(ARedo: Boolean): TBitmap;

  function X(AValue: Integer): Integer;
  begin
    if ARedo then Result := 15 - AValue else Result := AValue;
  end;

begin
  Result := TBitmap.Create;
  Result.SetSize(16, 16);
  Result.Canvas.Brush.Color := clFuchsia;
  Result.Canvas.FillRect(0, 0, 16, 16);
  Result.Canvas.Pen.Color := clNavy;
  Result.Canvas.Pen.Width := 2;
  // boog van onder via rechts en boven naar links (gespiegeld voor opnieuw)
  if ARedo then
    Result.Canvas.Arc(X(14), 3, X(3), 14, X(3), 8, X(8), 14)
  else
    Result.Canvas.Arc(3, 3, 14, 14, 8, 14, 3, 8);
  Result.Canvas.Pen.Width := 1;
  Result.Canvas.Brush.Color := clNavy;
  Result.Canvas.Polygon([Point(X(0), 7), Point(X(6), 7), Point(X(3), 11)]);
  Result.TransparentColor := clFuchsia;
  Result.Transparent := True;
end;

// Knop LogicRun: een lijstje (het programma) met een groene startpijl.
// tabelletje met 0 en 1: knop Waarheidstabel
function MakeWaarheidGlyph: TBitmap;
var
  i: Integer;
begin
  Result := TBitmap.Create;
  Result.SetSize(16, 16);
  Result.Canvas.Brush.Color := clFuchsia;
  Result.Canvas.FillRect(0, 0, 16, 16);
  Result.Canvas.Brush.Color := $00F5E6D8;   // ingangen lichtblauw
  Result.Canvas.FillRect(1, 1, 10, 15);
  Result.Canvas.Brush.Color := $0090EE90;   // uitgang groen
  Result.Canvas.FillRect(10, 1, 15, 15);
  Result.Canvas.Pen.Color := clNavy;
  Result.Canvas.Brush.Style := bsClear;
  Result.Canvas.Rectangle(0, 0, 16, 16);
  for i := 1 to 2 do
  begin
    Result.Canvas.MoveTo(1, i * 5);
    Result.Canvas.LineTo(15, i * 5);
  end;
  Result.Canvas.MoveTo(5, 1);  Result.Canvas.LineTo(5, 15);
  Result.Canvas.Pen.Width := 2;
  Result.Canvas.MoveTo(10, 1); Result.Canvas.LineTo(10, 15);
  Result.Canvas.Pen.Width := 1;
  Result.TransparentColor := clFuchsia;
  Result.Transparent := True;
end;

// twee blokgolven boven elkaar: knop Tijddiagram
function MakeTijdGlyph: TBitmap;
begin
  Result := TBitmap.Create;
  Result.SetSize(16, 16);
  Result.Canvas.Brush.Color := clWhite;
  Result.Canvas.FillRect(0, 0, 16, 16);
  Result.Canvas.Pen.Color := clNavy;
  Result.Canvas.Rectangle(0, 0, 16, 16);
  Result.Canvas.Pen.Color := clBlue;
  Result.Canvas.MoveTo(2, 7); Result.Canvas.LineTo(5, 7); Result.Canvas.LineTo(5, 3);
  Result.Canvas.LineTo(9, 3); Result.Canvas.LineTo(9, 7); Result.Canvas.LineTo(14, 7);
  Result.Canvas.Pen.Color := clGreen;
  Result.Canvas.MoveTo(2, 13); Result.Canvas.LineTo(7, 13); Result.Canvas.LineTo(7, 9);
  Result.Canvas.LineTo(11, 9); Result.Canvas.LineTo(11, 13); Result.Canvas.LineTo(14, 13);
end;

// vergrootglas: een ronde lens met een handvat
function MakeLoepGlyph: TBitmap;
begin
  Result := TBitmap.Create;
  Result.SetSize(16, 16);
  Result.Canvas.Brush.Color := clFuchsia;
  Result.Canvas.FillRect(0, 0, 16, 16);
  Result.Canvas.Brush.Color := RGBToColor(220, 238, 255);
  Result.Canvas.Pen.Color := clNavy;
  Result.Canvas.Pen.Width := 2;
  Result.Canvas.Ellipse(1, 1, 11, 11);
  Result.Canvas.Pen.Width := 3;
  Result.Canvas.MoveTo(10, 10); Result.Canvas.LineTo(15, 15);
  // de roze achtergrond doorzichtig, ook in de bovenste balk
  Result.TransparentColor := clFuchsia;
  Result.TransparentMode := tmFixed;
  Result.Transparent := True;
end;

// blad met een groen vinkje
function MakeOefGlyph: TBitmap;
begin
  Result := TBitmap.Create;
  Result.SetSize(16, 16);
  Result.Canvas.Brush.Color := clFuchsia;
  Result.Canvas.FillRect(0, 0, 16, 16);
  Result.Canvas.Brush.Color := clWhite;
  Result.Canvas.Pen.Color := clNavy;
  Result.Canvas.Rectangle(1, 0, 13, 16);
  Result.Canvas.Pen.Color := clGray;
  Result.Canvas.MoveTo(3, 3); Result.Canvas.LineTo(11, 3);
  Result.Canvas.MoveTo(3, 6); Result.Canvas.LineTo(9, 6);
  Result.Canvas.Pen.Color := clGreen;
  Result.Canvas.Pen.Width := 2;
  Result.Canvas.MoveTo(5, 11); Result.Canvas.LineTo(8, 14); Result.Canvas.LineTo(15, 6);
  Result.Canvas.Pen.Width := 1;
  Result.TransparentColor := clFuchsia;
  Result.Transparent := True;
end;

function MakeLogicRunGlyph: TBitmap;
var
  i: Integer;
begin
  Result := TBitmap.Create;
  Result.SetSize(16, 16);
  Result.Canvas.Brush.Color := clFuchsia;
  Result.Canvas.FillRect(0, 0, 16, 16);
  Result.Canvas.Pen.Color := clNavy;
  Result.Canvas.Pen.Width := 2;
  for i := 0 to 2 do
  begin
    Result.Canvas.MoveTo(1, 3 + i * 5);
    Result.Canvas.LineTo(8, 3 + i * 5);
  end;
  Result.Canvas.Pen.Width := 1;
  Result.Canvas.Pen.Color := clGreen;
  Result.Canvas.Brush.Color := clLime;
  Result.Canvas.Polygon([Point(10, 3), Point(15, 8), Point(10, 13)]);
  Result.TransparentColor := clFuchsia;
  Result.Transparent := True;
end;

procedure TmainForm.CreateUndoButtons;
var
  i, OldRight: Integer;
  G: TBitmap;
  Mi: TMenuItem;

  function MakeButton(ALeft: Integer; ARedo: Boolean; AClick: TNotifyEvent): TSpeedButton;
  var
    G: TBitmap;
  begin
    Result := TSpeedButton.Create(Self);
    Result.Parent := Panel2;
    Result.SetBounds(ALeft, 2, 26, 22);
    Result.Flat := True;
    Result.ShowHint := True;
    Result.ParentShowHint := False;
    G := MakeUndoGlyph(ARedo);
    try
      Result.Glyph := G;
    finally
      G.Free;
    end;
    Result.OnClick := AClick;
    // F1 boven de knop: help bij de knop (zie TAppHelpManager.HelpPageForKeyword)
    Result.OnMouseEnter := @btSimulateMouseEnter;
    if ARedo then
      Result.HelpKeyword := 'opnieuw'
    else
      Result.HelpKeyword := 'ongedaan';
  end;

begin
  FUndoList := TStringList.Create;
  FKlembord := TStringList.Create;
  FRedoList := TStringList.Create;
  FUndoKill := -1;   // de eerste UndoCheck begint met lege lijsten
  // rechts van de knop Instellingen in de werkbalk; de knoppen die rechts
  // van de bewerkbalk op een vaste plaats staan (Bewaren, Openen, ...)
  // schuiven evenveel mee, anders liggen ze onder de nieuwe knoppen
  OldRight := Panel2.Left + Panel2.Width;
  Panel2.Width := Panel2.Width + 168;
  for i := 0 to Panel2.Parent.ControlCount - 1 do
    with Panel2.Parent.Controls[i] do
      if (Align = alNone) and (Left >= OldRight) then
        Left := Left + 168;
  btUndo := MakeButton(BSettings2.Left + BSettings2.Width + 2, False, @btUndoClick);
  btRedo := MakeButton(btUndo.Left + btUndo.Width + 2, True, @btRedoClick);
  // LogicRun (programmeermodule) rechts daarvan
  btLogicRun := TSpeedButton.Create(Self);
  btLogicRun.Parent := Panel2;
  btLogicRun.SetBounds(btRedo.Left + btRedo.Width + 2, 2, 26, 22);
  btLogicRun.Flat := True;
  btLogicRun.ShowHint := True;
  btLogicRun.ParentShowHint := False;
  G := MakeLogicRunGlyph;
  try
    btLogicRun.Glyph := G;
  finally
    G.Free;
  end;
  btLogicRun.OnClick := @btLogicRunClick;
  btLogicRun.OnMouseEnter := @btSimulateMouseEnter;
  btLogicRun.HelpKeyword := 'logicrun';
  // waarheidstabel rechts van LogicRun (vaste plaats, ook als LogicRun
  // verborgen is)
  btWaarheid := TSpeedButton.Create(Self);
  btWaarheid.Parent := Panel2;
  btWaarheid.SetBounds(btLogicRun.Left + btLogicRun.Width + 2, 2, 26, 22);
  btWaarheid.Flat := True;
  btWaarheid.ShowHint := True;
  btWaarheid.ParentShowHint := False;
  G := MakeWaarheidGlyph;
  try
    btWaarheid.Glyph := G;
  finally
    G.Free;
  end;
  btWaarheid.OnClick := @btWaarheidClick;
  btWaarheid.OnMouseEnter := @btSimulateMouseEnter;
  btWaarheid.HelpKeyword := 'waarheidstabel';
  // tijddiagram rechts van de waarheidstabel
  btTijd := TSpeedButton.Create(Self);
  btTijd.Parent := Panel2;
  btTijd.SetBounds(btWaarheid.Left + btWaarheid.Width + 2, 2, 26, 22);
  btTijd.Flat := True;
  btTijd.ShowHint := True;
  btTijd.ParentShowHint := False;
  G := MakeTijdGlyph;
  try
    btTijd.Glyph := G;
  finally
    G.Free;
  end;
  btTijd.OnClick := @btTijdClick;
  btTijd.OnMouseEnter := @btSimulateMouseEnter;
  btTijd.HelpKeyword := 'tijddiagram';
  // oefening rechts van het tijddiagram
  btOefening := TSpeedButton.Create(Self);
  btOefening.Parent := Panel2;
  btOefening.SetBounds(btTijd.Left + btTijd.Width + 2, 2, 26, 22);
  btOefening.Flat := True;
  btOefening.ShowHint := True;
  btOefening.ParentShowHint := False;
  G := MakeOefGlyph;
  try
    btOefening.Glyph := G;
  finally
    G.Free;
  end;
  btOefening.OnClick := @btOefeningClick;
  btOefening.OnMouseEnter := @btSimulateMouseEnter;
  btOefening.HelpKeyword := 'oefeningen';
  // loep in de bovenste balk, links van Help: die balk blijft ook tijdens
  // de simulatie zichtbaar (de werkbalk Panel2 niet)
  btLoep := TSpeedButton.Create(Self);
  btLoep.Parent := TitelBar2;
  btLoep.SetBounds(0, 1, 26, 22);
  btLoep.Anchors := [akTop, akRight];
  btLoep.AnchorSideRight.Control := brInfo1;
  btLoep.AnchorSideRight.Side := asrLeft;
  btLoep.BorderSpacing.Right := 4;
  btLoep.Flat := True;
  btLoep.ShowHint := True;
  btLoep.ParentShowHint := False;
  btLoep.GroupIndex := 77;
  btLoep.AllowAllUp := True;
  G := MakeLoepGlyph;
  try
    btLoep.Glyph := G;
  finally
    G.Free;
  end;
  btLoep.OnClick := @btLoepClick;
  btLoep.OnMouseEnter := @btSimulateMouseEnter;
  btLoep.HelpKeyword := 'loep';
  // Arduino-board links van de loep (ook tijdens de simulatie bereikbaar)
  btBoard := TSpeedButton.Create(Self);
  btBoard.Parent := TitelBar2;
  btBoard.SetBounds(0, 1, 26, 22);
  btBoard.Anchors := [akTop, akRight];
  btBoard.AnchorSideRight.Control := btLoep;
  btBoard.AnchorSideRight.Side := asrLeft;
  btBoard.BorderSpacing.Right := 2;
  btBoard.Flat := True;
  btBoard.ShowHint := True;
  btBoard.ParentShowHint := False;
  G := MaakBoardGlyph;
  try
    btBoard.Glyph := G;
  finally
    G.Free;
  end;
  btBoard.OnClick := @btBoardClick;
  btBoard.OnMouseEnter := @btSimulateMouseEnter;
  btBoard.HelpKeyword := 'board';
  // indicator van de Velleman K8055, tussen het Arduino-board en de loep;
  // alleen zichtbaar als er K8055-onderdelen op het paneel staan
  lbK8055 := TLabel.Create(Self);
  lbK8055.Parent := TitelBar2;
  lbK8055.AutoSize := True;
  lbK8055.Top := 5;
  lbK8055.Anchors := [akTop, akRight];
  lbK8055.AnchorSideRight.Control := btLoep;
  lbK8055.AnchorSideRight.Side := asrLeft;
  lbK8055.BorderSpacing.Right := 4;
  lbK8055.Font.Style := [fsBold];
  lbK8055.Transparent := False;
  lbK8055.ShowHint := True;
  lbK8055.ParentShowHint := False;
  lbK8055.Cursor := crHandPoint;
  lbK8055.Caption := ' K8055 ';
  lbK8055.Visible := False;
  lbK8055.OnClick := @lbK8055Click;

  // Arduino-indicator, links van het Arduino-knopje (zoals bij de K8055)
  lbBoard := TLabel.Create(Self);
  lbBoard.Parent := TitelBar2;
  lbBoard.AutoSize := True;
  lbBoard.Top := 5;
  lbBoard.Anchors := [akTop, akRight];
  lbBoard.AnchorSideRight.Control := btBoard;
  lbBoard.AnchorSideRight.Side := asrLeft;
  lbBoard.BorderSpacing.Right := 2;
  lbBoard.Font.Style := [fsBold];
  lbBoard.Transparent := False;
  lbBoard.ShowHint := True;
  lbBoard.ParentShowHint := False;
  lbBoard.Cursor := crHandPoint;
  lbBoard.Caption := ' Arduino ';
  lbBoard.Visible := False;
  lbBoard.OnClick := @lbBoardClick;
  tmBoardInd := TTimer.Create(Self);
  tmBoardInd.Interval := 2000;
  tmBoardInd.OnTimer := @BoardIndicator;
  tmBoardInd.Enabled := True;
  FpmLoep := TPopupMenu.Create(Self);
  FpmLoep.OnPopup := @LoepMenuPopup;
  for i := 0 to 2 do
  begin
    Mi := TMenuItem.Create(FpmLoep);
    case i of
      0: begin Mi.Caption := '1,5 x'; Mi.Tag := 150; end;
      1: begin Mi.Caption := '2 x'; Mi.Tag := 200; end;
    else
      begin Mi.Caption := '3 x'; Mi.Tag := 300; end;
    end;
    Mi.RadioItem := True;
    Mi.OnClick := @LoepZoomClick;
    FpmLoep.Items.Add(Mi);
  end;
  btLoep.PopupMenu := FpmLoep;
  // Instellingen > Algemeen: knop LogicRun en balkknoppen Persoon en Wagentje aan/uit
  btLogicRun.Visible := Grid.KLogicRun;
  Box.KPersoon := Grid.KLogicRun;
  Box.KWagen := Grid.KLogicRun;
  Box.KMuziek := Grid.KLogicRun;
  Box.KVerkeer := Grid.KLogicRun;
  Grid.OnKLogicRunChange := @GridKLogicRunChange;
  // Instellingen > Algemeen: balk Invoer / Verwerken / Uitvoer standaard aan/uit
  Grid.OnKStatusBalkChange := @GridKStatusBalkChange;
  btStatusBalk.Down := Grid.ShowStatusBar;
  UpdateUndoHints;
  UpdateUndoButtons;
end;

procedure TmainForm.UpdateUndoHints;
begin
  if not Assigned(btUndo) then Exit;
  case Grid.Language of
    chatgridpcodeSmall.lgEnglish:
      begin
        btUndo.Hint := 'Undo (Ctrl+Z)';
        btRedo.Hint := 'Redo (Ctrl+Y)';
      end;
    chatgridpcodeSmall.lgFrench:
      begin
        btUndo.Hint := 'Annuler (Ctrl+Z)';
        btRedo.Hint := 'Rétablir (Ctrl+Y)';
      end;
    chatgridpcodeSmall.lgGerman:
      begin
        btUndo.Hint := 'Rückgängig (Strg+Z)';
        btRedo.Hint := 'Wiederholen (Strg+Y)';
      end;
  else
    btUndo.Hint := 'Ongedaan maken (Ctrl+Z)';
    btRedo.Hint := 'Opnieuw (Ctrl+Y)';
  end;
  if Assigned(btLogicRun) then
    case Grid.Language of
      chatgridpcodeSmall.lgEnglish: btLogicRun.Hint := 'LogicRun: program in steps';
      chatgridpcodeSmall.lgFrench:  btLogicRun.Hint := 'LogicRun : programme par pas';
      chatgridpcodeSmall.lgGerman:  btLogicRun.Hint := 'LogicRun: Programm in Schritten';
    else
      btLogicRun.Hint := 'LogicRun: programma in stappen';
    end;
  if Assigned(btWaarheid) then
    case Grid.Language of
      chatgridpcodeSmall.lgEnglish: btWaarheid.Hint := PoTr('Truth table of the panel');
      chatgridpcodeSmall.lgFrench:  btWaarheid.Hint := 'Table de vérité du panneau';
      chatgridpcodeSmall.lgGerman:  btWaarheid.Hint := 'Wahrheitstabelle des Panels';
    else
      btWaarheid.Hint := 'Waarheidstabel van het paneel';
    end;
  if Assigned(btOefening) then
    case Grid.Language of
      chatgridpcodeSmall.lgEnglish: btOefening.Hint := PoTr('Exercise: assignment and check');
      chatgridpcodeSmall.lgFrench:  btOefening.Hint := 'Exercice : consigne et vérification';
      chatgridpcodeSmall.lgGerman:  btOefening.Hint := 'Übung: Aufgabe und Prüfung';
    else
      btOefening.Hint := 'Oefening: opdracht en controle';
    end;
  if Assigned(FOefForm) then
    FOefForm.SetTaal(LogicRunTaal);
  if Assigned(btTijd) then
    case Grid.Language of
      chatgridpcodeSmall.lgEnglish: btTijd.Hint := PoTr('Timing diagram of the panel');
      chatgridpcodeSmall.lgFrench:  btTijd.Hint := 'Chronogramme du panneau';
      chatgridpcodeSmall.lgGerman:  btTijd.Hint := 'Zeitdiagramm des Panels';
    else
      btTijd.Hint := 'Tijddiagram van het paneel';
    end;
  if Assigned(btLoep) then
    case Grid.Language of
      chatgridpcodeSmall.lgEnglish: btLoep.Hint := PoTr('Magnifier (F7): enlarges the panel around the mouse. Right-click: 1.5x, 2x or 3x');
      chatgridpcodeSmall.lgFrench:  btLoep.Hint := 'Loupe (F7) : agrandit le panneau autour de la souris. Clic droit : 1,5x, 2x ou 3x';
      chatgridpcodeSmall.lgGerman:  btLoep.Hint := 'Lupe (F7): vergrößert das Panel um die Maus. Rechtsklick: 1,5x, 2x oder 3x';
    else
      btLoep.Hint := 'Loep (F7): vergroot het paneel rond de muis. Rechtsklik: 1,5x, 2x of 3x';
    end;
  if Assigned(btBoard) then
    case Grid.Language of
      chatgridpcodeSmall.lgEnglish: btBoard.Hint := PoTr('Arduino board: connect a real board through USB');
      chatgridpcodeSmall.lgFrench:  btBoard.Hint := 'Carte Arduino : connecter une vraie carte par USB';
      chatgridpcodeSmall.lgGerman:  btBoard.Hint := 'Arduino-Board: ein echtes Board über USB verbinden';
    else
      btBoard.Hint := 'Arduino-board: een echt board verbinden via USB';
    end;
  K8055Status(nil);
  if Assigned(FBoardForm) then
    FBoardForm.SetTaal(LogicRunTaal);
  if Assigned(FWaarheidForm) then
    FWaarheidForm.SetTaal(LogicRunTaal);
  if Assigned(FTijdForm) then
    FTijdForm.SetTaal(LogicRunTaal);
  if Assigned(FLogicRunForm) then
    FLogicRunForm.SetTaal(LogicRunTaal);
end;

// taal voor het LogicRun-venster (zoals BTaal van de onderdelen)
function TmainForm.LogicRunTaal: string;
begin
  case Grid.Language of
    chatgridpcodeSmall.lgEnglish: Result := 'ENG';
    chatgridpcodeSmall.lgFrench:  Result := 'FR';
    chatgridpcodeSmall.lgGerman:  Result := 'DU';
  else
    Result := 'NL';
  end;
end;

// LogicRun-venster tonen (knop in de werkbalk, dubbelklik of rechtsklikmenu
// van het blok); het venster wordt één keer gemaakt en daarna hergebruikt
procedure TmainForm.LogicRunEdit(Sender: TObject);
var
  L: Integer;
begin
  if FLogicRunForm = nil then
  begin
    FLogicRunForm := TLogicRunForm.CreateFor(Self, Grid, Box);
    FLogicRunForm.SetTaal(LogicRunTaal);
    // naast het hoofdvenster, zolang het op het scherm past
    L := Left + Width;
    if L + FLogicRunForm.Width > Screen.WorkAreaRect.Right then
      L := Screen.WorkAreaRect.Right - FLogicRunForm.Width;
    FLogicRunForm.SetBounds(L, Top, FLogicRunForm.Width, FLogicRunForm.Height);
  end;
  FLogicRunForm.Show;
  FLogicRunForm.BringToFront;
end;

procedure TmainForm.btLogicRunClick(Sender: TObject);
begin
  LogicRunEdit(nil);
end;

// Waarheidstabel: venster naast het hoofdvenster, telkens opnieuw berekend
procedure TmainForm.btWaarheidClick(Sender: TObject);
var
  L: Integer;
begin
  if FWaarheidForm = nil then
  begin
    FWaarheidForm := TWaarheidForm.CreateFor(Self, Grid, Box);
    FWaarheidForm.SetTaal(LogicRunTaal);
  end;
  FWaarheidForm.Bereken;
  L := Left + Width;
  if L + FWaarheidForm.Width > Screen.WorkAreaRect.Right then
    L := Screen.WorkAreaRect.Right - FWaarheidForm.Width;
  if not FWaarheidForm.Visible then
    FWaarheidForm.SetBounds(L, Top, FWaarheidForm.Width, FWaarheidForm.Height);
  FWaarheidForm.Show;
  FWaarheidForm.BringToFront;
end;

// Oefening: venster met de opdracht en de knop Controleer, rechts naast het
// hoofdvenster
procedure TmainForm.ToonOefening;
var
  L: Integer;
begin
  if not IsOefening(Box) then
  begin
    if Assigned(FOefForm) then FOefForm.Toon;   // verbergt het venster
    Exit;
  end;
  if FOefForm = nil then
  begin
    FOefForm := TOefForm.CreateFor(Self, Box);
    FOefForm.SetTaal(LogicRunTaal);
  end;
  if not FOefForm.Visible then
  begin
    L := Left + Width;
    if L + FOefForm.Width > Screen.WorkAreaRect.Right then
      L := Screen.WorkAreaRect.Right - FOefForm.Width;
    FOefForm.SetBounds(L, Top + 40, FOefForm.Width, FOefForm.Height);
  end;
  FOefForm.Toon;
end;

procedure TmainForm.btOefeningClick(Sender: TObject);
begin
  if IsOefening(Box) then
    ToonOefening
  else
    case Grid.Language of
      chatgridpcodeSmall.lgEnglish: ShowMessage(PoTr('This panel is not an exercise. Open an exercise from the help (Exercises).'));
      chatgridpcodeSmall.lgFrench:  ShowMessage('Ce panneau n''est pas un exercice. Ouvrez un exercice depuis l''aide (Exercices).');
      chatgridpcodeSmall.lgGerman:  ShowMessage('Dieses Panel ist keine Übung. Öffnen Sie eine Übung aus der Hilfe (Übungen).');
    else
      ShowMessage('Dit paneel is geen oefening. Open een oefening vanuit de help (Oefeningen).');
    end;
end;

// Tijddiagram: venster onder de waarheidstabel, rechts naast het hoofdvenster
// Loep: een venster naast de muis dat het paneel vergroot toont (uloep)
procedure TmainForm.ZetLoep(AAan: Boolean);
begin
  if AAan then
  begin
    if FLoep = nil then
      FLoep := TLoep.Create(Self, Grid);
    FLoep.Start;
  end
  else if Assigned(FLoep) then
    FLoep.Stop;
  if Assigned(btLoep) then
    btLoep.Down := AAan;
end;

procedure TmainForm.btLoepClick(Sender: TObject);
begin
  ZetLoep(btLoep.Down);
end;

procedure TmainForm.LoepZoomClick(Sender: TObject);
begin
  if FLoep = nil then
    FLoep := TLoep.Create(Self, Grid);
  FLoep.Zoom := TMenuItem(Sender).Tag;
  ZetLoep(True);
end;

procedure TmainForm.LoepMenuPopup(Sender: TObject);
var
  i, Z: Integer;
begin
  if Assigned(FLoep) then Z := FLoep.Zoom else Z := 150;
  for i := 0 to FpmLoep.Items.Count - 1 do
    FpmLoep.Items[i].Checked := FpmLoep.Items[i].Tag = Z;
end;

procedure TmainForm.btTijdClick(Sender: TObject);
var
  L, Tp: Integer;
begin
  if FTijdForm = nil then
  begin
    FTijdForm := TTijdForm.CreateFor(Self, Box);
    FTijdForm.SetTaal(LogicRunTaal);
  end;
  FTijdForm.Loopt := FRunMode;
  if not FTijdForm.Visible then
  begin
    L := Left + Width;
    if L + FTijdForm.Width > Screen.WorkAreaRect.Right then
      L := Screen.WorkAreaRect.Right - FTijdForm.Width;
    Tp := Top + Height - FTijdForm.Height;
    if Tp < Top then Tp := Top;
    FTijdForm.SetBounds(L, Tp, FTijdForm.Width, FTijdForm.Height);
  end;
  FTijdForm.Show;
  FTijdForm.BringToFront;
end;

// Instelling KLogicRun gewijzigd: knoppen tonen of verbergen. Een LogicRun-blok
// of persoon in een geopend paneel (zoals in les 12-16) blijft gewoon werken.
procedure TmainForm.GridKLogicRunChange(Sender: TObject);
begin
  if not Assigned(btLogicRun) then Exit;
  btLogicRun.Visible := Grid.KLogicRun;
  Box.KPersoon := Grid.KLogicRun;
  Box.KWagen := Grid.KLogicRun;
  Box.KMuziek := Grid.KLogicRun;
  Box.KVerkeer := Grid.KLogicRun;
  if (not Grid.KLogicRun) and Assigned(FLogicRunForm) then
    FLogicRunForm.Hide;
end;

// Instelling KStatusBalk gewijzigd: de balk van het open paneel is al mee
// aangepast (TjanGridS.SetKStatusBalk); de knop in de titelbalk volgt
procedure TmainForm.GridKStatusBalkChange(Sender: TObject);
begin
  if Assigned(btStatusBalk) then
    btStatusBalk.Down := Grid.ShowStatusBar;
end;

procedure TmainForm.UpdateUndoButtons;
begin
  if not Assigned(btUndo) then Exit;
  btUndo.Enabled := (not FRunMode) and (FUndoList.Count > 0);
  btRedo.Enabled := (not FRunMode) and (FRedoList.Count > 0);
end;

procedure TmainForm.UndoReset;
begin
  FUndoList.Clear;
  FRedoList.Clear;
  FUndoCur := Box.PanelText(Grid);
  FUndoCurSorted := SortedPanelText(FUndoCur);
  FUndoKill := Box.KillCount;
  UpdateUndoButtons;
end;

procedure TmainForm.UndoCheck;
var
  S, Sorted: string;
begin
  if not Assigned(FUndoList) or not Assigned(Box) or not Assigned(Grid) then Exit;
  // tijdens de simulatie, met een object aan de muis of met de muisknop
  // ingedrukt (slepen) is een wijziging nog niet af
  if FRunMode or Box.NewObject or (GetKeyState(VK_LBUTTON) < 0) then
  begin
    UpdateUndoButtons;
    Exit;
  end;
  // ander paneel geladen of nieuw paneel: opnieuw beginnen
  if Box.KillCount <> FUndoKill then
  begin
    UndoReset;
    Exit;
  end;
  S := Box.PanelText(Grid);
  if S = FUndoCur then
  begin
    UpdateUndoButtons;
    Exit;
  end;
  Sorted := SortedPanelText(S);
  if Sorted <> FUndoCurSorted then
  begin
    FUndoList.Add(FUndoCur);
    while FUndoList.Count > MaxUndo do
      FUndoList.Delete(0);
    FRedoList.Clear;
    FUndoCurSorted := Sorted;
  end;
  FUndoCur := S;
  UpdateUndoButtons;
end;

procedure TmainForm.UndoRestore(const AText: string);
begin
  FGroup.Clear;
  Box.NewObject := False;
  Box.LoadPanelText(AText, Grid);
  btStatusBalk.Down := Grid.ShowStatusBar;
  FUndoCur := Box.PanelText(Grid);
  FUndoCurSorted := SortedPanelText(FUndoCur);
  FUndoKill := Box.KillCount;
  Grid.Invalidate;
  UpdateUndoButtons;
  DirtyTimerTick(nil);   // sterretje in de titel bijwerken
end;

procedure TmainForm.DoUndo;
var
  S: string;
begin
  if FRunMode or not Assigned(FUndoList) then Exit;
  UndoCheck;   // een wijziging van net nog meenemen
  if FUndoList.Count = 0 then Exit;
  S := FUndoList[FUndoList.Count - 1];
  FUndoList.Delete(FUndoList.Count - 1);
  FRedoList.Add(FUndoCur);
  UndoRestore(S);
end;

procedure TmainForm.DoRedo;
var
  S: string;
begin
  if FRunMode or not Assigned(FRedoList) then Exit;
  if FRedoList.Count = 0 then Exit;
  S := FRedoList[FRedoList.Count - 1];
  FRedoList.Delete(FRedoList.Count - 1);
  FUndoList.Add(FUndoCur);
  UndoRestore(S);
end;

procedure TmainForm.btUndoClick(Sender: TObject);
begin
  DoUndo;
end;

procedure TmainForm.btRedoClick(Sender: TObject);
begin
  DoRedo;
end;

// Zet " *" achter de titel zolang het paneel gewijzigd is.
procedure TmainForm.DirtyTimerTick(Sender: TObject);
var
  Wanted: string;
begin
  if not Assigned(Grid) or not Assigned(Box) then Exit;
  UndoCheck;   // momentopname voor ongedaan maken (zie UndoCheck)
  // In het instellingenvenster kan de titel bewerkt (en bewaard) worden:
  // dan geen sterretje tonen.
  if fr_Settingsbestaat then
  begin
    if Grid.Titel = FPanelTitleBase + ' *' then Grid.Titel := FPanelTitleBase;
    Exit;
  end;
  // titel ergens anders gewijzigd (bv. in het instellingenvenster): overnemen
  if (Grid.Titel <> FPanelTitleBase) and (Grid.Titel <> FPanelTitleBase + ' *') then
    FPanelTitleBase := Grid.Titel;
  Wanted := FPanelTitleBase;
  if PanelModified then Wanted := Wanted + ' *';
  if Grid.Titel <> Wanted then
  begin
    Grid.Titel := ''; Grid.Titel := Wanted;
  end;
end;

// Opslaan via het venster "Opslaan als"; True als er echt bewaard is.
function TmainForm.SavePanelAs: Boolean;
var
  saveDialog : TSaveDialog;
  baseDir,panelsDir: string;
begin
  Result := False;
  baseDir   := ExtractFilePath(ParamStr(0));
  panelsDir := IncludeTrailingPathDelimiter(baseDir) + 'panels';
  saveDialog := TSaveDialog.Create(self);
  try
    saveDialog.Title := 'Opslaan Panel';
    saveDialog.InitialDir := panelsDir;
    saveDialog.Filter := '*.lpl';
    saveDialog.DefaultExt := 'lpl';
    saveDialog.FilterIndex := 1;
    savedialog.FileName:=OpslagFileName;
    saveDialog.Options:=[ofOverwritePrompt];
    if saveDialog.Execute then
    begin
      box.SavePanel(saveDialog.FileName,Grid,false);
      // titel = naam van het bestand, zoals bij Openen
      OpslagFileName := saveDialog.FileName;
      FCurrentFile := saveDialog.FileName;
      FBuiltinPanel := 0;
      SetPanelTitle(ChangeFileExt(ExtractFileName(saveDialog.FileName), ''));
      MarkPanelClean;
      Result := True;
    end;
  finally
    saveDialog.Free;
  end;
end;

// Vraagt bij een gewijzigd paneel of het bewaard moet worden.
// False = de gebruiker koos Annuleren (of bewaren lukte niet): niet verdergaan.
function TmainForm.ConfirmDiscardPanel: Boolean;
var
  Naam, Msg: string;
begin
  Result := True;
  if FRunMode or not PanelModified then Exit;

  Naam := FPanelTitleBase;
  case TaalIndex of
    1: begin
         // ook voor een extra taal (uLangPo)
         if Naam = '' then Naam := PoTr('without name');
         Msg := Format(PoTr('The panel "%s" has been changed.'), [Naam]) + LineEnding +
                PoTr('Do you want to save the changes?');
       end;
    2: begin
         if Naam = '' then Naam := 'sans nom';
         Msg := 'Le panneau « ' + Naam + ' » a été modifié.' + LineEnding +
                'Voulez-vous enregistrer les modifications ?';
       end;
    3: begin
         if Naam = '' then Naam := 'ohne Namen';
         Msg := 'Das Panel „' + Naam + '“ wurde geändert.' + LineEnding +
                'Möchten Sie die Änderungen speichern?';
       end;
  else
    begin
      if Naam = '' then Naam := 'zonder naam';
      Msg := 'Het paneel "' + Naam + '" is gewijzigd.' + LineEnding +
             'Wil je de wijzigingen bewaren?';
    end;
  end;

  case MessageDlg(Msg, mtConfirmation, [mbYes, mbNo, mbCancel], 0) of
    mrYes:
      if (FCurrentFile <> '') and (FBuiltinPanel = 0) then
      begin
        // al een bestand: daar rechtstreeks in bewaren
        Box.SavePanel(FCurrentFile, Grid, False);
        MarkPanelClean;
      end
      else
        Result := SavePanelAs;
    mrNo:
      Result := True;
  else
    Result := False;
  end;
end;

// Geeft het paneel de toetsenbordfocus (weg van bv. de taalkeuzelijst).
procedure TmainForm.FocusPanel;
begin
  if (ActiveControl is TCustomComboBox) or (ActiveControl is TCustomEdit) then
  begin
    if Grid.CanFocus then
      Grid.SetFocus
    else
      ActiveControl := nil;
  end;
end;

procedure TmainForm.MainFormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  CanClose := ConfirmDiscardPanel;
  // nooit een titel met sterretje laten bewaren
  if CanClose and Assigned(Grid) then
  begin
    if Assigned(FDirtyTimer) then FDirtyTimer.Enabled := False;
    if Grid.Titel = FPanelTitleBase + ' *' then Grid.Titel := FPanelTitleBase;
  end;
end;



procedure TmainForm.BSettingsClick(Sender: TObject);
begin
  // zeker zijn: geen nieuw object meer in slep-modus
  Box.AnnuleerNieuwObject;
  killframes;
  maaksettingsframe;
  TaalChange(self);
end;

procedure TmainForm.btClearConnectorsClick(Sender: TObject);
begin
  Box.KillConnectors;
end;

procedure TmainForm.btClearConnectorsMouseEnter(Sender: TObject);
begin
  UpdateLastHelpObject(Sender);
end;

procedure TmainForm.btCloseClick(Sender: TObject);
begin
  close;
end;


procedure TmainForm.UpdateDeleteButtonVisual;
begin
  if btDelCurObject.Enabled then
  begin
    btDelCurObject.Color := clRed;
    btDelCurObject.Font.Color := clWhite;
  end
  else
  begin
    btDelCurObject.Color := clGradientActiveCaption;
    btDelCurObject.Font.Color := clBlack;
  end;
end;

procedure TmainForm.BoxSelected(Sender: TObject; SelectedObj: TObject);
var
  s: string;
begin
   UpdateLastHelpObject(SelectedObj);
  btDelCurObject.Enabled := Assigned(SelectedObj);

  if not Assigned(SelectedObj) then
  begin
    btDelCurObject.Hint := '';
    UpdateDeleteButtonVisual;
    Exit;
  end;

  s := '';

  if SelectedObj is TjanSimButton then
    s := TjanSimButton(SelectedObj).Naam
  else if SelectedObj is TjanSimKnop then
    s := TjanSimKnop(SelectedObj).Naam
  else if SelectedObj is TjanSimSensor then
    s := TjanSimSensor(SelectedObj).Naam
  else if SelectedObj is TjanSimWarm then
    s := TjanSimWarm(SelectedObj).Naam
  else if SelectedObj is TjanSimPuls then
    s := TjanSimPuls(SelectedObj).Naam
  else if SelectedObj is TjanDipSwitsh then
    s := TjanDipSwitsh(SelectedObj).Naam
 else if SelectedObj is TjanLogic then
    s := TjanLogic(SelectedObj).Naam
  else if SelectedObj is TjanTeller then
    s := TjanTeller(SelectedObj).Naam
  else if SelectedObj is TjanMemory then
    s := TjanMemory(SelectedObj).Naam
  else if SelectedObj is TjanSimLight then
    s := TjanSimLight(SelectedObj).Naam
  else if SelectedObj is TjanSimRelais then
    s := TjanSimRelais(SelectedObj).Naam
  else if SelectedObj is TjanSimBuzzer then
    s := TjanSimBuzzer(SelectedObj).Naam
  else if SelectedObj is TjanDisplay then
    s := TjanDisplay(SelectedObj).Naam
  else if SelectedObj is TjanConnector then
    s := 'draad';
  btDelCurObject.Hint := 'Verwijder geselecteerd: ' + s;
        // aanpassen / uitbreiden

  UpdateDeleteButtonVisual;
end;

procedure TmainForm.FreeObjAsync(Data: PtrInt);
begin
  TObject(Data).Free;
end;

// Delete: alle geselecteerde objecten weg, met de draden die eraan vastzitten
procedure TmainForm.GroepVerwijderen;
var
  Items, Draden: TList;
  i: Integer;
begin
  if FGroup.Count = 0 then Exit;
  Items := TList.Create;
  Draden := TList.Create;
  try
    FGroup.GetItems(Items);
    FGroup.GetWires(Draden, False);
    FGroup.Clear;
    Box.ClearSelectedSender;
    BoxSelected(Box, nil);
    FCurrentSender := nil;
    UpdateDeleteButtonVisual;
    // eerst de draden: de ingang aan het einde uitzetten
    for i := 0 to Draden.Count - 1 do
    begin
      TjanConnector(Draden[i]).Losmaken;
      TControl(Draden[i]).Visible := False;
      Application.QueueAsyncCall(@FreeObjAsync, PtrInt(Draden[i]));
    end;
    for i := 0 to Items.Count - 1 do
    begin
      TControl(Items[i]).Visible := False;
      Application.QueueAsyncCall(@FreeObjAsync, PtrInt(Items[i]));
    end;
  finally
    Draden.Free;
    Items.Free;
  end;
  Grid.Invalidate;
end;

// Ctrl+C: de selectie (met de draden ertussen) onthouden
procedure TmainForm.GroepKopieren;
var
  L: TList;
begin
  if FGroup.Count = 0 then Exit;
  L := TList.Create;
  try
    FGroup.GetItems(L);
    FGroup.GetCopyWires(L);
    Box.SaveSelectionToList(FKlembord, Grid, L);
  finally
    L.Free;
  end;
  FPlakKeer := 0;
end;

// Ctrl+V: het onthouden stuk erbij zetten op de plaats van de muispijl
// (linksboven van het stuk), en het meteen selecteren zodat je het nog
// kunt verschuiven. Staat de muis niet op het paneel, dan een eindje
// verschoven. Naast (Ctrl+D): rechts naast de selectie.
procedure TmainForm.GroepPlakken(Naast: Boolean);
var
  Nieuw: TList;
  P: TPoint;
  R: TRect;
begin
  if FKlembord.Count = 0 then Exit;
  Nieuw := TList.Create;
  try
    P := Grid.ScreenToClient(Mouse.CursorPos);
    if Naast and (FGroup.Count > 0) then
    begin
      R := FGroup.BoundsRect;
      Box.AddFromList(FKlembord, Grid, R.Right + 20, R.Top, Nieuw, True);
    end
    else if PtInRect(Grid.GetWorkAreaRect, P) then
      Box.AddFromList(FKlembord, Grid, P.X, P.Y, Nieuw, True)
    else
    begin
      Inc(FPlakKeer);
      Box.AddFromList(FKlembord, Grid, 20 * FPlakKeer, 20 * FPlakKeer, Nieuw);
    end;
    FGroup.SelectList(Nieuw);
  finally
    Nieuw.Free;
  end;
  FocusPanel;   // pijltjestoetsen daarna naar de selectie
end;

procedure TmainForm.btDelCurObjectClick(Sender: TObject);
var
  Obj: TObject;
  C  : TControl;
begin
  Obj := Box.SelectedSender;
  if not Assigned(Obj) then Exit;

  if not (Obj is TControl) then Exit;
  C := TControl(Obj);

  // alleen jouw reeks toestaan
  if not ((C is TjanSimButton) or (C is TjanSimKnop) or (C is TjanSimSensor) or
         (C is TjanSimWarm)  or (C is TjanSimPuls) or (C is TjanDipSwitsh) or
         (C is TjanDipSwitsh) or (C is TjanLogic) or (C is TjanTeller) or
         (C is TjanMemory) or (C is TjanSimLight) or (C is TjanSimRelais) or
         (C is TjanSimBuzzer) or (C is TjanDisplay) or (C is TjanRail) or
         (C is TjanMeter) or (C is TjanLogicRun) or (C is TjanSimMotor) or
         (C is TjanSimPersoon) or (C is TjanSimEindschakelaar) or
         (C is TjanSimStappenteller) or (C is TjanVoedingsDeel) or
         (C is TjanConnector))  then
    Exit;
  // een draad: eerst de ingang aan het einde uitzetten
  if C is TjanConnector then
  begin
    TjanConnector(C).Losmaken;
    C.Visible := False;
  end;
    // aanpassen om object te kunnen verwijderen

  // selection + current wissen
  Box.ClearSelectedSender;
  BoxSelected(Box, nil);
  FCurrentSender := nil;
  UpdateDeleteButtonVisual;
  // statusbar leeg
  StatusFromLogicBox(Self, '', 0);
  StatusFromLogicBox(Self, '', 1);
  StatusFromLogicBox(Self, '', 2);
  StatusFromLogicBox(Self, '', 3);

  // veilig verwijderen (geen event-recursie/AV)
  Application.QueueAsyncCall(@FreeObjAsync, PtrInt(C));
end;

procedure TmainForm.btDelCurObjectMouseEnter(Sender: TObject);
begin
  UpdateLastHelpObject(Sender);
end;



procedure TmainForm.btGridClick(Sender: TObject);
begin
   if (Grid.ShowGrid=True) then
     Grid.ShowGrid:=false
   else
     Grid.ShowGrid:=True;
   Grid.Refresh;
end;

procedure TmainForm.btGridguidelinesClick(Sender: TObject);
begin
  If Grid.GuideLinesAll then  Grid.GuideLinesAll:=false else Grid.GuideLinesAll:=true;Invalidate;
end;

procedure TmainForm.btGridguidelinesMouseEnter(Sender: TObject);
begin
  UpdateLastHelpObject(Sender);
end;

procedure TmainForm.btGridkadersClick(Sender: TObject);
begin
   Grid.GridMode := gmFrameDraw;
end;

procedure TmainForm.btGridkadersMouseEnter(Sender: TObject);
begin
  UpdateLastHelpObject(Sender);
end;

procedure TmainForm.btGridMouseEnter(Sender: TObject);
begin
  UpdateLastHelpObject(Sender);
end;

procedure TmainForm.btGridPanelTitelMouseEnter(Sender: TObject);
begin
  UpdateLastHelpObject(Sender);
end;

procedure TmainForm.btInfo2ChangeBounds(Sender: TObject);
begin

end;

procedure TmainForm.btInfo2Click(Sender: TObject);
begin
  ShowAbout(Grid.Language);
end;

procedure TmainForm.btInfo2MouseEnter(Sender: TObject);
begin
  UpdateLastHelpObject(Sender);
end;

procedure TmainForm.btnSimulateClick(Sender: TObject);
var
  huidigeGuidelines:Boolean;

begin
 huidigeGuideLines:= Grid.GuideLinesAll;
  FRunMode := btSimulate.Down;
  if Assigned(FTijdForm) then
    FTijdForm.Loopt := FRunMode;
  UpdateUndoButtons;
  if FRunMode then
    FGroup.Clear;   // geen groepsselectie tijdens de simulatie

  if Assigned(Box) then
    Box.BlokkeerObjecten(FRunMode);

  if FRunMode then
  begin
    btSimulate.ImageIndex:=1;
    btSimulate.Color:=clRed;
    btSimulate.Hint := BuildSimulateHint(Grid.Language, True);
    Application.CancelHint;   // een open hint op het paneel verdwijnt meteen
    Grid.Box := False;
    Grid.GuideLinesAll := False;
    Box.Visible := False;
    Panel1.Visible:=false;
    Grid.ShowRulers:=false;
    Panel2.Visible:=false;
    {btDelCurObject.Visible:=False;
    btClearConnectors.Visible:=False;
    btGrid.Visible:=False;
    btGridguidelines.Visible:=False;
    btGridkaders.Visible:=False;
    btGridPanelTitel.Visible:=False;
    BSettings2.Visible:=False;}
  end
  else
  begin
    btSimulate.ImageIndex:=0;
    btSimulate.Color:=clGreen;
    btSimulate.Hint := BuildSimulateHint(Grid.Language, False);
    Grid.Box := True;
    Grid.GuideLinesAll := huidigeGuidelines;//True;
    Box.Visible := True;
    Panel1.Visible:=True;
    Grid.ShowRulers:=True;

    Panel2.Visible:=True;
  {  btDelCurObject.Visible:=True;
    btClearConnectors.Visible:=True;
    btGrid.Visible:=True;
    btGridguidelines.Visible:=True;
    btGridkaders.Visible:=True;
    btGridPanelTitel.Visible:=True;
    BSettings2.Visible:=True;}

  end;
end;

procedure TmainForm.btnSavePanelClick(Sender: TObject);
begin
  SavePanelAs;
end;

// Een link "Open dit voorbeeld" in de help (leerpad) opent dit paneel.
// Het voorbeeld wordt niet het bestand om in te bewaren: Opslaan vraagt
// een nieuwe naam, zodat het voorbeeld zelf onveranderd blijft.
procedure TmainForm.OpenPanelFromHelp(const AFileName: string);
begin
  if not FileExists(AFileName) then Exit;
  if FRunMode then
  begin
    btSimulate.Down := False;
    btnSimulateClick(nil);
  end;
  if not ConfirmDiscardPanel then Exit;
  FGroup.Clear;
  Box.LoadPanel(AFileName, Grid, False);
  OpslagFileName := '';
  FBuiltinPanel := 0;
  FCurrentFile := '';
  SetPanelTitle(ChangeFileExt(ExtractFileName(AFileName), ''));
  MarkPanelClean;
  ToonOefening;
  VraagNiveauVoorPaneel;
end;

procedure TmainForm.btOpenPaneelClick(Sender: TObject);
var
  OpenDialog : TOpenDialog;
  baseDir,panelsDir: string;
begin
  // eerst vragen of het huidige (gewijzigde) paneel bewaard moet worden
  if not ConfirmDiscardPanel then Exit;

  baseDir   := ExtractFilePath(ParamStr(0));
  panelsDir := IncludeTrailingPathDelimiter(baseDir) + 'panels';

  OpenDialog := TOpenDialog.Create(self);
  OpenDialog.Title := 'Open Panel';
  OpenDialog.InitialDir := panelsDir;
  OpenDialog.Filter := '*.lpl';
  OpenDialog.DefaultExt := 'lpl';
  OpenDialog.FilterIndex := 1;
  if OpenDialog.Execute then
       begin
       Box.LoadPanel(OpenDialog.FileName,Grid,false) ;
       // OpslagFile:=ExtractFileName(OpenDialog.FileName);
       // alleen bij echt openen (bij Annuleren bleef de naam anders leeg)
       OpslagFileName:= OpenDialog.FileName;
       // titel van het paneel = naam van het bestand, zoals bij de
       // ingebouwde panelen hun naam
       FBuiltinPanel := 0;
       FCurrentFile := OpenDialog.FileName;
       SetPanelTitle(ChangeFileExt(ExtractFileName(OpenDialog.FileName), ''));
       MarkPanelClean;
       ToonOefening;
       VraagNiveauVoorPaneel;
       end;
 OpenDialog.Free;
end;

procedure TmainForm.btGridPanelTitelClick(Sender: TObject);
begin
  GridTitleClick(Grid);
end;

// balk Invoer / Verwerken / Uitvoer boven het paneel tonen of verbergen
procedure TmainForm.btStatusBalkClick(Sender: TObject);
begin
  Grid.ShowStatusBar := btStatusBalk.Down;
end;

// stekkers en bolletjes van de voedingsrails (zie TjanRail)
procedure TmainForm.GridPaintOverlay(Sender: TObject);
begin
  DrawRailOverlay(Grid);
end;

procedure TmainForm.btSimulateMouseEnter(Sender: TObject);
begin
  UpdateLastHelpObject(Sender);
end;

procedure TmainForm.FormActivate(Sender: TObject);
begin
   // de bewaarde taal maar een keer lezen: kan taal.ini niet geschreven
   // worden, dan zou een taalwissel anders bij elke activering teruggedraaid
   // worden. Daarna alleen de teksten verversen in de taal van nu.
   if not FTaalGelezen then
   begin
     FTaalGelezen := True;
     LoadLanguageSetting;
   end
   else
     TaalChange(Taal);
   TitelBar2.Caption:='';
end;

// Wat het hoofdvenster zelf aanmaakt (geen componenten) hier vrijgeven: de
// vlaggen en codes van de extra talen en de lijsten van ongedaan maken.
// Pas na inherited: tijdens het opruimen van de componenten kunnen die
// lijsten nog gebruikt worden.
destructor TmainForm.Destroy;
var
  I: Integer;
begin
  inherited Destroy;
  for I := 0 to High(FPoFlags) do
    FreeAndNil(FPoFlags[I]);
  FreeAndNil(FPoCodes);
  FreeAndNil(FUndoList);
  FreeAndNil(FKlembord);
  FreeAndNil(FRedoList);
end;

procedure TmainForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin

   SaveLanguageSetting;

  // de ingebouwde browser echt sluiten: anders blijft het afsluiten van CEF
  // (DestroyGlobalCEFApp in logic.lpr) erop wachten
  {$IF DEFINED(WINDOWS) OR (DEFINED(LINUX) AND DEFINED(LCLGTK2))}
  CloseMiniBrowser;
  {$ENDIF}
end;

procedure TmainForm.FormCreate(Sender: TObject);
var
  BarIcon: TBitmap;
  i: Integer;
  Mi: TMenuItem;
begin
  Box.OnStatusText := @StatusFromLogicBox;
  Box.OnObjectMove := @BoxObjectMove;
  Box.OnSelected := @BoxSelected;

  Grid.OnMouseMove := @GridMouseMove;

  FGroup := TjanGroupSelect.Create(Self);
  FGroup.Parent := Grid;

  // knoppen ongedaan maken / opnieuw in de werkbalk
  CreateUndoButtons;
  // dubbelklik / rechtsklikmenu van het LogicRun-blok
  LogicRunEditHook := @LogicRunEdit;
  // extra talen (lang\*.po) in de taalkeuze
  AddPoLanguages;

  Application.OnShowHint := @AppShowHint;
  Application.HintColor := clYellow;
  // Zwarte hinttekst. Zolang HintFont gelijk is aan het systeemfont tekent
  // de LCL de tekst in de themakleur van tooltips; onder Linux (GTK2) is
  // die vaak wit, wat op de gele achtergrond onleesbaar is.
  Screen.HintFont.Color := clBlack;
  Application.HintPause := 0;
  Application.HintHidePause := 5000;

  FSBIcon[0] := -1;
  FSBIcon[1] := -1;
  FSBIcon[2] := -1;
  FSBIcon[3] := -1;

  FPanel0KindColor := clNone;
  FPanel0HasKind := False;

  btDelCurObject.Enabled := False;
  btDelCurObject.ShowHint := True;

  FRunMode := False;
  btSimulate.GroupIndex := 1;
  btSimulate.AllowAllUp := True;
  btSimulate.NumGlyphs := 2;
  btSimulate.Down := False;

  AppHelpManager := TAppHelpManager.Create(Self);
  AppHelpManager.HelpPath := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)) + 'help');
  AppHelpManager.DisplayMode := hdmHTML;
  AppHelpManager.BTaal := 'NL';
  AppHelpManager.OnGetHelpText := @GetProjectHelpText;
  AppHelpManager.OnOpenHelpFile := @OpenHelpInMiniBrowser;

  KeyPreview := True;
  // bij afsluiten vragen of een gewijzigd paneel bewaard moet worden
  OnCloseQuery := @MainFormCloseQuery;
  {$IF DEFINED(WINDOWS) OR (DEFINED(LINUX) AND DEFINED(LCLGTK2))}
  // een link "Open dit voorbeeld" in de help opent het paneel hier
  OnHelpOpenPanel := @OpenPanelFromHelp;
  {$ENDIF}

  // keuze van de schemasymbolen, rechts in TitelBar2 links van de knop Help
  // (brInfo1, de meest linkse van de rechts uitgelijnde knoppen)
  FcbSymbolen := TComboBox.Create(Self);
  FcbSymbolen.Parent := TitelBar2;
  FcbSymbolen.Style := csDropDownList;
  FcbSymbolen.Width := 96;
  FcbSymbolen.Top := 1;
  FcbSymbolen.Anchors := [akTop, akRight];   // blijft links van Help bij een breder venster
  if Assigned(btBoard) then
    FcbSymbolen.AnchorSideRight.Control := btBoard
  else if Assigned(btLoep) then
    FcbSymbolen.AnchorSideRight.Control := btLoep
  else
    FcbSymbolen.AnchorSideRight.Control := brInfo1;
  FcbSymbolen.AnchorSideRight.Side := asrLeft;
  FcbSymbolen.BorderSpacing.Right := 6;
  FcbSymbolen.ParentFont := False;
  FcbSymbolen.Font.Color := clWindowText;
  FcbSymbolen.Items.Add('IEC');
  FcbSymbolen.Items.Add('ANSI');
  FcbSymbolen.ItemIndex := 0;
  FcbSymbolen.ShowHint := True;
  FcbSymbolen.Hint := 'Schemasymbolen: IEC (Europees) of ANSI (Amerikaans)';
  FcbSymbolen.OnChange := @cbSymbolenChange;

  AssignHelpRecursive(Self);

  //  HelpKeyword
  Grid.HelpKeyword := 'raster';
  Box.HelpKeyword := 'logicbox';
  btSimulate.HelpKeyword := 'simulate';
  btDelCurObject.HelpKeyword := 'delete_selected';
  btGrid.HelpKeyword := 'grid';
  BSettings2.HelpKeyword := 'settings';
  brInfo1.HelpKeyword := 'browser';
  // Overige knoppen: zie TAppHelpManager.HelpPageForKeyword voor de koppeling
  // met de helppagina's.
  btOpenPaneel1.HelpKeyword := 'openen';
  btnSavePanel1.HelpKeyword := 'opslaan';
  BCapture2.HelpKeyword := 'schermkopie';
  LGPanels1.HelpKeyword := 'paneelkeuze';
  btInfo2.HelpKeyword := 'info';
  btClose1.HelpKeyword := 'afsluiten';
  btClearConnectors.HelpKeyword := 'draden';
  btGridguidelines.HelpKeyword := 'richtlijnen';
  btGridkaders.HelpKeyword := 'kader';
  btGridPanelTitel.HelpKeyword := 'titel';
  btStatusBalk.HelpKeyword := 'statusbalk';
  Grid.OnPaintOverlay := @GridPaintOverlay;
  // icoon voor de knop: de balk Invoer (groen) / Verwerken (rood) / Uitvoer (blauw).
  // Alleen zolang de knop nog geen icoon uit ImageList1 heeft (statusbalk16.png).
  if (btStatusBalk.Images = nil) or (btStatusBalk.ImageIndex < 0) then
  begin
  BarIcon := TBitmap.Create;
  try
    BarIcon.SetSize(18, 10);
    BarIcon.Canvas.Brush.Color := Grid.ColorInput;
    BarIcon.Canvas.FillRect(Rect(0, 0, 6, 10));
    BarIcon.Canvas.Brush.Color := Grid.ColorProcessing;
    BarIcon.Canvas.FillRect(Rect(6, 0, 12, 10));
    BarIcon.Canvas.Brush.Color := Grid.ColorOutput;
    BarIcon.Canvas.FillRect(Rect(12, 0, 18, 10));
    btStatusBalk.Glyph.Assign(BarIcon);
  finally
    BarIcon.Free;
  end;
  end;
  Taal.HelpKeyword := 'taal';

  // welkomstvenster en rondleiding terug te vinden onder Paneelkeuze
  PPanels.Items.Add(NewLine);
  FMWelkom := TMenuItem.Create(Self);
  FMWelkom.Caption := 'Welkom en rondleiding...';
  FMWelkom.OnClick := @MWelkomClick;
  PPanels.Items.Add(FMWelkom);

  // niveau van de onderdelenbalk: Basis, Uitgebreid, Gevorderden, Eigen keuze
  FMNiveau := TMenuItem.Create(Self);
  FMNiveau.Caption := 'Niveau';
  PPanels.Items.Add(FMNiveau);
  for i := Low(NiveauVolgorde) to High(NiveauVolgorde) do
  begin
    Mi := TMenuItem.Create(Self);
    Mi.Caption := NiveauNaam('NL', NiveauVolgorde[i]);
    Mi.RadioItem := True;
    Mi.GroupIndex := 7;
    Mi.Tag := Ord(NiveauVolgorde[i]);
    Mi.OnClick := @MNiveauClick;
    FMNiveau.Add(Mi);
    FMNiveauItem[NiveauVolgorde[i]] := Mi;
  end;
end;

procedure TmainForm.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  HelpCtrl: TControl;
  Stap: Integer;
begin
  // Esc: groepsselectie opheffen; Ctrl+A: alle objecten selecteren
  if (Key = VK_ESCAPE) and (FGroup.Count > 0) then
  begin
    FGroup.Clear;
    Key := 0;
    Exit;
  end;
  if (Key = VK_A) and (ssCtrl in Shift) and (not FRunMode) and
     (not fr_Settingsbestaat) then
  begin
    FGroup.SelectAll;
    FocusPanel;   // pijltjestoetsen daarna naar de selectie
    Key := 0;
    Exit;
  end;

  // Delete: selectie verwijderen; Ctrl+C kopiëren, Ctrl+V plakken,
  // Ctrl+D dupliceren (niet in een invoerveld of keuzelijst)
  if (not FRunMode) and (not fr_Settingsbestaat) and
     not (ActiveControl is TCustomEdit) and not (ActiveControl is TCustomComboBox) then
  begin
    if (Key = VK_DELETE) and (Shift = []) and (FGroup.Count > 0) then
    begin
      GroepVerwijderen;
      Key := 0;
      Exit;
    end;
    if (ssCtrl in Shift) and (Key = VK_C) and (FGroup.Count > 0) then
    begin
      GroepKopieren;
      Key := 0;
      Exit;
    end;
    if (ssCtrl in Shift) and (Key = VK_V) and (FKlembord.Count > 0) then
    begin
      GroepPlakken;
      Key := 0;
      Exit;
    end;
    if (ssCtrl in Shift) and (Key = VK_D) and (FGroup.Count > 0) then
    begin
      GroepKopieren;
      GroepPlakken(True);
      Key := 0;
      Exit;
    end;
  end;

  // Ctrl+Z: ongedaan maken; Ctrl+Y of Ctrl+Shift+Z: opnieuw (niet in een
  // invoerveld, dat zijn eigen ongedaan maken heeft)
  if (ssCtrl in Shift) and ((Key = VK_Z) or (Key = VK_Y)) and (not FRunMode) and
     (not fr_Settingsbestaat) and not (ActiveControl is TCustomEdit) then
  begin
    if (Key = VK_Y) or (ssShift in Shift) then
      DoRedo
    else
      DoUndo;
    Key := 0;
    Exit;
  end;

  // Pijltjestoetsen: selectie 1 pixel verschuiven, met Shift 10 pixels.
  // Alleen als er iets geselecteerd is, zodat de pijltjes in bv. de
  // taalkeuzelijst gewoon blijven werken.
  if ((Key = VK_LEFT) or (Key = VK_RIGHT) or (Key = VK_UP) or (Key = VK_DOWN)) and
     (FGroup.Count > 0) and (not FRunMode) and (not fr_Settingsbestaat) and
     not (ActiveControl is TCustomEdit) and
     not (ActiveControl is TCustomComboBox) then
  begin
    if ssShift in Shift then Stap := 10 else Stap := 1;
    case Key of
      VK_LEFT:  FGroup.Nudge(-Stap, 0);
      VK_RIGHT: FGroup.Nudge(Stap, 0);
      VK_UP:    FGroup.Nudge(0, -Stap);
      VK_DOWN:  FGroup.Nudge(0, Stap);
    end;
    Key := 0;
    Exit;
  end;

  if Key = VK_F7 then
  begin
    Key := 0;
    ZetLoep(not (Assigned(btLoep) and btLoep.Down));
    Exit;
  end;

  if Key = VK_F1 then
  begin
    Key := 0;

    // Eerst het onderdeel of de knop recht onder de muis.
    HelpCtrl := FindControlAtPosition(Mouse.CursorPos, True);
    if Assigned(HelpCtrl) and (HelpCtrl <> Self) then
      ShowAppHelpForControl(HelpCtrl)
    else if Assigned(Box) and Assigned(Box.LastStatusSender) then
      ShowAppHelpForObject(Box.LastStatusSender)
    else if Assigned(FLastHelpObject) then
      ShowAppHelpForObject(FLastHelpObject)
    else if Assigned(ActiveControl) then
      ShowAppHelpForControl(ActiveControl)
    else
      AppHelpManager.ShowTableOfContents;
  end;
end;

procedure TmainForm.FormShow(Sender: TObject);
begin
 LaadGridsettings;
 LaadBoxsettings;
 SyncSymbolenCombo;

 // Velleman K8055: zoekt het bordje zelf zodra er een K8055-onderdeel op het paneel staat
 if FK8055 = nil then
 begin
   FK8055 := TK8055.Create(Self, Grid);
   FK8055.OnStatus := @K8055Status;
 end;

 // niveau van de onderdelenbalk: de eigen instellingen zijn geladen, het
 // niveau komt eroverheen (het schrijft niets in de ini-bestanden)
 if not FNiveauGelezen then
 begin
   FNiveau := LeesNiveau(IniBestand, FNiveauBekend);
   FNiveauGelezen := True;
 end;
 if FNiveau <> nvEigen then
   PasNiveauToe(Box, Grid, FNiveau);
 UpdateNiveauUI;

 // vertrekpunt voor "niet-bewaarde wijzigingen": het lege paneel bij de start
 if FDirtyTimer = nil then
 begin
   FPanelTitleBase := Grid.Titel;
   FCurrentFile := '';
   MarkPanelClean;
   FDirtyTimer := TTimer.Create(Self);
   FDirtyTimer.Interval := 500;
   FDirtyTimer.OnTimer := @DirtyTimerTick;
   FDirtyTimer.Enabled := True;

   // nieuwe versie? (op de achtergrond, hoogstens 1 keer per dag)
   StartAutoUpdateCheck(Self, TitelBar2, Grid.Language);

   // welkomstvenster bij het opstarten (tenzij uitgezet, of als er een
   // bestand meegegeven is)
   Application.QueueAsyncCall(@WelkomBijStart, 0);
 end;
end;




procedure TmainForm.BCaptureClick(Sender: TObject);
var
  MS: TMemoryStream;
  Bmp: TBitmap;
begin
  // Niet CaptureToClipboard gebruiken: die toont de melding altijd in het
  // Nederlands. Via een stream opnemen en zelf een vertaalde melding tonen.
  MS := TMemoryStream.Create;
  Bmp := TBitmap.Create;
  try
    janScreenCapture1.CaptureToStream(MS);
    if MS.Size = 0 then Exit;
    MS.Position := 0;
    Bmp.LoadFromStream(MS);
    Clipboard.Assign(Bmp);
  finally
    Bmp.Free;
    MS.Free;
  end;
  ShowMessage(MyTr(LangToBTaal(Grid.Language),
    'Schermkopie van het paneel staat op het klembord.',
    'Screenshot of the panel has been copied to the clipboard.',
    'La capture du panneau a été copiée dans le presse-papiers.',
    'Bildschirmfoto des Panels wurde in die Zwischenablage kopiert.'));
end;

procedure TmainForm.BCapture2MouseEnter(Sender: TObject);
begin
  UpdateLastHelpObject(Sender);
end;

procedure TmainForm.brInfo1Click(Sender: TObject);
begin
  // Help-startpagina in de gekozen taal openen: onder Windows in de
  // ingebouwde browser, onder Linux in de systeembrowser
  // (via OpenHelpInMiniBrowser).
  if Assigned(AppHelpManager) then
    AppHelpManager.ShowTableOfContents;
end;

procedure TmainForm.brInfo1MouseEnter(Sender: TObject);
begin
  UpdateLastHelpObject(Sender);
end;

procedure TmainForm.BSettings2MouseEnter(Sender: TObject);
begin
  UpdateLastHelpObject(Sender);
end;


procedure TmainForm.AppShowHint(var HintStr: string; var CanShow: Boolean;
  var HintInfo: THintInfo);
var
  C: TControl;
begin
  // Tijdens de simulatie stoort een hint: geen X/Y bij de muis (de hint van
  // het paneel zelf) en geen hints van de objecten op het paneel. Knoppen
  // buiten het paneel (zoals Simuleren) houden hun hint.
  // Extra taal (uLangPo): de Engelse hint vertalen.
  HintStr := PoTr(HintStr);
  if not FRunMode then Exit;
  C := HintInfo.HintControl;
  // uitzondering: bron, zekering, meters, contact en lampen tonen tijdens de
  // simulatie wel hun hint, met de berekening (wet van Ohm) van dat moment
  if (C is TjanVoedingsDeel) or (C is TjanSimLight) then Exit;
  if Assigned(C) and ((C = Grid) or (C.Parent = Grid)) then
    CanShow := False;
end;

procedure TmainForm.OpenHelpInMiniBrowser(const FileName: string);
var
  URL: string;
begin
  {$IFDEF WINDOWS}
  if not Assigned(MiniBrowserFrm) then
  begin
    MiniBrowserFrm := TMiniBrowserFrm.Create(Application);
    // Help-venster blijft vóór het hoofdvenster, ook als je in het paneel
    // klikt (maar niet boven andere programma's).
    MiniBrowserFrm.PopupMode := pmExplicit;
    MiniBrowserFrm.PopupParent := Self;
  end;

  URL := 'file:///' + StringReplace(FileName, '\', '/', [rfReplaceAll]);
  MiniBrowserFrm.LoadURLString(URL);
  {$ELSE}
  // FileName is een absoluut pad (/home/...), eventueel met #anker.
  URL := 'file://' + FileName;
  {$IF DEFINED(LINUX) AND DEFINED(LCLGTK2)}
  if HelpBrowserAvailable then
  begin
    if not Assigned(MiniBrowserFrm) then
    begin
      MiniBrowserFrm := TMiniBrowserFrm.Create(Application);
      MiniBrowserFrm.PopupMode := pmExplicit;
      MiniBrowserFrm.PopupParent := Self;
    end;
    MiniBrowserFrm.LoadURLString(URL);
    Exit;
  end;
  {$ENDIF}
  if not OpenURL(URL) then
    ShowMessage('Kan de help niet openen:' + LineEnding + FileName);
  {$ENDIF}
end;

procedure TmainForm.GridMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
wc:TWinControl;
Child:TControl;
a,b,nl:integer;
beweeg:Boolean;
begin
if fr_Settingsbestaat then exit;
// Klik op het paneel: focus weg van bv. de taalkeuzelijst, zodat de
// pijltjestoetsen daarna de selectie verschuiven (en niet de taal wijzigen).
if Button = mbLeft then
  FocusPanel;
// Slepen op een lege plek: selectierechthoek voor meerdere objecten.
if (Button = mbLeft) and (not FRunMode) and (not Box.NewObject) and
   (Grid.GridMode = gmNormal) and (not Grid.Capture) and
   (Screen.Cursor = crDefault) then
  FGroup.BeginBand(X, Y);
wc:=box.Eigenaar;
b:= wc.ControlCount;
beweeg:= Box.NewObject;//  NewObject;
 if (b > 0) and (beweeg=true) then
  begin
    for a := wc.ControlCount - 1 downto 0 do
    begin
    Child := wc.controls[a];
    if Child.Tag= Box.ObjectID then
      begin
      Child.top:=Y+2;   // eerst de hoogte: inspringen alleen naast de rail
      nl := X + 2;
      SnapToRail(Child, nl, 30);   // nieuw component meteen op de rail
      Child.Left:= nl;Child.top:=Y+2;
      end;
    end;
   end;

end;

procedure TmainForm.GridMouseMove(Sender: TObject; Shift: TShiftState; X,
  Y: Integer);
var
  wc:TWinControl;
  Child:TControl;
  a,b,nl:integer;
begin
  if FGroup.Banding then
    FGroup.MoveBand(X, Y);
  temp := '';
  wc := box.Eigenaar;
  b  := wc.ControlCount;
  beweeg := box.NewObject;
  if (b > 0) and (beweeg = True) then
  begin
    for a := wc.ControlCount - 1 downto 0 do
    begin
      Child := wc.Controls[a];
      if Child.Tag = box.ObjectID then
      begin
        Child.Top  := Y + 2;   // eerst de hoogte: inspringen alleen naast de rail
        nl := X + 2;
        SnapToRail(Child, nl, 30);   // nieuw component meteen op de rail
        Child.Left := nl;
        Child.Top  := Y + 2;
      end;
    end;
  end;

end;



procedure TmainForm.GridMouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
wc:TWinControl;
a,b:integer;
Child:TControl;
begin
if FGroup.Banding then
  FGroup.EndBand(X, Y);
wc:=Box.Eigenaar;
b:= wc.ControlCount;
Box.NewObject:=false;
 if b > 0 then
  begin
     for a := wc.ControlCount - 1 downto 0 do
     begin
       Child := wc.controls[a];
       // de onderdelenbalk (Box) zit zelf ook op het paneel: die blijft
       // verborgen tijdens de simulatie
       if Child <> Box then Child.visible:=true;
       screen.cursor:=crDefault;
     end;
  end;
if Grid.Capture then   Grid.CaptureSelectedRegion;

end;


procedure TmainForm.GridTitleClick(Sender: TObject);
var
  S, CapTxt, PromptTxt: string;
  G: TjanGridS;
begin
  if not (Sender is TjanGridS) then
    Exit;

  G := TjanGridS(Sender);

  case G.Language of
    chatgridpcodeSmall.lgDutch:
      begin
        CapTxt := 'Titel wijzigen';
        PromptTxt := 'Geef nieuwe titel:';
      end;

    chatgridpcodeSmall.lgEnglish:
      begin
        CapTxt := 'Change title';
        PromptTxt := 'Enter new title:';
      end;

    chatgridpcodeSmall.lgFrench:
      begin
        CapTxt := 'Modifier le titre';
        PromptTxt := 'Entrez le nouveau titre :';
      end;

    chatgridpcodeSmall.lgGerman:
      begin
        CapTxt := 'Titel ändern';
        PromptTxt := 'Neuen Titel eingeben:';
      end;
  else
    begin
      CapTxt := 'Change title';
      PromptTxt := 'Enter new title:';
    end;
  end;

  // titel zonder het sterretje van "niet bewaard" tonen en bewerken
  S := InputBox(CapTxt, PromptTxt, FPanelTitleBase);
  SetPanelTitle(Trim(S));
end;


procedure TmainForm.LGPanelsClick(Sender: TObject);
var
  P: TPoint;
begin
  // Linker-onderhoek van de button bepalen
  P := Point(LGPanels1.Left, LGPanels1.Top + LGPanels1.Height+25);
  // Omzetten naar schermcoördinaten
  P := LGPanels1.Parent.ClientToScreen(P);
  // het bolletje in het menu Niveau volgt wat er nu in de balk staat
  UpdateNiveauUI;
  // PopupMenu openen op locatie P
  PPanels.PopUp(P.X, P.Y);

end;

procedure TmainForm.MBeslissenClick(Sender: TObject);
 var
  FStream: TMemoryStream;
begin
  // eerst vragen of het huidige (gewijzigde) paneel bewaard moet worden
  if not ConfirmDiscardPanel then Exit;
  Box.Killpanel; Box.KillConnectors;
  // zeker zijn: geen nieuw object meer in slep-modus
  Box.NewObject := False;
//  LGPanels1.Caption:=''; LGPanels1.Caption:='Beslissingspaneel';LGPanels1.Refresh;
  // Box.maakpanel; wordt intern inTjanSimLogic gemaakt via procedure
 FStream := StrHolderToStream(beslissenN);
  try
  //  Box.LoadStream(FStream, False);
     Box.LoadStreamNew(FStream, Grid,False);
  finally
    FStream.Free;
  end;
  ShowBuiltinPanelTitle(1);
  FCurrentFile := '';
  MarkPanelClean;
end;

procedure TmainForm.MGeheugenpaneelClick(Sender: TObject);
var
  FStream: TMemoryStream;
begin
  // eerst vragen of het huidige (gewijzigde) paneel bewaard moet worden
  if not ConfirmDiscardPanel then Exit;
  Box.Killpanel; Box.KillConnectors;
  // zeker zijn: geen nieuw object meer in slep-modus
  Box.NewObject := False;
 // LGPanels1.Caption:=''; LGPanels1.Caption:='Geheugenpaneel';LGPanels1.Refresh;
  FStream := StrHolderToStream(DataGeheugenN);
  try
    //Box.LoadStream(FStream, False);
    Box.LoadStreamNew(FStream, Grid,False);
  finally
    FStream.Free;
  end;
  ShowBuiltinPanelTitle(3);
  FCurrentFile := '';
  MarkPanelClean;
end;

procedure TmainForm.MNieuwStandaardpaneelClick(Sender: TObject);
begin
  // eerst vragen of het huidige (gewijzigde) paneel bewaard moet worden
  if not ConfirmDiscardPanel then Exit;
  Box.Killpanel; Box.KillConnectors;
  // zeker zijn: geen nieuw object meer in slep-modus
  Box.NewObject := False;
  box.open:=true;box.Enabled:=true;
//  LGPanels1.Caption:=''; LGPanels1.Caption:='Nieuw Standaardpaneel';LGPanels1.Refresh;
  ShowBuiltinPanelTitle(4);
  FCurrentFile := '';
  MarkPanelClean;
end;

procedure TmainForm.MTellerClick(Sender: TObject);
var
  FStream: TMemoryStream;
begin
  // eerst vragen of het huidige (gewijzigde) paneel bewaard moet worden
  if not ConfirmDiscardPanel then Exit;
  Box.Killpanel; Box.KillConnectors;
  // zeker zijn: geen nieuw object meer in slep-modus
  Box.NewObject := False;
  FStream := StrHolderToStream(DataTellerN);
  try
    //Box.LoadStream(FStream, False);
    Box.LoadStreamNew(FStream,Grid,False);
  finally
    FStream.Free;
  end;
 // LGPanels1.Caption:=''; LGPanels1.Caption:='Tellerpaneel';LGPanels1.Refresh;
  ShowBuiltinPanelTitle(2);
  FCurrentFile := '';
  MarkPanelClean;
end;


// venster om een echt Arduino-board te verbinden (uBoard)
// indicator van de Velleman K8055 in de bovenste balk: groen als het bordje
// verbonden is, grijs als er K8055-onderdelen op het paneel staan maar het
// bordje niet gevonden is, verborgen als er geen K8055-onderdelen zijn
procedure TmainForm.K8055Status(Sender: TObject);
var
  Zicht: Boolean;
begin
  if (FK8055 = nil) or (lbK8055 = nil) then Exit;
  Zicht := FK8055.Verbonden or FK8055.Nodig;
  if FK8055.Verbonden then
  begin
    lbK8055.Caption := ' ' + #$E2#$97#$8F + ' K8055 ';
    lbK8055.Color := RGBToColor(40, 150, 60);
    lbK8055.Font.Color := clWhite;
    case Grid.Language of
      chatgridpcodeSmall.lgEnglish: lbK8055.Hint := PoTr('Velleman K8055 connected. Click: help');
      chatgridpcodeSmall.lgFrench:  lbK8055.Hint := 'Velleman K8055 connectée. Clic : aide';
      chatgridpcodeSmall.lgGerman:  lbK8055.Hint := 'Velleman K8055 verbunden. Klick: Hilfe';
    else
      lbK8055.Hint := 'Velleman K8055 verbonden. Klik: help';
    end;
  end
  else
  begin
    lbK8055.Caption := ' ' + #$E2#$97#$8B + ' K8055 ';
    lbK8055.Color := RGBToColor(200, 200, 200);
    lbK8055.Font.Color := RGBToColor(80, 80, 80);
    case Grid.Language of
      chatgridpcodeSmall.lgEnglish: lbK8055.Hint := PoTr('K8055 not found: plug in the board (it connects by itself). Click: help');
      chatgridpcodeSmall.lgFrench:  lbK8055.Hint := 'K8055 introuvable : branchez la carte (elle se connecte toute seule). Clic : aide';
      chatgridpcodeSmall.lgGerman:  lbK8055.Hint := 'K8055 nicht gefunden: Platine einstecken (sie verbindet sich von selbst). Klick: Hilfe';
    else
      lbK8055.Hint := 'K8055 niet gevonden: steek het bordje in (het verbindt vanzelf). Klik: help';
    end;
  end;
  if Zicht <> lbK8055.Visible then
  begin
    lbK8055.Visible := Zicht;
    // het Arduino-knopje schuift mee naar links als de indicator er staat
    if Zicht then btBoard.AnchorSideRight.Control := lbK8055
    else btBoard.AnchorSideRight.Control := btLoep;
  end;
end;

procedure TmainForm.lbK8055Click(Sender: TObject);
begin
  if Assigned(AppHelpManager) then AppHelpManager.ShowHelpPage('k8055');
end;

procedure TmainForm.btBoardClick(Sender: TObject);
begin
  if FBoard = nil then
  begin
    FBoard := TBoard.Create(Self, Grid);
    FBoard.OnStatus2 := @BoardIndicator;
  end;
  if FBoardForm = nil then
  begin
    FBoardForm := TBoardForm.CreateVoor(Self, FBoard);
    FBoardForm.PopupMode := pmExplicit;
    FBoardForm.PopupParent := Self;
  end;
  FBoardForm.SetTaal(LogicRunTaal);
  FBoardForm.Show;
  FBoardForm.BringToFront;
end;

// staan er onderdelen op het paneel die een echt Arduino-board gebruiken?
function TmainForm.BoardNodig: Boolean;
var
  i: Integer;
  C: TControl;
begin
  Result := False;
  for i := 0 to Grid.ControlCount - 1 do
  begin
    C := Grid.Controls[i];
    if (C is TjanBoardIn) or (C is TjanBoardUit) or (C is TjanBoardAna) or (C is TjanBoardPWM) or
       ((C is TjanServo) and (TjanServo(C).Pin > 0)) or
       ((C is TjanHoekSensor) and (TjanHoekSensor(C).Nr >= 0)) then
      Exit(True);
  end;
end;

// de Arduino-indicator bovenaan: groen = verbonden (UNO of MEGA), grijs = er
// staan Arduino-onderdelen op het paneel maar er is geen board verbonden
procedure TmainForm.BoardIndicator(Sender: TObject);
var
  Verb, Zicht: Boolean;
begin
  if lbBoard = nil then Exit;
  Verb := BoardVerbonden;
  Zicht := Verb or BoardNodig;
  if Verb then
  begin
    if BoardMega then
      lbBoard.Caption := ' ' + #$E2#$97#$8F + ' MEGA '
    else
      lbBoard.Caption := ' ' + #$E2#$97#$8F + ' UNO ';
    lbBoard.Color := RGBToColor(0, 130, 140);
    lbBoard.Font.Color := clWhite;
    case Grid.Language of
      chatgridpcodeSmall.lgEnglish: lbBoard.Hint := PoTr('Arduino board connected. Click: connection window');
      chatgridpcodeSmall.lgFrench:  lbBoard.Hint := 'Carte Arduino connectée. Clic : fenêtre de connexion';
      chatgridpcodeSmall.lgGerman:  lbBoard.Hint := 'Arduino-Board verbunden. Klick: Verbindungsfenster';
    else
      lbBoard.Hint := 'Arduino-board verbonden. Klik: verbindingsvenster';
    end;
  end
  else
  begin
    lbBoard.Caption := ' ' + #$E2#$97#$8B + ' Arduino ';
    lbBoard.Color := RGBToColor(200, 200, 200);
    lbBoard.Font.Color := RGBToColor(80, 80, 80);
    case Grid.Language of
      chatgridpcodeSmall.lgEnglish: lbBoard.Hint := PoTr('No Arduino board connected. Click: connect');
      chatgridpcodeSmall.lgFrench:  lbBoard.Hint := 'Aucune carte Arduino connectée. Clic : connecter';
      chatgridpcodeSmall.lgGerman:  lbBoard.Hint := 'Kein Arduino-Board verbunden. Klick: verbinden';
    else
      lbBoard.Hint := 'Geen Arduino-board verbonden. Klik: verbinden';
    end;
  end;
  if Zicht <> lbBoard.Visible then
  begin
    lbBoard.Visible := Zicht;
    // de keuzelijst Afbeelding/IEC/ANSI schuift mee naar links als de
    // indicator er staat (anders staat de indicator erachter)
    if Assigned(FcbSymbolen) then
    begin
      if Zicht then FcbSymbolen.AnchorSideRight.Control := lbBoard
      else FcbSymbolen.AnchorSideRight.Control := btBoard;
    end;
  end;
end;

procedure TmainForm.lbBoardClick(Sender: TObject);
begin
  btBoardClick(Sender);
end;


{ Niveau van de onderdelenbalk (uNiveau) }

function TmainForm.IniBestand: string;
begin
  Result := ExtractFilePath(ParamStr(0)) + IniFileName;
end;

// Het niveau dat het menu en het welkomstvenster tonen. Wie nog nooit een
// niveau koos (de sleutel ontbreekt in taal.ini) en alles aan heeft staan,
// ziet "Gevorderden (alles)" in plaats van "Eigen keuze": dat is wat er op
// het scherm staat.
function TmainForm.GetoondNiveau: TNiveau;
begin
  Result := FNiveau;
  if (FNiveau = nvEigen) and (not FNiveauBekend) and AllesStaatAan(Box, Grid) then
    Result := nvGevorderden;
end;

// Een niveau kiezen. ABewaar = False: alleen tot Logic afgesloten wordt
// (de vraag bij een paneel met onderdelen van een hoger niveau).
procedure TmainForm.ZetNiveau(N: TNiveau; ABewaar: Boolean);
begin
  // geen onderdeel meer aan de muis: zijn knop kan zo meteen verdwijnen
  Box.AnnuleerNieuwObject;
  // een open instellingenvenster eerst sluiten (en bewaren): het zou anders
  // de oude waarden blijven tonen
  killframes;
  if N = nvEigen then
  begin
    // de eigen keuze uit ini\defaultschakel.ini; eerst alles aan, want een
    // ouder bestand heeft geen rij voor de nieuwere knoppen
    AllesAan(Box);
    LaadBoxsettings;
    Grid.KLogicRun := EigenKLogicRun(ExtractFilePath(ParamStr(0)) + 'ini');
  end
  else
    PasNiveauToe(Box, Grid, N);
  FNiveau := N;
  if ABewaar then
  begin
    FNiveauBekend := True;
    SchrijfNiveau(IniBestand, N);
  end;
  SyncSymbolenCombo;
  Box.Invalidate;
  Grid.Invalidate;
  UpdateNiveauUI;
end;

// menu, venstertitel en welkomstvenster laten zien welk niveau actief is
procedure TmainForm.UpdateNiveauUI;
var
  N, Toon: TNiveau;
begin
  Toon := GetoondNiveau;
  for N := Low(TNiveau) to High(TNiveau) do
    if Assigned(FMNiveauItem[N]) then
      FMNiveauItem[N].Checked := N = Toon;
  if FCaptionBasis = '' then FCaptionBasis := Caption;
  if FNiveau <> nvEigen then
    Caption := FCaptionBasis + '  -  ' +
      MyTr(LogicRunTaal, 'niveau', 'level', 'niveau', 'Stufe') + ': ' + NiveauNaam(LogicRunTaal, FNiveau)
  else
    Caption := FCaptionBasis;
  if Assigned(FWelkom) then
    FWelkom.SetNiveau(NiveauIndex(Toon));
end;

procedure TmainForm.MNiveauClick(Sender: TObject);
begin
  ZetNiveau(TNiveau(TMenuItem(Sender).Tag));
end;

// niveau gekozen in het welkomstvenster (AIndex = plaats in NiveauVolgorde)
procedure TmainForm.WelkomNiveau(AIndex: Integer);
begin
  if (AIndex < Low(NiveauVolgorde)) or (AIndex > High(NiveauVolgorde)) then Exit;
  if NiveauVolgorde[AIndex] <> GetoondNiveau then
    ZetNiveau(NiveauVolgorde[AIndex]);
end;

// Na het openen van een paneel: bevat het onderdelen waarvan de knop pas in
// een hoger niveau staat, dan één keer vragen of die knoppen erbij mogen.
// Het paneel werkt in elk geval; het antwoord geldt tot Logic afgesloten
// wordt (het bewaarde niveau van deze computer verandert niet).
procedure TmainForm.VraagNiveauVoorPaneel;
var
  N: TNiveau;
  Msg: string;
begin
  if not (FNiveau in [nvBasis, nvUitgebreid]) then Exit;
  N := NodigNiveau(Box);
  if (N <= FNiveau) or (N <= FNietVragenTot) then Exit;
  Msg := Format(MyTr(LogicRunTaal,
      'Dit paneel gebruikt onderdelen van het niveau "%s". Het werkt gewoon.',
      'This panel uses components of the level "%s". It works as it is.',
      'Ce panneau utilise des composants du niveau « %s ». Il fonctionne tel quel.',
      'Dieses Panel verwendet Bauteile der Stufe „%s“. Es funktioniert so, wie es ist.'),
      [NiveauNaam(LogicRunTaal, N)]) + LineEnding +
    MyTr(LogicRunTaal,
      'Wil je de knoppen van dat niveau ook in de onderdelenbalk, tot je Logic afsluit?',
      'Do you also want the buttons of that level in the component toolbar, until you close Logic?',
      'Voulez-vous aussi les boutons de ce niveau dans la barre des composants, jusqu''à la fermeture de Logic ?',
      'Möchten Sie die Tasten dieser Stufe auch in der Bauteilleiste, bis Sie Logic schließen?');
  if MessageDlg(Msg, mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    ZetNiveau(N, False)
  else
    FNietVragenTot := N;
end;

{ Welkomstvenster en rondleiding }

// na het opstarten (zodra het hoofdvenster zichtbaar is): het welkomstvenster,
// tenzij het uitgezet is of er een bestand meegegeven is
procedure TmainForm.WelkomBijStart(Data: PtrInt);
var
  Ini: TIniFile;
  Toon: Boolean;
begin
  if (ParamCount > 0) and FileExists(ParamStr(1)) then Exit;
  Ini := TIniFile.Create(ExtractFilePath(ParamStr(0)) + IniFileName);
  try
    Toon := Ini.ReadBool('Settings', 'Welkom', True);
  finally
    Ini.Free;
  end;
  if Toon then ToonWelkom;
end;

procedure TmainForm.ToonWelkom;
var
  Ini: TIniFile;
  K: TWelkomKeuze;
  Toon: Boolean;
begin
  if FRunMode then
  begin
    btSimulate.Down := False;
    btnSimulateClick(nil);
  end;
  if FWelkom = nil then
  begin
    FWelkom := TWelkomForm.CreateWelkom(Self, Taal.Items, Taal.ItemIndex);
    FWelkom.OnTaal := @WelkomTaal;
    FWelkom.OnNiveau := @WelkomNiveau;
  end;
  FWelkom.SetTaal(LogicRunTaal, Taal.ItemIndex);
  // het vinkje volgt wat bewaard is; sluiten met het kruisje is "Leeg paneel"
  Toon := True;
  try
    Ini := TIniFile.Create(IniBestand);
    try
      Toon := Ini.ReadBool('Settings', 'Welkom', True);
    finally
      Ini.Free;
    end;
  except
  end;
  FWelkom.Voorbereid(Toon);
  FWelkom.SetNiveau(NiveauIndex(GetoondNiveau));
  FWelkom.ShowModal;
  K := FWelkom.Keuze;
  // het vinkje "Toon dit venster bij het opstarten" bewaren
  try
    Ini := TIniFile.Create(ExtractFilePath(ParamStr(0)) + IniFileName);
    try
      Ini.WriteBool('Settings', 'Welkom', FWelkom.ToonBijStart);
    finally
      Ini.Free;
    end;
  except
    // map niet schrijfbaar: dan komt het venster gewoon terug
  end;
  case K of
    wkLes1: StartLes1(nil);
    wkRondleiding: StartRondleiding;
    wkLeerpad:
      if Assigned(AppHelpManager) then AppHelpManager.ShowHelpPage('leerpad');
  end;
end;

// taal gekozen in het welkomstvenster: zoals de taalkeuze onderaan
procedure TmainForm.WelkomTaal(AIndex: Integer);
begin
  if (AIndex < 0) or (AIndex >= Taal.Items.Count) or (AIndex = Taal.ItemIndex) then Exit;
  Taal.ItemIndex := AIndex;
  TaalChange(Taal);
  if Assigned(FWelkom) then
    FWelkom.SetTaal(LogicRunTaal, Taal.ItemIndex);
end;

// les 1: het voorbeeld op het paneel en de les in de help
procedure TmainForm.StartLes1(Sender: TObject);
begin
  OpenPanelFromHelp(ExtractFilePath(ParamStr(0)) + 'panels' + PathDelim + 'lessen' + PathDelim +
    'les01-schakelaar-en-lamp.lpl');
  if Assigned(AppHelpManager) then
    AppHelpManager.ShowHelpPage('les01');
end;

procedure TmainForm.MWelkomClick(Sender: TObject);
begin
  ToonWelkom;
end;

procedure TmainForm.StartRondleiding;
begin
  if FRond = nil then
  begin
    FRond := TRondleiding.Create(Self);
    FRond.OnLes1 := @StartLes1;
    FRond.RondStap(Box,
      'Dit is de onderdelenbalk. Klik op een onderdeel en daarna op het paneel om het te plaatsen.' + LineEnding +
        'Vooraan staan de draad, de poorten en de tellers, dan de uitvoer en de voeding: bron, schakelaars, lampen en meters.' + LineEnding +
        'Houd de muis boven een knop om te zien wat het is.',
      'This is the component toolbar. Click a component and then click on the panel to place it.' + LineEnding +
        'First come the wire, the gates and the counters, then the output and the power supply: source, switches, lamps and meters.' + LineEnding +
        'Hold the mouse over a button to see what it is.',
      'Voici la barre des composants. Cliquez sur un composant, puis sur le panneau pour le placer.' + LineEnding +
        'D''abord le fil, les portes et les compteurs, puis la sortie et l''alimentation : source, interrupteurs, lampes et appareils de mesure.' + LineEnding +
        'Laissez la souris sur un bouton pour voir ce que c''est.',
      'Das ist die Bauteilleiste. Klicken Sie auf ein Bauteil und dann auf das Panel, um es zu platzieren.' + LineEnding +
        'Zuerst der Draht, die Gatter und die Zähler, dann die Ausgabe und die Versorgung: Quelle, Schalter, Lampen und Messgeräte.' + LineEnding +
        'Halten Sie die Maus über eine Taste, um zu sehen, was sie ist.');
    FRond.RondStap(Grid,
      'Dit is het paneel: hier bouw je je schakeling. Versleep een onderdeel om het te verplaatsen.' + LineEnding +
        'Een draad leg je met Verbinding in de onderdelenbalk: klik op een aansluitpunt en sleep naar het volgende.',
      'This is the panel: here you build your circuit. Drag a component to move it.' + LineEnding +
        'You lay a wire with Connection in the toolbar: click a terminal and drag to the next one.',
      'Voici le panneau : c''est ici que vous construisez votre circuit. Faites glisser un composant pour le déplacer.' + LineEnding +
        'Un fil se pose avec Connexion dans la barre : cliquez sur une borne et faites glisser jusqu''à la suivante.',
      'Das ist das Panel: Hier bauen Sie Ihre Schaltung. Ziehen Sie ein Bauteil, um es zu verschieben.' + LineEnding +
        'Einen Draht legen Sie mit Verbindung in der Leiste: Klicken Sie auf einen Anschluss und ziehen Sie zum nächsten.');
    FRond.RondStap(btSimulate,
      'Start de simulatie: nu werkt je schakeling. Klik op schakelaars en knoppen en kijk wat de lampen doen.' + LineEnding +
        'Klik nog eens om verder te bouwen.',
      'Start the simulation: now your circuit works. Click switches and buttons and watch what the lamps do.' + LineEnding +
        'Click again to go on building.',
      'Lancez la simulation : votre circuit fonctionne. Cliquez sur les interrupteurs et les boutons et regardez les lampes.' + LineEnding +
        'Cliquez encore pour continuer à construire.',
      'Starten Sie die Simulation: Jetzt arbeitet Ihre Schaltung. Klicken Sie auf Schalter und Taster und sehen Sie, was die Lampen tun.' + LineEnding +
        'Klicken Sie noch einmal, um weiterzubauen.');
    FRond.RondStap(LGPanels1,
      'Paneelkeuze: open een kant-en-klaar paneel of begin een nieuw. Hier vind je ook het welkomstvenster en deze rondleiding terug.' + LineEnding +
        'Onder Niveau kies je hoeveel onderdelen de onderdelenbalk toont: Basis, Uitgebreid of Gevorderden.',
      'Panel choice: open a ready-made panel or start a new one. Here you also find the welcome window and this tour again.' + LineEnding +
        'Under Level you choose how many components the toolbar shows: Basic, Extended or Advanced.',
      'Choix du panneau : ouvrez un panneau tout prêt ou commencez-en un nouveau. Vous y retrouvez aussi la fenêtre de bienvenue et cette visite.' + LineEnding +
        'Sous Niveau, vous choisissez combien de composants la barre affiche : Base, Étendu ou Avancé.',
      'Panelwahl: Öffnen Sie ein fertiges Panel oder beginnen Sie ein neues. Hier finden Sie auch das Willkommensfenster und diesen Rundgang wieder.' + LineEnding +
        'Unter Stufe wählen Sie, wie viele Bauteile die Leiste zeigt: Basis, Erweitert oder Fortgeschritten.');
    FRond.RondStap(btOpenPaneel1,
      'Open een paneel dat je bewaard hebt. In de map lessen staan de voorbeelden van alle lessen.',
      'Open a panel you saved. The folder lessen holds the examples of all lessons.',
      'Ouvrez un panneau enregistré. Le dossier lessen contient les exemples de toutes les leçons.',
      'Öffnen Sie ein gespeichertes Panel. Im Ordner lessen stehen die Beispiele aller Lektionen.');
    FRond.RondStap(btnSavePanel1,
      'Bewaar je schakeling in een bestand, zodat je later verder kunt.',
      'Save your circuit to a file, so you can continue later.',
      'Enregistrez votre circuit dans un fichier pour continuer plus tard.',
      'Speichern Sie Ihre Schaltung in einer Datei, damit Sie später weitermachen können.');
    FRond.RondStap(Panel2,
      'Hulpmiddelen voor het paneel: een onderdeel of alle draden verwijderen, het raster en de hulplijnen, en de instellingen.',
      'Tools for the panel: delete a component or all wires, the grid and the guidelines, and the settings.',
      'Outils du panneau : supprimer un composant ou tous les fils, la grille et les repères, et les réglages.',
      'Werkzeuge für das Panel: ein Bauteil oder alle Drähte löschen, Raster und Hilfslinien, und die Einstellungen.');
    FRond.RondStap(brInfo1,
      'De help, met het leerpad: lessen van de eerste schakeling tot magnetisme.' + LineEnding +
        'Druk ook op F1 met de muis boven een onderdeel of knop: dan krijg je uitleg over dat ding.',
      'The help, with the learning path: lessons from the first circuit to magnetism.' + LineEnding +
        'Also press F1 with the mouse over a component or button: you get an explanation of that item.',
      'L''aide, avec le parcours : des leçons du premier circuit au magnétisme.' + LineEnding +
        'Appuyez aussi sur F1, la souris sur un composant ou un bouton : vous obtenez une explication.',
      'Die Hilfe mit dem Lernpfad: Lektionen von der ersten Schaltung bis zum Magnetismus.' + LineEnding +
        'Drücken Sie auch F1 mit der Maus über einem Bauteil oder einer Taste: Dann bekommen Sie eine Erklärung dazu.');
    FRond.RondStap(Taal,
      'Hier kies je de taal. Klaar! Begin met les 1 om je eerste schakeling te bouwen.',
      'Here you choose the language. Done! Start with lesson 1 to build your first circuit.',
      'Ici, vous choisissez la langue. Terminé ! Commencez la leçon 1 pour construire votre premier circuit.',
      'Hier wählen Sie die Sprache. Fertig! Beginnen Sie mit Lektion 1, um Ihre erste Schaltung zu bauen.');
  end;
  FRond.Start(LogicRunTaal);
end;

end.
