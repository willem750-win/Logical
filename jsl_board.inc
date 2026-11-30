{ jsl_board.inc - onderdelen voor een echt Arduino-board (via USB en Firmata):
  TjanBoardIn (een echte drukknop als schakelaar in de kring) en TjanBoardUit
  (een lamp van 5 V die een echte pin hoog of laag zet). De verbinding zelf
  (seriële poort, Firmata) zit in het programma: zie BoardSchrijf en
  BoardVerbonden, en uBoard.pas in projects/LogicCEF. }

// naam van een pin: 2..13 = D2..D13, 14..19 = A0..A5 (zoals op een Uno; uBoard
// zet A0..A5 om naar de echte pin van het board), 22..53 = D22..D53 (Mega)
function BoardPinNaam(APin: Integer): string;
begin
  if (APin >= 14) and (APin <= 19) then Result := 'A' + IntToStr(APin - 14)
  else Result := 'D' + IntToStr(APin);
end;

const
  BoardMegaPinVan = 22;   // extra digitale pinnen van een Arduino Mega
  BoardMegaPinTot = 53;

// UNO of MEGA voor het opschrift van een onderdeel; een pin die alleen een
// Mega heeft, toont altijd MEGA
function BoardKort(AAlleenMega: Boolean): string;
begin
  if BoardMega or AAlleenMega then Result := 'MEGA' else Result := 'UNO';
end;

// een keuze in een pinmenu
procedure BoardMenuPin(AOuder: TMenuItem; const ACaption: string; ATag: Integer;
  AChecked, AEnabled: Boolean; AClick: TNotifyEvent);
var
  Sub: TMenuItem;
begin
  Sub := TMenuItem.Create(AOuder);
  Sub.Caption := ACaption;
  Sub.Tag := ATag;
  Sub.RadioItem := True;
  Sub.Checked := AChecked;
  Sub.Enabled := AEnabled;
  Sub.OnClick := AClick;
  AOuder.Add(Sub);
end;

// het submenu "Arduino Mega" met D22..D53
procedure BoardMenuMega(AOuder: TMenuItem; APin: Integer; AEnabled: Boolean; AClick: TNotifyEvent);
var
  Mega: TMenuItem;
  i: Integer;
begin
  Mega := TMenuItem.Create(AOuder);
  Mega.Caption := 'Arduino Mega';
  AOuder.Add(Mega);
  for i := BoardMegaPinVan to BoardMegaPinTot do
    BoardMenuPin(Mega, BoardPinNaam(i), i, i = APin, AEnabled, AClick);
end;

{ TjanBoardIn }

constructor TjanBoardIn.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Soort := 1;           // een drukknop: dicht zolang de echte knop ingedrukt is
  FPin := 2;
  HelpKeyword := 'board';
end;

procedure TjanBoardIn.SetPin(const Value: Integer);
begin
  if (Value < 2) or (Value > BoardMegaPinTot) or ((Value > 19) and (Value < BoardMegaPinVan)) or
     (Value = FPin) then Exit;
  FPin := Value;
  UpdateHintText;
  Invalidate;
end;

procedure TjanBoardIn.PinClick(Sender: TObject);
begin
  Pin := TMenuItem(Sender).Tag;
end;

// met een board volgt hij de echte knop; zonder board werkt hij met de muis
function TjanBoardIn.HandleClick(X, Y: Integer): Boolean;
begin
  if BoardVerbonden then
    Result := False
  else
    Result := inherited HandleClick(X, Y);
end;

procedure TjanBoardIn.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if BoardVerbonden then Exit;
  inherited MouseUp(Button, Shift, X, Y);
end;

procedure TjanBoardIn.AddMenuItems(APop: TPopupMenu);
var
  Mi, Sub: TMenuItem;
  i: Integer;
begin
  Mi := TMenuItem.Create(APop);
  Mi.Caption := Tr(FTaal, 'Pin van de Arduino', 'Arduino pin', 'Broche de l''Arduino', 'Pin des Arduino');
  APop.Items.Add(Mi);
  for i := 2 to 19 do
    BoardMenuPin(Mi, BoardPinNaam(i), i, i = FPin, not FLock, PinClick);
  BoardMenuMega(Mi, FPin, not FLock, PinClick);
