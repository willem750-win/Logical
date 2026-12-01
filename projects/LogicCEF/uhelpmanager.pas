unit uHelpManager;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Controls, Forms, Dialogs, uLangPo;

type
  THelpDisplayMode = (hdmMessage, hdmHTML);
  THelpOpenFileEvent = procedure(const AFileName: string) of object;
  THelpTextEvent = function(const AKeyword, ABTaal: string): string of object;

  { TAppHelpManager }

  TAppHelpManager = class(TComponent)
  private
    FHelpPath: string;
    FDisplayMode: THelpDisplayMode;
    FBTaal: string;
    FOnGetHelpText: THelpTextEvent;
    FOnOpenHelpFile: THelpOpenFileEvent;

    function SafeLower(const S: string): string;
    function LangFolder: string;
    function HelpPageForKeyword(const AKeyword: string; out AAnchor: string): string;
    function BuildHelpPageFileName(const APage: string): string;
    function BuildHelpBaseFileName: string;
    function BuildHelpTarget(const AKeyword: string): string;
    function GetBuiltInHelpText(const AKeyword, ABTaal: string): string;
    function FindNearestHelpControl(AControl: TControl): TControl;
  public
    constructor Create(AOwner: TComponent); override;

    procedure ShowHelpForControl(AControl: TControl);
    procedure ShowHelpForObject(AObject: TObject);
    procedure ShowHelpForKeyword(const AKeyword: string);
    procedure ShowTableOfContents;
    // een helppagina (zonder .html) in de taal van nu, bv. les01 of leerpad
    procedure ShowHelpPage(const APage: string);

    procedure RegisterDefaultKeyword(AControl: TControl);
    procedure RegisterDefaultKeywords(AParent: TWinControl);

    property BTaal: string read FBTaal write FBTaal;
  published
    property HelpPath: string read FHelpPath write FHelpPath;
    property DisplayMode: THelpDisplayMode read FDisplayMode write FDisplayMode;
    property OnGetHelpText: THelpTextEvent read FOnGetHelpText write FOnGetHelpText;
    property OnOpenHelpFile: THelpOpenFileEvent read FOnOpenHelpFile write FOnOpenHelpFile;
  end;

function TrHelp(const ABTaal, NLText, ENText, FRText, DEText: string): string;
procedure AssignHelpRecursive(AParent: TWinControl);
procedure ShowAppHelpForControl(AControl: TControl);
procedure ShowAppHelpForObject(AObject: TObject);

var
  AppHelpManager: TAppHelpManager = nil;

implementation

function TrHelp(const ABTaal, NLText, ENText, FRText, DEText: string): string;
begin
  if SameText(ABTaal, 'NL') then
    Result := NLText
  else if SameText(ABTaal, 'ENG') then
    Result := PoTr(ENText)   // of een extra taal (uLangPo)
  else if SameText(ABTaal, 'FR') then
    Result := FRText
  else if SameText(ABTaal, 'DU') then
    Result := DEText
  else
    Result := PoTr(ENText);
end;

{ TAppHelpManager }

constructor TAppHelpManager.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FHelpPath := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)) + 'help');
  FDisplayMode := hdmHTML;
  FBTaal := 'NL';
end;

function TAppHelpManager.SafeLower(const S: string): string;
begin
  Result := LowerCase(Trim(S));
end;

// De help staat per taal in een eigen map: help\nl, help\en, help\fr, help\de.
function TAppHelpManager.LangFolder: string;
begin
  // extra taal (uLangPo): eigen help als die er is (help\it ...), anders Engels
  if PoActive and DirectoryExists(IncludeTrailingPathDelimiter(FHelpPath) + PoCode) then
    Result := PoCode
  else if SameText(FBTaal, 'ENG') then
    Result := 'en'
  else if SameText(FBTaal, 'FR') then
    Result := 'fr'
  else if SameText(FBTaal, 'DU') then
    Result := 'de'
  else
    Result := 'nl';

  // Valt terug op Nederlands als de vertaling (nog) ontbreekt.
  if not DirectoryExists(IncludeTrailingPathDelimiter(FHelpPath) + Result) then
    Result := 'nl';
end;

// Koppelt een HelpKeyword aan een helppagina en een anker op die pagina.
function TAppHelpManager.HelpPageForKeyword(const AKeyword: string;
  out AAnchor: string): string;
var
  K: string;