end;

procedure TjanBoardIn.Paint;
begin
  inherited Paint;
  with Canvas do
  begin
    Brush.Style := bsClear;
    Font.Name := 'Arial'; Font.Size := 7; Font.Style := [fsBold];
    if BoardVerbonden then Font.Color := RGBToColor(0, 130, 140) else Font.Color := clGray;
    with TP(2, 0) do TextOut(X, Y, BoardPinNaam(FPin));
  end;
end;

procedure TjanBoardIn.UpdateHintText;
var
  S: string;
begin
  if BoardVerbonden then
    S := Tr(FTaal, 'Het board is verbonden: de echte drukknop bedient dit contact.',
      'The board is connected: the real push button operates this contact.',
      'La carte est connectée : le vrai bouton-poussoir commande ce contact.',
      'Das Board ist verbunden: Der echte Taster betätigt diesen Kontakt.')
  else
    S := Tr(FTaal, 'Geen board verbonden: druk er met de muis op, zoals op een drukknop.',
      'No board connected: press it with the mouse, like a push button.',
      'Aucune carte connectée : appuyez dessus avec la souris, comme sur un bouton-poussoir.',
      'Kein Board verbunden: Drücken Sie mit der Maus darauf, wie auf einen Taster.');
  Hint := Tr(FTaal, 'Arduino-ingang', 'Arduino input', 'Entrée Arduino', 'Arduino-Eingang') + ' ' +
    BoardPinNaam(FPin) + #13#10 + S + #13#10 +
    Tr(FTaal,
      'Sluit de drukknop aan tussen de pin en GND (een weerstand is niet nodig).' + #13#10 +
        'Ingedrukt is het contact dicht. Rechtsklik: pin kiezen.',
      'Connect the push button between the pin and GND (no resistor needed).' + #13#10 +
        'Pressed, the contact is closed. Right-click: choose the pin.',
      'Branchez le bouton-poussoir entre la broche et GND (pas besoin de résistance).' + #13#10 +
        'Appuyé, le contact est fermé. Clic droit : choisir la broche.',
      'Schließen Sie den Taster zwischen Pin und GND an (kein Widerstand nötig).' + #13#10 +
        'Gedrückt ist der Kontakt geschlossen. Rechtsklick: Pin wählen.');
end;

procedure TjanBoardIn.SendStatusToBar;
begin
  if not Assigned(FOnStatus) then Exit;
  FOnStatus(Self, Tr(FTaal, 'Arduino-ingang', 'Arduino input', 'Entrée Arduino', 'Arduino-Eingang') + ' > ', 0);
  if Aan then
    FOnStatus(Self, BoardPinNaam(FPin) + ': ' + Tr(FTaal, 'ingedrukt', 'pressed', 'appuyé', 'gedrückt'), 1)
  else
    FOnStatus(Self, BoardPinNaam(FPin) + ': ' + Tr(FTaal, 'los', 'released', 'relâché', 'los'), 1);
  FOnStatus(Self, Format('X=%d Y=%d', [Left, Top]), 2);
end;

{ TjanBoardUit }

constructor TjanBoardUit.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Soort := Lamp2Standaard5V;   // een lamp van 5 V: hij brandt aan een poort
  FPin := 13;                  // D13: daar zit ook het ledje op het board
  FGestuurd := -1;
  HelpKeyword := 'board';
end;

function TjanBoardUit.LampLabel: string;
begin
  Result := BoardKort(FPin >= BoardMegaPinVan) + ' ' + BoardPinNaam(FPin);
end;

procedure TjanBoardUit.SetPin(const Value: Integer);
begin
  if (Value < 2) or (Value > BoardMegaPinTot) or ((Value > 13) and (Value < BoardMegaPinVan)) or
     (Value = FPin) then Exit;
  // de oude pin laag zetten, de nieuwe meteen sturen
  if BoardVerbonden and Assigned(BoardSchrijf) and (FGestuurd = 1) then
    BoardSchrijf(FPin, False);
  FPin := Value;
  FGestuurd := -1;
  Stuur;
  UpdateHintText;
  Invalidate;
end;

procedure TjanBoardUit.PinClick(Sender: TObject);
begin
  Pin := TMenuItem(Sender).Tag;
end;

procedure TjanBoardUit.AddMenuItems(APop: TPopupMenu);
var
  Mi, Sub: TMenuItem;
  i: Integer;
begin
  Mi := TMenuItem.Create(APop);
  Mi.Caption := Tr(FTaal, 'Pin van de Arduino', 'Arduino pin', 'Broche de l''Arduino', 'Pin des Arduino');
  APop.Items.Add(Mi);
  for i := 2 to 13 do
    BoardMenuPin(Mi, BoardPinNaam(i), i, i = FPin, not FLock, PinClick);
  BoardMenuMega(Mi, FPin, not FLock, PinClick);
end;

procedure TjanBoardUit.Stuur(AltijdSturen: Boolean);
var
  V: Integer;
begin
  if not (BoardVerbonden and Assigned(BoardSchrijf)) then
  begin
    FGestuurd := -1;
    Exit;
  end;
  V := Ord(Aan);
  if AltijdSturen or (V <> FGestuurd) then
    BoardSchrijf(FPin, V = 1);
  FGestuurd := V;
end;

procedure TjanBoardUit.UpdateHintText;
var
  S: string;
begin
  if BoardVerbonden then
    S := Tr(FTaal, 'Het board is verbonden: brandt deze lamp, dan is de pin hoog (5 V).',
      'The board is connected: when this lamp is lit, the pin is high (5 V).',
      'La carte est connectée : quand cette lampe brille, la broche est haute (5 V).',
      'Das Board ist verbunden: Leuchtet diese Lampe, ist der Pin hoch (5 V).')
  else
    S := Tr(FTaal, 'Geen board verbonden: alleen de lamp op het scherm brandt.',
      'No board connected: only the lamp on the screen lights.',
      'Aucune carte connectée : seule la lampe à l''écran s''allume.',
      'Kein Board verbunden: Nur die Lampe auf dem Bildschirm leuchtet.');
  Hint := Tr(FTaal, 'Arduino-uitgang', 'Arduino output', 'Sortie Arduino', 'Arduino-Ausgang') + ' ' +
    BoardPinNaam(FPin) + #13#10 + S + #13#10 +
    Tr(FTaal,
      'Sluit op de pin een led aan met een weerstand van 220 ohm naar GND. Een pin geeft hoogstens 20 mA:' + #13#10 +
        'een lamp, motor of relais stuur je via een transistor. Rechtsklik: pin kiezen.',
      'Connect an LED with a 220 ohm resistor to GND on the pin. A pin gives at most 20 mA:' + #13#10 +
        'drive a lamp, motor or relay through a transistor. Right-click: choose the pin.',
      'Branchez sur la broche une LED avec une résistance de 220 ohms vers GND. Une broche donne au plus 20 mA :' + #13#10 +
        'commandez une lampe, un moteur ou un relais par un transistor. Clic droit : choisir la broche.',
      'Schließen Sie am Pin eine LED mit einem Widerstand von 220 Ohm nach GND an. Ein Pin liefert höchstens 20 mA:' + #13#10 +
        'eine Lampe, einen Motor oder ein Relais steuern Sie über einen Transistor. Rechtsklick: Pin wählen.');
end;

procedure TjanBoardUit.SendStatusToBar;
begin
  if not Assigned(FOnStatus) then Exit;
  FOnStatus(Self, Tr(FTaal, 'Arduino-uitgang', 'Arduino output', 'Sortie Arduino', 'Arduino-Ausgang') + ' > ', 0);
  if Aan then
    FOnStatus(Self, BoardPinNaam(FPin) + ': ' + Tr(FTaal, 'hoog (5 V)', 'high (5 V)', 'haut (5 V)', 'hoch (5 V)'), 1)
  else
    FOnStatus(Self, BoardPinNaam(FPin) + ': ' + Tr(FTaal, 'laag (0 V)', 'low (0 V)', 'bas (0 V)', 'niedrig (0 V)'), 1);
  FOnStatus(Self, Format('X=%d Y=%d', [Left, Top]), 2);