begin
  K := SafeLower(AKeyword);
  AAnchor := K;

  case K of
    'raster', 'grid':
      begin Result := 'paneel'; AAnchor := 'raster'; end;
    'richtlijnen', 'kader', 'titel', 'paneelkeuze', 'opslaan':
      Result := 'paneel';
    'openen':
      begin Result := 'paneel'; AAnchor := 'opslaan'; end;
    'schermkopie', 'info', 'afsluiten', 'browser', 'draden', 'sbutton1',
    'ongedaan', 'opnieuw':
      Result := 'knoppen';
    'logicbox':
      Result := 'onderdelenbalk';
    'button', 'drukknop':
      begin Result := 'invoer'; AAnchor := 'drukknop'; end;
    'schakelaar', 'dipswitch', 'puls', 'sensor', 'warm':
      Result := 'invoer';
    'logic':
      begin Result := 'verwerking'; AAnchor := 'poorten'; end;
    'teller', 'geheugen', 'stappenteller', 'stopwatch', 'flipflop':
      Result := 'verwerking';
    'lamp', 'relais', 'schakelrelais', 'zoemer', 'display':
      Result := 'uitvoer';
    'motor':
      begin Result := 'uitvoer'; AAnchor := 'motor'; end;
    'eindschakelaar':
      begin Result := 'invoer'; AAnchor := 'eindschakelaar'; end;
    'wagen':
      begin Result := 'uitvoer'; AAnchor := 'wagen'; end;
    'muziek':
      begin Result := 'uitvoer'; AAnchor := 'muziek'; end;
    'verkeerslicht':
      begin Result := 'uitvoer'; AAnchor := 'verkeerslicht'; end;
    'slagboom':
      begin Result := 'uitvoer'; AAnchor := 'slagboom'; end;
    'persoon':
      begin Result := 'uitvoer'; AAnchor := 'persoon'; end;
    'voeding', 'rail':
      begin Result := 'voeding'; AAnchor := 'rails'; end;
    'meter':
      begin Result := 'voeding'; AAnchor := 'voltmeter'; end;
    'bron':
      begin Result := 'voeding'; AAnchor := 'bron'; end;
    'zekering':
      begin Result := 'voeding'; AAnchor := 'zekering'; end;
    'ampmeter':
      begin Result := 'voeding'; AAnchor := 'ampmeter'; end;
    'wattmeter':
      begin Result := 'voeding'; AAnchor := 'wattmeter'; end;
    'weerstand':
      begin Result := 'voeding'; AAnchor := 'weerstand'; end;
    'lamp2', 'schakelaar2', 'voltmeter2':
      begin Result := 'voeding'; AAnchor := 'serie'; end;
    'led2':
      begin Result := 'voeding'; AAnchor := 'led'; end;
    'condensator':
      begin Result := 'voeding'; AAnchor := 'condensator'; end;
    'potmeter':
      begin Result := 'voeding'; AAnchor := 'potmeter'; end;
    'diode':
      begin Result := 'voeding'; AAnchor := 'diode'; end;
    'wisselbron':
      begin Result := 'voeding'; AAnchor := 'wisselbron'; end;
    'ldr':
      begin Result := 'voeding'; AAnchor := 'ldr'; end;
    'ntc':
      begin Result := 'voeding'; AAnchor := 'ntc'; end;
    'magnetisme':
      begin Result := 'voeding'; AAnchor := 'magnetisme'; end;
    'board':
      begin Result := 'board'; AAnchor := ''; end;
    'k8055':
      begin Result := 'k8055'; AAnchor := ''; end;
    'transistor':
      begin Result := 'voeding'; AAnchor := 'transistor'; end;
    'zoemer2':
      begin Result := 'voeding'; AAnchor := 'zoemer2'; end;
    'relais2':
      begin Result := 'voeding'; AAnchor := 'relais2'; end;
    'stappenmotor':
      begin Result := 'voeding'; AAnchor := 'stappenmotor'; end;
    'servo':
      begin Result := 'voeding'; AAnchor := 'servo'; end;
    'ventilator':
      begin Result := 'voeding'; AAnchor := 'ventilator'; end;
    'hoeksensor':
      begin Result := 'voeding'; AAnchor := 'hoeksensor'; end;
    'transportband':
      begin Result := 'voeding'; AAnchor := 'transportband'; end;
    'inductiesensor':
      begin Result := 'voeding'; AAnchor := 'inductiesensor'; end;
    'wisselschakelaar':
      begin Result := 'voeding'; AAnchor := 'wisselschakelaar'; end;
    'puls2':
      begin Result := 'voeding'; AAnchor := 'puls2'; end;
    'dip2':
      begin Result := 'voeding'; AAnchor := 'dip2'; end;
    'scoop':
      begin Result := 'voeding'; AAnchor := 'scoop'; end;
    'statusbalk':
      begin Result := 'paneel'; AAnchor := 'statusbalk'; end;
    'connector':
      Result := 'verbindingen';
    'delete_selected':
      begin Result := 'objecten'; AAnchor := 'verwijderen'; end;
    'simulate':
      Result := 'simulatie';
    'settings', 'taal':
      Result := 'instellingen';
    'logicrun':
      begin Result := 'logicrun'; AAnchor := ''; end;
    'waarheidstabel':
      begin Result := 'waarheidstabel'; AAnchor := ''; end;
    'tijddiagram':
      begin Result := 'tijddiagram'; AAnchor := ''; end;
    'oefeningen':
      begin Result := 'oefeningen'; AAnchor := ''; end;
    'loep':
      begin Result := 'knoppen'; AAnchor := 'loep'; end;
  else
    begin Result := 'index'; AAnchor := ''; end;
  end;