end;

// ============================================================
// Analoge ingang en PWM-uitgang van een echt Arduino-board
// ============================================================

const
  BoardAnaW = 150;
  BoardAnaH = 74;
  BoardPWMPinnen: array[0..5] of Integer = (3, 5, 6, 9, 10, 11);
  // een Mega kan PWM op alle pinnen van 2 tot 13 en op 44, 45 en 46
  BoardPWMMega: array[0..8] of Integer = (2, 4, 7, 8, 12, 13, 44, 45, 46);

// het blauwgroene bordje met de naam, de spanning en de waarde
procedure TekenBoardKastje(C: TCanvas; X0, W, H: Integer; const Naam, Volt, Waarde: string; Verbonden: Boolean);
begin
  with C do
  begin
    Brush.Style := bsSolid;
    Brush.Color := RGBToColor(0, 130, 140);
    Pen.Color := RGBToColor(0, 80, 90);
    Rectangle(X0, 0, X0 + W, H);
    Brush.Style := bsClear;
    Font.Name := 'Arial';
    Font.Style := [fsBold];
    Font.Size := 7;
    if Verbonden then Font.Color := clWhite else Font.Color := RGBToColor(190, 230, 235);
    TextOut(X0 + 48, 4, Naam);
    Font.Size := 11;
    Font.Color := clWhite;
    TextOut(X0 + 48, 18, Volt);
    Font.Size := 7;
    Font.Style := [];
    TextOut(X0 + 48, 38, Waarde);
  end;
end;

{ TjanBoardAna }

constructor TjanBoardAna.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Width := BoardAnaW;
  Height := BoardAnaH;
  FNr := 0;
  FStand := 512;
  HelpKeyword := 'board';
end;

function TjanBoardAna.PinCount: Integer;
begin
  Result := 2;
end;

function TjanBoardAna.PinPos(I: Integer): TPoint;
begin
  if I = 0 then Result := Point(BoardAnaW - 8, 10)
  else Result := Point(BoardAnaW - 8, BoardAnaH - 18);
end;

function TjanBoardAna.Waarde: Integer;
begin
  if BoardVerbonden then Result := BoardAnaloog[FNr] else Result := FStand;
end;

function TjanBoardAna.Emk: Double;
begin
  Result := Waarde * 5.0 / 1023;
end;

function TjanBoardAna.Ri: Double;
begin
  Result := 10;
end;

procedure TjanBoardAna.SetNr(const Value: Integer);
begin
  if (Value < 0) or (Value > 15) or (Value = FNr) then Exit;
  FNr := Value;
  UpdateHintText;
  Invalidate;
  if Parent <> nil then VoedingBijwerken(Parent);
end;

procedure TjanBoardAna.SetStand(const Value: Integer);
var
  V: Integer;
begin
  V := Value;
  if V < 0 then V := 0;
  if V > 1023 then V := 1023;
  if V = FStand then Exit;
  FStand := V;
  Invalidate;
  if (Parent <> nil) and not BoardVerbonden then VoedingBijwerken(Parent);
end;

procedure TjanBoardAna.NrClick(Sender: TObject);
begin
  if not FLock then Nr := TMenuItem(Sender).Tag;
end;

procedure TjanBoardAna.AddMenuItems(APop: TPopupMenu);
var
  Mi, Sub: TMenuItem;
  i: Integer;
begin
  Mi := TMenuItem.Create(APop);
  Mi.Caption := Tr(FTaal, 'Pin van de Arduino', 'Arduino pin', 'Broche de l''Arduino', 'Pin des Arduino');
  APop.Items.Add(Mi);
  for i := 0 to 5 do
    BoardMenuPin(Mi, 'A' + IntToStr(i), i, i = FNr, not FLock, NrClick);
  // een Mega heeft ook A6..A15
  Sub := TMenuItem.Create(APop);
  Sub.Caption := 'Arduino Mega';
  Mi.Add(Sub);
  for i := 6 to 15 do
    BoardMenuPin(Sub, 'A' + IntToStr(i), i, i = FNr, not FLock, NrClick);
end;

function TjanBoardAna.SchuifRect: TRect;
begin
  Result := Rect(12, BoardAnaH - 18, BoardAnaW - 30, BoardAnaH - 12);
end;

procedure TjanBoardAna.SchuifNaar(X: Integer);
var
  R: TRect;
begin
  R := SchuifRect;
  Stand := Round((X - R.Left) / (R.Right - R.Left) * 1023);
end;

function TjanBoardAna.HandleClick(X, Y: Integer): Boolean;
var
  R: TRect;
begin
  Result := False;
  if BoardVerbonden or FLock then Exit;
  R := SchuifRect;
  InflateRect(R, 6, 6);
  if not PtInRect(R, Point(X, Y)) then Exit;
  Result := True;
  FSchuift := True;
  SchuifNaar(X);
end;

procedure TjanBoardAna.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  if FSchuift then
  begin
    if ssLeft in Shift then SchuifNaar(X) else FSchuift := False;
    Exit;
  end;
  inherited MouseMove(Shift, X, Y);
end;

procedure TjanBoardAna.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if FSchuift then
  begin
    FSchuift := False;
    Exit;
  end;
  inherited MouseUp(Button, Shift, X, Y);
end;

procedure TjanBoardAna.Paint;
var
  R: TRect;
  W, XK, CX, CY: Integer;
  A: Double;
begin
  W := Waarde;
  TekenBoardKastje(Canvas, 0, BoardAnaW - 16, BoardAnaH, BoardKort(FNr >= 6) + ' A' + IntToStr(FNr),
    FormatFloat('0.00', Emk) + ' V', IntToStr(W) + ' / 1023', BoardVerbonden);
  with Canvas do
  begin
    // een draaiknopje met de stand
    CX := 26; CY := 28;
    Brush.Style := bsSolid;
    Brush.Color := RGBToColor(60, 60, 70);
    Pen.Color := RGBToColor(0, 60, 70);
    Ellipse(CX - 15, CY - 15, CX + 16, CY + 16);
    A := (225 - W / 1023 * 270) * Pi / 180;
    Pen.Color := clWhite;
    Pen.Width := 3;
    MoveTo(CX, CY);
    LineTo(CX + Round(12 * Cos(A)), CY - Round(12 * Sin(A)));
    Pen.Width := 1;
    // de schuif (alleen zonder board)
    R := SchuifRect;
    if BoardVerbonden then Brush.Color := RGBToColor(40, 110, 120) else Brush.Color := RGBToColor(220, 240, 240);
    Pen.Color := RGBToColor(0, 60, 70);
    Rectangle(R);
    XK := R.Left + Round((R.Right - R.Left) * W / 1023);
    Brush.Color := RGBToColor(40, 40, 50);
    Rectangle(XK - 3, R.Top - 4, XK + 4, R.Bottom + 4);
    Pen.Color := clBlack;
    MoveTo(BoardAnaW - 16, PinPos(0).Y + 3); LineTo(PinPos(0).X, PinPos(0).Y + 3);
    MoveTo(BoardAnaW - 16, PinPos(1).Y + 3); LineTo(PinPos(1).X, PinPos(1).Y + 3);
    Brush.Style := bsClear;
    Font.Size := 8; Font.Style := [fsBold];
    Font.Color := clWhite;
    TextOut(BoardAnaW - 28, PinPos(0).Y - 4, '+');
    TextOut(BoardAnaW - 28, PinPos(1).Y - 6, '-');
  end;
  PaintPin(PinPos(0).X, PinPos(0).Y, FPinV[0] >= RailMinVolt);
  PaintPin(PinPos(1).X, PinPos(1).Y, FPinV[1] >= RailMinVolt);
  PaintSelection;