end;

function TAppHelpManager.BuildHelpPageFileName(const APage: string): string;
begin
  Result := IncludeTrailingPathDelimiter(FHelpPath) + LangFolder + PathDelim +
    APage + '.html';
end;

function TAppHelpManager.BuildHelpBaseFileName: string;
begin
  Result := BuildHelpPageFileName('index');
end;

function TAppHelpManager.BuildHelpTarget(const AKeyword: string): string;
var
  Anchor: string;
begin
  Result := BuildHelpPageFileName(HelpPageForKeyword(AKeyword, Anchor));
  if Anchor <> '' then
    Result := Result + '#' + Anchor;
end;

function TAppHelpManager.FindNearestHelpControl(AControl: TControl): TControl;
begin
  Result := AControl;
  while Assigned(Result) do
  begin
    if Trim(Result.HelpKeyword) <> '' then
      Exit;
    Result := Result.Parent;
  end;
end;

function TAppHelpManager.GetBuiltInHelpText(const AKeyword, ABTaal: string): string;
begin
  case SafeLower(AKeyword) of
    'button':
      Result := TrHelp(ABTaal,
        'Knop / Schakelaar'#13#10#13#10 +
        '- Simuleert een binaire invoer of uitgang.'#13#10 +
        '- Linkermuisknop wijzigt meestal de status.'#13#10 +
        '- Rechtermuisknop opent extra instellingen.'#13#10 +
        '- Naam en status kunnen in de statusbalk getoond worden.',
        'Button / Switch'#13#10#13#10 +
        '- Simulates a binary input or output.'#13#10 +
        '- Left mouse click usually changes the state.'#13#10 +
        '- Right mouse click opens extra settings.'#13#10 +
        '- Name and state can be shown in the status bar.',
        'Bouton / Interrupteur'#13#10#13#10 +
        '- Simule une entrée ou sortie binaire.'#13#10 +
        '- Le clic gauche change généralement l''état.'#13#10 +
        '- Le clic droit ouvre des réglages supplémentaires.'#13#10 +
        '- Le nom et l''état peuvent être affichés dans la barre d''état.',
        'Schalter / Taster'#13#10#13#10 +
        '- Simuliert einen binären Ein- oder Ausgang.'#13#10 +
        '- Linksklick ändert normalerweise den Zustand.'#13#10 +
        '- Rechtsklick öffnet zusätzliche Einstellungen.'#13#10 +
        '- Name und Zustand können in der Statusleiste angezeigt werden.');

    'schakelaar':
      Result := TrHelp(ABTaal,
        'Schakelaar'#13#10#13#10 +
        '- Simuleert een aan/uit schakelaar.'#13#10 +
        '- Kan geselecteerd en bediend worden.'#13#10 +
        '- Naam en status kunnen in de statusbalk getoond worden.',
        'Switch'#13#10#13#10 +
        '- Simulates an on/off switch.'#13#10 +
        '- Can be selected and operated.'#13#10 +
        '- Name and state can be shown in the status bar.',
        'Interrupteur'#13#10#13#10 +
        '- Simule un interrupteur marche/arrêt.'#13#10 +
        '- Peut être sélectionné et commandé.'#13#10 +
        '- Le nom et l''état peuvent être affichés dans la barre d''état.',
        'Schalter'#13#10#13#10 +
        '- Simuliert einen Ein/Aus-Schalter.'#13#10 +
        '- Kann ausgewählt und bedient werden.'#13#10 +
        '- Name und Zustand können in der Statusleiste angezeigt werden.');

    'logic':
      Result := TrHelp(ABTaal,
        'Logica-blok'#13#10#13#10 +
        '- Verwerkt ingangen volgens een logische functie.'#13#10 +
        '- Ondersteunde functies zijn bijvoorbeeld AND, OR en NOT.'#13#10 +
        '- De gekozen functie kan in statusbalk of hint getoond worden.',
        'Logic block'#13#10#13#10 +
        '- Processes inputs according to a logic function.'#13#10 +
        '- Supported functions may include AND, OR and NOT.'#13#10 +
        '- The selected function can be shown in the status bar or hint.',
        'Bloc logique'#13#10#13#10 +
        '- Traite les entrées selon une fonction logique.'#13#10 +
        '- Les fonctions prises en charge incluent par exemple AND, OR et NOT.'#13#10 +
        '- La fonction choisie peut être affichée dans la barre d''état ou l''info-bulle.',
        'Logikblock'#13#10#13#10 +
        '- Verarbeitet Eingänge entsprechend einer logischen Funktion.'#13#10 +
        '- Unterstützte Funktionen sind z. B. AND, OR und NOT.'#13#10 +
        '- Die gewählte Funktion kann in Statusleiste oder Hinweis angezeigt werden.');

    'voeding', 'rail':
      Result := TrHelp(ABTaal,
        'Voedingsrail'#13#10#13#10 +
        '- + rail: invoer rechts inpluggen; de spanning komt van de bron.'#13#10 +
        '- - rail (massa): uitvoer links inpluggen.'#13#10 +
        '- Midden slepen = verplaatsen, uiteinde slepen = langer/korter.',
        'Power rail'#13#10#13#10 +
        '- + rail: plug inputs in on the right; the voltage comes from the source.'#13#10 +
        '- - rail (ground): plug outputs in on the left.'#13#10 +
        '- Drag the middle to move, drag an end to resize.',
        'Rail d''alimentation'#13#10#13#10 +
        '- Rail + : brancher les entrées à droite ; la tension vient de la source.'#13#10 +
        '- Rail - (masse) : brancher les sorties à gauche.'#13#10 +
        '- Glisser le milieu pour déplacer, une extrémité pour redimensionner.',
        'Versorgungsschiene'#13#10#13#10 +
        '- + Schiene: Eingänge rechts anstecken; die Spannung kommt von der Quelle.'#13#10 +
        '- - Schiene (Masse): Ausgänge links anstecken.'#13#10 +
        '- Mitte ziehen = verschieben, Ende ziehen = verlängern/kürzen.');

    'bron':
      Result := TrHelp(ABTaal,
        'Bron (accu)'#13#10#13#10 +
        '- Schuifregelaar: 0 tot 12 V in stappen van 0,5 V.'#13#10 +
        '- + met een draad naar de + rail, - naar de - rail.'#13#10 +
        '- Rechtsklik: inwendige weerstand.',
        'Source (battery)'#13#10#13#10 +
        '- Slider: 0 to 12 V in steps of 0.5 V.'#13#10 +
        '- + with a wire to the + rail, - to the - rail.'#13#10 +
        '- Right-click: internal resistance.',
        'Source (batterie)'#13#10#13#10 +
        '- Curseur : 0 à 12 V par pas de 0,5 V.'#13#10 +
        '- + avec un fil vers le rail +, - vers le rail -.'#13#10 +
        '- Clic droit : résistance interne.',
        'Quelle (Akku)'#13#10#13#10 +
        '- Schieberegler: 0 bis 12 V in Schritten von 0,5 V.'#13#10 +
        '- + mit einem Draht an die + Schiene, - an die - Schiene.'#13#10 +
        '- Rechtsklick: Innenwiderstand.');

    'zekering':
      Result := TrHelp(ABTaal,
        'Zekering'#13#10#13#10 +
        '- In serie tussen de bron en de + rail.'#13#10 +
        '- Smelt bij te veel stroom.'#13#10 +
        '- Rechtsklik: nominale stroom, zekering vervangen.',
        'Fuse'#13#10#13#10 +
        '- In series between the source and the + rail.'#13#10 +
        '- Blows when the current is too high.'#13#10 +
        '- Right-click: rated current, replace fuse.',
        'Fusible'#13#10#13#10 +
        '- En série entre la source et le rail +.'#13#10 +
        '- Fond si le courant est trop fort.'#13#10 +
        '- Clic droit : courant nominal, remplacer le fusible.',
        'Sicherung'#13#10#13#10 +
        '- In Reihe zwischen Quelle und + Schiene.'#13#10 +
        '- Brennt bei zu hohem Strom durch.'#13#10 +
        '- Rechtsklick: Nennstrom, Sicherung ersetzen.');

    'ampmeter':
      Result := TrHelp(ABTaal,
        'Milliampèremeter'#13#10#13#10 +
        '- In serie tussen de bron en de + rail.'#13#10 +
        '- Toont de stroom die de schakeling verbruikt.',
        'Milliammeter'#13#10#13#10 +
        '- In series between the source and the + rail.'#13#10 +
        '- Shows the current the circuit uses.',
        'Milliampèremètre'#13#10#13#10 +
        '- En série entre la source et le rail +.'#13#10 +
        '- Affiche le courant consommé par le circuit.',
        'Milliamperemeter'#13#10#13#10 +
        '- In Reihe zwischen Quelle und + Schiene.'#13#10 +
        '- Zeigt den Strom, den die Schaltung verbraucht.');

    'wattmeter':
      Result := TrHelp(ABTaal,
        'Wattmeter'#13#10#13#10 +
        '- In serie, zoals een milliampèremeter.'#13#10 +
        '- Toont het vermogen P = U x I van alles wat achter de meter hangt.',
        'Wattmeter'#13#10#13#10 +
        '- In series, like a milliammeter.'#13#10 +
        '- Shows the power P = U x I of everything after the meter.',
        'Wattmètre'#13#10#13#10 +
        '- En série, comme un milliampèremètre.'#13#10 +
        '- Affiche la puissance P = U x I de tout ce qui est après le wattmètre.',
        'Wattmeter'#13#10#13#10 +
        '- In Reihe, wie ein Milliamperemeter.'#13#10 +
        '- Zeigt die Leistung P = U x I von allem, was hinter dem Messgerät hängt.');

    'weerstand':
      Result := TrHelp(ABTaal,
        'Weerstand (contact)'#13#10#13#10 +
        '- In serie in de voedingsleiding: spanningsval U = I x R.'#13#10 +
        '- Goed contact 0,05 ohm, lange dunne draad 1 ohm, slecht contact 2 ohm, verbrand contact 10 ohm.'#13#10 +
        '- Meet de spanningsval met een voltmeter over de twee klemmen.'#13#10 +
        '- Rechtsklik: soort kiezen.',
        'Resistance (contact)'#13#10#13#10 +
        '- In series in the supply line: voltage drop U = I x R.'#13#10 +
        '- Good contact 0.05 ohm, long thin wire 1 ohm, poor contact 2 ohm, burnt contact 10 ohm.'#13#10 +
        '- Measure the voltage drop with a voltmeter across both terminals.'#13#10 +
        '- Right-click: choose the kind.',
        'Résistance (contact)'#13#10#13#10 +
        '- En série dans la ligne d''alimentation : chute de tension U = I x R.'#13#10 +
        '- Bon contact 0,05 ohm, long fil fin 1 ohm, mauvais contact 2 ohm, contact brûlé 10 ohm.'#13#10 +
        '- Mesurez la chute de tension avec un voltmètre entre les deux bornes.'#13#10 +
        '- Clic droit : choisir le type.',
        'Widerstand (Kontakt)'#13#10#13#10 +
        '- In Reihe in der Versorgungsleitung: Spannungsabfall U = I x R.'#13#10 +
        '- Guter Kontakt 0,05 Ohm, langer dünner Draht 1 Ohm, schlechter Kontakt 2 Ohm, verbrannter Kontakt 10 Ohm.'#13#10 +
        '- Messen Sie den Spannungsabfall mit einem Voltmeter über beide Klemmen.'#13#10 +
        '- Rechtsklick: Art wählen.');

    'meter':
      Result := TrHelp(ABTaal,
        'Voltmeter'#13#10#13#10 +
        '- Toont de spanning op de + tegenover de massa.'#13#10 +
        '- + via een draad of ingeplugd op een + rail.',
        'Voltmeter'#13#10#13#10 +
        '- Shows the voltage on the + against ground.'#13#10 +
        '- + via a wire or plugged onto a + rail.',
        'Voltmètre'#13#10#13#10 +
        '- Affiche la tension sur le + par rapport à la masse.'#13#10 +
        '- + par un fil ou branché sur un rail +.',
        'Voltmeter'#13#10#13#10 +
        '- Zeigt die Spannung am + gegen Masse.'#13#10 +
        '- + über einen Draht oder an eine + Schiene gesteckt.');

    'connector':
      Result := TrHelp(ABTaal,
        'Connector / Draad'#13#10#13#10 +
        '- Verbindt objecten met elkaar.'#13#10 +
        '- Kan geselecteerd worden voor bewerking of verwijderen.'#13#10 +
        '- Popupmenu kan extra acties bevatten.',
        'Connector / Wire'#13#10#13#10 +
        '- Connects objects together.'#13#10 +
        '- Can be selected for editing or deleting.'#13#10 +
        '- Popup menu may contain extra actions.',
        'Connecteur / Fil'#13#10#13#10 +
        '- Relie des objets entre eux.'#13#10 +
        '- Peut être sélectionné pour modification ou suppression.'#13#10 +
        '- Le menu contextuel peut contenir des actions supplémentaires.',
        'Verbinder / Draht'#13#10#13#10 +
        '- Verbindet Objekte miteinander.'#13#10 +
        '- Kann zum Bearbeiten oder Löschen ausgewählt werden.'#13#10 +
        '- Das Kontextmenü kann zusätzliche Aktionen enthalten.');

    'sensor':
      Result := TrHelp(ABTaal,
        'Sensor'#13#10#13#10 +
        '- Stelt een detectie- of invoercomponent voor.'#13#10 +
        '- Geeft meestal een binaire toestand door.',
        'Sensor'#13#10#13#10 +
        '- Represents a detection or input component.'#13#10 +
        '- Usually provides a binary state.',
        'Capteur'#13#10#13#10 +
        '- Représente un composant de détection ou d''entrée.'#13#10 +
        '- Fournit généralement un état binaire.',
        'Sensor'#13#10#13#10 +
        '- Stellt eine Erkennungs- oder Eingabekomponente dar.'#13#10 +
        '- Liefert normalerweise einen binären Zustand.');

    'warm':
      Result := TrHelp(ABTaal,
        'Verwarming / Warm-element'#13#10#13#10 +
        '- Stelt een warmte-uitgang of warmtesymbool voor.',
        'Heating / Warm element'#13#10#13#10 +
        '- Represents a heating output or warm symbol.',
        'Chauffage / Élément chaud'#13#10#13#10 +
        '- Représente une sortie de chauffage ou un symbole thermique.',
        'Heizung / Wärmeelement'#13#10#13#10 +
        '- Stellt einen Heizausgang oder ein Wärmesymbol dar.');

    'puls':
      Result := TrHelp(ABTaal,
        'Puls'#13#10#13#10 +
        '- Genereert of toont een tijdelijke puls.'#13#10 +
        '- Handig voor triggers of testsignalen.',
        'Pulse'#13#10#13#10 +
        '- Generates or shows a temporary pulse.'#13#10 +
        '- Useful for triggers or test signals.',
        'Impulsion'#13#10#13#10 +
        '- Génère ou affiche une impulsion temporaire.'#13#10 +
        '- Utile pour les déclencheurs ou signaux de test.',
        'Impuls'#13#10#13#10 +
        '- Erzeugt oder zeigt einen temporären Impuls.'#13#10 +
        '- Nützlich für Trigger oder Testsignale.');

    'dipswitch':
      Result := TrHelp(ABTaal,
        'DIP-switch'#13#10#13#10 +
        '- Laat meerdere vaste binaire instellingen toe.',
        'DIP switch'#13#10#13#10 +
        '- Allows multiple fixed binary settings.',
        'Commutateur DIP'#13#10#13#10 +
        '- Permet plusieurs réglages binaires fixes.',
        'DIP-Schalter'#13#10#13#10 +
        '- Ermöglicht mehrere feste binäre Einstellungen.');

    'grid':
      Result := TrHelp(ABTaal,
        'Raster / Grid'#13#10#13#10 +
        '- Ondersteunt objectplaatsing, selectie en kadertekenen.'#13#10 +
        '- Kan SnapToGrid, hulplijnen en rulers gebruiken.'#13#10 +
        '- Titel en werkgebied kunnen apart behandeld worden.',
        'Grid'#13#10#13#10 +
        '- Supports object placement, selection and frame drawing.'#13#10 +
        '- Can use SnapToGrid, guide lines and rulers.'#13#10 +
        '- Title and work area can be handled separately.',
        'Grille'#13#10#13#10 +
        '- Prend en charge le placement d''objets, la sélection et le dessin de cadre.'#13#10 +
        '- Peut utiliser SnapToGrid, des guides et des règles.'#13#10 +
        '- Le titre et la zone de travail peuvent être gérés séparément.',
        'Raster'#13#10#13#10 +
        '- Unterstützt Objektplatzierung, Auswahl und Rahmenzeichnen.'#13#10 +
        '- Kann SnapToGrid, Hilfslinien und Lineale verwenden.'#13#10 +
        '- Titel und Arbeitsbereich können getrennt behandelt werden.');
  else
    Result := TrHelp(ABTaal,
      'Geen specifieke help gevonden voor keyword: ' + AKeyword + #13#10#13#10 +
      'Verwachte helppagina:'#13#10 + BuildHelpTarget(AKeyword),
      'No specific help found for keyword: ' + AKeyword + #13#10#13#10 +
      'Expected help page:'#13#10 + BuildHelpTarget(AKeyword),
      'Aucune aide spécifique trouvée pour le mot-clé : ' + AKeyword + #13#10#13#10 +
      'Page d''aide attendue :'#13#10 + BuildHelpTarget(AKeyword),
      'Keine spezifische Hilfe für Schlüsselwort gefunden: ' + AKeyword + #13#10#13#10 +
      'Erwartete Hilfeseite:'#13#10 + BuildHelpTarget(AKeyword));
  end;
end;

procedure TAppHelpManager.ShowHelpForKeyword(const AKeyword: string);
var
  FN, S: string;
begin
  if Trim(AKeyword) = '' then
  begin
    MessageDlg('Help',
      TrHelp(FBTaal,
        'Geen HelpKeyword ingesteld.',
        'No HelpKeyword assigned.',
        'Aucun HelpKeyword défini.',
        'Kein HelpKeyword gesetzt.'),
      mtInformation, [mbOK], 0);
    Exit;
  end;

  FN := BuildHelpPageFileName(HelpPageForKeyword(AKeyword, S));

  if (FDisplayMode = hdmHTML) and FileExists(FN) then
  begin
    if Assigned(FOnOpenHelpFile) then
      FOnOpenHelpFile(BuildHelpTarget(AKeyword))
    else
      MessageDlg('Help',
        TrHelp(FBTaal,
          'Geen interne help-handler gekoppeld.'#13#10 + BuildHelpTarget(AKeyword),
          'No internal help handler assigned.'#13#10 + BuildHelpTarget(AKeyword),
          'Aucun gestionnaire d''aide interne défini.'#13#10 + BuildHelpTarget(AKeyword),
          'Kein interner Hilfe-Handler zugewiesen.'#13#10 + BuildHelpTarget(AKeyword)),
        mtInformation, [mbOK], 0);
    Exit;
  end;

  if Assigned(FOnGetHelpText) then
    S := FOnGetHelpText(AKeyword, FBTaal)
  else
    S := '';

  if Trim(S) = '' then
    S := GetBuiltInHelpText(AKeyword, FBTaal);

  MessageDlg('Help: ' + AKeyword, S, mtInformation, [mbOK], 0);
end;

procedure TAppHelpManager.ShowHelpForControl(AControl: TControl);
var
  C: TControl;
begin
  if not Assigned(AControl) then
  begin
    ShowTableOfContents;
    Exit;
  end;

  // Onderdelen worden pas tijdens het werken op het paneel gezet en hebben
  // dan nog geen HelpKeyword: die eerst toekennen.
  RegisterDefaultKeyword(AControl);

  C := FindNearestHelpControl(AControl);

  if Assigned(C) and (Trim(C.HelpKeyword) <> '') then
    ShowHelpForKeyword(C.HelpKeyword)
  else
    ShowTableOfContents;
end;

procedure TAppHelpManager.ShowHelpForObject(AObject: TObject);
begin
  if not Assigned(AObject) then
  begin
    ShowTableOfContents;
    Exit;
  end;

  if AObject is TControl then
    ShowHelpForControl(TControl(AObject))
  else
    ShowTableOfContents;
end;

procedure TAppHelpManager.ShowHelpPage(const APage: string);
var
  FN: string;
begin
  FN := BuildHelpPageFileName(APage);
  if FileExists(FN) and Assigned(FOnOpenHelpFile) then
    FOnOpenHelpFile(FN)
  else
    ShowTableOfContents;
end;

procedure TAppHelpManager.ShowTableOfContents;
var
  FN: string;
begin
  FN := BuildHelpBaseFileName;

  if (FDisplayMode = hdmHTML) and FileExists(FN) then
  begin
    if Assigned(FOnOpenHelpFile) then
      FOnOpenHelpFile(FN)
    else
      MessageDlg('Help',
        TrHelp(FBTaal,
          'Geen interne help-handler gekoppeld.'#13#10 + FN,
          'No internal help handler assigned.'#13#10 + FN,
          'Aucun gestionnaire d''aide interne défini.'#13#10 + FN,
          'Kein interner Hilfe-Handler zugewiesen.'#13#10 + FN),
        mtInformation, [mbOK], 0);
  end
  else
    MessageDlg('Help',
      TrHelp(FBTaal,
        'Inhoudsopgave niet gevonden.'#13#10 + FN,
        'Table of contents not found.'#13#10 + FN,
        'Table des matières introuvable.'#13#10 + FN,
        'Inhaltsverzeichnis nicht gefunden.'#13#10 + FN),
      mtInformation, [mbOK], 0);
end;

procedure TAppHelpManager.RegisterDefaultKeyword(AControl: TControl);
var
  CN: string;
begin
  if not Assigned(AControl) then Exit;
  if Trim(AControl.HelpKeyword) <> '' then Exit;

  CN := LowerCase(AControl.ClassName);

  case CN of
    'tjansimbutton':    AControl.HelpKeyword := 'button';
    'tjansimknop':      AControl.HelpKeyword := 'schakelaar';
    'tjandipswitsh':    AControl.HelpKeyword := 'dipswitch';
    'tjansimpuls':      AControl.HelpKeyword := 'puls';
    'tjansimsensor':    AControl.HelpKeyword := 'sensor';
    'tjansimwarm':      AControl.HelpKeyword := 'warm';
    'tjanlogic':        AControl.HelpKeyword := 'logic';
    'tjanteller':       AControl.HelpKeyword := 'teller';
    'tjanmemory':       AControl.HelpKeyword := 'geheugen';
    'tjansimlight':     AControl.HelpKeyword := 'lamp';
    'tjansimrelais':    AControl.HelpKeyword := 'relais';
    'tjanschakelrelais': AControl.HelpKeyword := 'schakelrelais';
    'tjansimbuzzer':    AControl.HelpKeyword := 'zoemer';
    'tjandisplay':      AControl.HelpKeyword := 'display';
    'tjanmeter':        AControl.HelpKeyword := 'meter';
    'tjanrail':         AControl.HelpKeyword := 'voeding';
    'tjanbron':         AControl.HelpKeyword := 'bron';
    'tjanzekering':     AControl.HelpKeyword := 'zekering';
    'tjanampmeter':     AControl.HelpKeyword := 'ampmeter';
    'tjanwattmeter':    AControl.HelpKeyword := 'wattmeter';
    'tjanweerstand':    AControl.HelpKeyword := 'weerstand';
    'tjanconnector':    AControl.HelpKeyword := 'connector';
    'tjansimlogicbox':  AControl.HelpKeyword := 'logicbox';
    'tjangrids':        AControl.HelpKeyword := 'grid';
    'tjanlogicrun':     AControl.HelpKeyword := 'logicrun';
    'tjansimmotor':     AControl.HelpKeyword := 'motor';
    'tjansimpersoon':   AControl.HelpKeyword := 'persoon';
    'tjansimwagen':     AControl.HelpKeyword := 'wagen';
    'tjansimmuziek':    AControl.HelpKeyword := 'muziek';
    'tjansimverkeerslicht': AControl.HelpKeyword := 'verkeerslicht';
    'tjansimslagboom': AControl.HelpKeyword := 'slagboom';
    'tjansimeindschakelaar': AControl.HelpKeyword := 'eindschakelaar';
    'tjansimstappenteller': AControl.HelpKeyword := 'stappenteller';
    'tjansimstopwatch': AControl.HelpKeyword := 'stopwatch';
    'tjansimflipflop': AControl.HelpKeyword := 'flipflop';
  end;
end;

procedure TAppHelpManager.RegisterDefaultKeywords(AParent: TWinControl);
var
  i: Integer;
  C: TControl;
begin
  if not Assigned(AParent) then Exit;

  for i := 0 to AParent.ControlCount - 1 do
  begin
    C := AParent.Controls[i];
    RegisterDefaultKeyword(C);

    if C is TWinControl then
      RegisterDefaultKeywords(TWinControl(C));
  end;
end;

procedure AssignHelpRecursive(AParent: TWinControl);
begin
  if Assigned(AppHelpManager) then
    AppHelpManager.RegisterDefaultKeywords(AParent);
end;

procedure ShowAppHelpForControl(AControl: TControl);
begin
  if Assigned(AppHelpManager) then
    AppHelpManager.ShowHelpForControl(AControl);
end;

procedure ShowAppHelpForObject(AObject: TObject);
begin
  if Assigned(AppHelpManager) then
    AppHelpManager.ShowHelpForObject(AObject);
end;

end.