end;

procedure TjanBoardAna.UpdateHintText;
var
  S: string;
begin
  if BoardVerbonden then
    S := Tr(FTaal, 'Het board is verbonden: de spanning volgt wat er op deze pin hangt (potentiometer, LDR, NTC ...).',
      'The board is connected: the voltage follows what is on this pin (potentiometer, LDR, NTC ...).',
      'La carte est connectée : la tension suit ce qui est branché sur cette broche (potentiomètre, LDR, CTN ...).',
      'Das Board ist verbunden: Die Spannung folgt dem, was an diesem Pin hängt (Potentiometer, LDR, NTC ...).')
  else
    S := Tr(FTaal, 'Geen board verbonden: stel de spanning in met de schuif.',
      'No board connected: set the voltage with the slider.',
      'Aucune carte connectée : réglez la tension avec le curseur.',
      'Kein Board verbunden: Stellen Sie die Spannung mit dem Schieber ein.');
  Hint := Tr(FTaal, 'Arduino-analoge ingang', 'Arduino analog input', 'Entrée analogique Arduino', 'Analoger Arduino-Eingang') +
    ' A' + IntToStr(FNr) + ': ' + FormatFloat('0.00', Emk) + ' V' + #13#10 + S + #13#10 +
    Tr(FTaal,
      'Een spanningsbron van 0 tot 5 V met twee klemmen: + boven, - onder (naar de - rail).' + #13#10 +
        'Rechtsklik: A0 tot A5 kiezen.',
      'A voltage source from 0 to 5 V with two terminals: + at the top, - at the bottom (to the - rail).' + #13#10 +
        'Right-click: choose A0 to A5.',
      'Une source de tension de 0 à 5 V à deux bornes : + en haut, - en bas (vers le rail -).' + #13#10 +
        'Clic droit : choisir A0 à A5.',
      'Eine Spannungsquelle von 0 bis 5 V mit zwei Klemmen: + oben, - unten (zur - Schiene).' + #13#10 +
        'Rechtsklick: A0 bis A5 wählen.');
end;

procedure TjanBoardAna.SendStatusToBar;
begin
  if not Assigned(FOnStatus) then Exit;
  FOnStatus(Self, Tr(FTaal, 'Arduino-analoge ingang', 'Arduino analog input', 'Entrée analogique Arduino', 'Analoger Arduino-Eingang') + ' > ', 0);
  FOnStatus(Self, 'A' + IntToStr(FNr) + ': ' + FormatFloat('0.00', Emk) + ' V (' + IntToStr(Waarde) + ')', 1);
  FOnStatus(Self, Format('X=%d Y=%d', [Left, Top]), 2);
end;

{ TjanBoardPWM }

constructor TjanBoardPWM.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Width := BoardAnaW;
  Height := BoardAnaH;
  FPin := 9;
  FGestuurd := -1;
  HelpKeyword := 'board';
end;

function TjanBoardPWM.PinCount: Integer;
begin
  Result := 2;
end;

function TjanBoardPWM.PinPos(I: Integer): TPoint;
begin
  if I = 0 then Result := Point(1, 10)
  else Result := Point(1, BoardAnaH - 18);
end;

function TjanBoardPWM.Spanning: Double;
begin
  Result := FPinV[0] - FPinV[1];
  if Result < 0 then Result := 0;
  if Result > 5 then Result := 5;
end;

function TjanBoardPWM.Waarde: Integer;
begin
  Result := Round(Spanning / 5 * 255);
end;

procedure TjanBoardPWM.Stuur(AltijdSturen: Boolean);
var
  V: Integer;
begin
  if not (BoardVerbonden and Assigned(BoardPWM)) then
  begin
    FGestuurd := -1;
    Exit;
  end;
  V := Waarde;
  if AltijdSturen or (V <> FGestuurd) then
    BoardPWM(FPin, V);
  FGestuurd := V;
end;

// is dit een PWM-pin die alleen een Mega heeft?
function BoardPWMAlleenMega(APin: Integer): Boolean;
var
  i: Integer;
begin
  Result := True;
  for i := Low(BoardPWMPinnen) to High(BoardPWMPinnen) do
    if BoardPWMPinnen[i] = APin then Result := False;
end;

procedure TjanBoardPWM.SetPin(const Value: Integer);
var
  i: Integer;
  Goed: Boolean;
begin
  Goed := False;
  for i := Low(BoardPWMPinnen) to High(BoardPWMPinnen) do
    if BoardPWMPinnen[i] = Value then Goed := True;
  for i := Low(BoardPWMMega) to High(BoardPWMMega) do
    if BoardPWMMega[i] = Value then Goed := True;
  if not Goed or (Value = FPin) then Exit;
  // de oude pin uit, de nieuwe meteen sturen
  if BoardVerbonden and Assigned(BoardPWM) then BoardPWM(FPin, 0);
  FPin := Value;
  FGestuurd := -1;
  Stuur;
  UpdateHintText;
  Invalidate;
end;

procedure TjanBoardPWM.PinClick(Sender: TObject);
begin
  if not FLock then Pin := TMenuItem(Sender).Tag;
end;

procedure TjanBoardPWM.AddMenuItems(APop: TPopupMenu);
var
  Mi, Sub: TMenuItem;
  i: Integer;
begin
  Mi := TMenuItem.Create(APop);
  Mi.Caption := Tr(FTaal, 'Pin van de Arduino', 'Arduino pin', 'Broche de l''Arduino', 'Pin des Arduino');
  APop.Items.Add(Mi);
  for i := Low(BoardPWMPinnen) to High(BoardPWMPinnen) do
    BoardMenuPin(Mi, '~' + IntToStr(BoardPWMPinnen[i]), BoardPWMPinnen[i], BoardPWMPinnen[i] = FPin, not FLock, PinClick);
  // een Mega kan PWM op nog meer pinnen
  Sub := TMenuItem.Create(APop);
  Sub.Caption := 'Arduino Mega';
  Mi.Add(Sub);
  for i := Low(BoardPWMMega) to High(BoardPWMMega) do
    BoardMenuPin(Sub, '~' + IntToStr(BoardPWMMega[i]), BoardPWMMega[i], BoardPWMMega[i] = FPin, not FLock, PinClick);
end;

procedure TjanBoardPWM.Paint;
var
  W, Hx: Integer;
  F: Double;
begin
  W := Waarde;
  F := W / 255;
  with Canvas do
  begin
    Pen.Style := psSolid;
    Pen.Width := 1;
    Pen.Color := clBlack;
    MoveTo(PinPos(0).X + 7, PinPos(0).Y + 3); LineTo(16, PinPos(0).Y + 3);
    MoveTo(PinPos(1).X + 7, PinPos(1).Y + 3); LineTo(16, PinPos(1).Y + 3);
  end;
  TekenBoardKastje(Canvas, 16, BoardAnaW - 16, BoardAnaH, BoardKort(BoardPWMAlleenMega(FPin)) + ' ~' + IntToStr(FPin),
    FormatFloat('0.00', Spanning) + ' V', IntToStr(W) + ' / 255', BoardVerbonden);
  with Canvas do
  begin
    // het ledje op de pin
    if W > 20 then
    begin
      Brush.Style := bsSolid;
      Brush.Color := RGBToColor(230, 120 + Round(100 * F), 60 + Round(60 * F));
      Pen.Color := Brush.Color;
      Hx := 2 + Round(5 * F);
      Ellipse(28 - Hx, 8 - Hx, 54 + Hx, 34 + Hx);
    end;
    Brush.Style := bsSolid;
    Brush.Color := RGBToColor(150 + Round(105 * F), 150 + Round(90 * F), 150 - Round(110 * F));
    Pen.Color := clWhite;
    Pen.Width := 2;
    Ellipse(29, 9, 53, 33);
    Pen.Width := 1;
    Brush.Color := RGBToColor(255, 255, 230);
    Pen.Color := Brush.Color;
    Ellipse(35, 13, 40, 18);
    Brush.Style := bsClear;
    Font.Name := 'Arial'; Font.Style := [fsBold]; Font.Size := 7;
    Font.Color := clWhite;
    TextOut(41 - TextWidth('LED') div 2, 37, 'LED');
    // balkje met de waarde
    Brush.Style := bsSolid;
    Brush.Color := RGBToColor(220, 240, 240);
    Pen.Color := RGBToColor(0, 60, 70);
    Rectangle(26, BoardAnaH - 16, BoardAnaW - 10, BoardAnaH - 9);
    Brush.Color := RGBToColor(255, 210, 60);
    if W > 0 then
      FillRect(Rect(27, BoardAnaH - 15, 27 + Round((BoardAnaW - 38) * F), BoardAnaH - 10));
    Brush.Style := bsClear;
    Font.Size := 8;
    TextOut(19, PinPos(0).Y - 4, '+');
    TextOut(19, PinPos(1).Y - 6, '-');
  end;
  PaintPin(PinPos(0).X, PinPos(0).Y, FPinV[0] >= RailMinVolt);
  PaintPin(PinPos(1).X, PinPos(1).Y, FPinV[1] >= RailMinVolt);
  PaintSelection;
end;

procedure TjanBoardPWM.UpdateHintText;
var
  S: string;
begin
  if BoardVerbonden then
    S := Tr(FTaal, 'Het board is verbonden: deze spanning gaat als PWM naar de pin; een led op de pin brandt mee.',
      'The board is connected: this voltage goes to the pin as PWM; an LED on the pin follows.',
      'La carte est connectée : cette tension va vers la broche en PWM ; une LED sur la broche suit.',
      'Das Board ist verbunden: Diese Spannung geht als PWM an den Pin; eine LED am Pin folgt.')
  else
    S := Tr(FTaal, 'Geen board verbonden: alleen het ledje op het scherm.',
      'No board connected: only the LED on the screen.',
      'Aucune carte connectée : seulement la LED à l''écran.',
      'Kein Board verbunden: nur die LED auf dem Bildschirm.');
  Hint := Tr(FTaal, 'Arduino-PWM-uitgang', 'Arduino PWM output', 'Sortie PWM Arduino', 'Arduino-PWM-Ausgang') +
    ' ~' + IntToStr(FPin) + ': ' + FormatFloat('0.00', Spanning) + ' V' + #13#10 + S + #13#10 +
    Tr(FTaal,
      'Meet zoals een voltmeter de spanning tussen + en - (0 tot 5 V). Op de pin: een led met 220 ohm naar GND.' + #13#10 +
        'Rechtsklik: pin kiezen (~3, ~5, ~6, ~9, ~10, ~11).',
      'Measures the voltage between + and - (0 to 5 V) like a voltmeter. On the pin: an LED with 220 ohm to GND.' + #13#10 +
        'Right-click: choose the pin (~3, ~5, ~6, ~9, ~10, ~11).',
      'Mesure comme un voltmètre la tension entre + et - (0 à 5 V). Sur la broche : une LED avec 220 ohms vers GND.' + #13#10 +
        'Clic droit : choisir la broche (~3, ~5, ~6, ~9, ~10, ~11).',
      'Misst wie ein Voltmeter die Spannung zwischen + und - (0 bis 5 V). Am Pin: eine LED mit 220 Ohm nach GND.' + #13#10 +
        'Rechtsklick: Pin wählen (~3, ~5, ~6, ~9, ~10, ~11).');
end;

procedure TjanBoardPWM.SendStatusToBar;
begin
  if not Assigned(FOnStatus) then Exit;
  FOnStatus(Self, Tr(FTaal, 'Arduino-PWM-uitgang', 'Arduino PWM output', 'Sortie PWM Arduino', 'Arduino-PWM-Ausgang') + ' > ', 0);
  FOnStatus(Self, '~' + IntToStr(FPin) + ': ' + FormatFloat('0.00', Spanning) + ' V (' + IntToStr(Waarde) + ')', 1);
  FOnStatus(Self, Format('X=%d Y=%d', [Left, Top]), 2);
end;
