// janSimLogic.pas, deel: stappenmotor, servomotor en ventilator (ingevoegd met {$I jsl_motoren.inc})

{ TjanStappenmotor }

const
  StapW = 236;
  StapH = 128;
  StapCX = 86;                 // midden van de motor (vooraanzicht)
  StapCY = 64;
  StapDX = 192;                // midden van de wijzerplaat van de as
  StapDY = 34;
  StapDrempel = 0.020;         // A: vanaf hier trekt een spoel
  StapPerToer: array[0..2] of Integer = (4, 48, 200);
  StapStandaard = 1;           // 48 stappen per omwenteling

constructor TjanStappenmotor.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Width := StapW;
  Height := StapH;
  HelpKeyword := 'stappenmotor';
  FStapIdx := StapStandaard;
  FRichting := 0;
  FTimer := TTimer.Create(Self);
  FTimer.Interval := 40;
  FTimer.OnTimer := Tik;
  FTimer.Enabled := True;
end;

function TjanStappenmotor.PinCount: Integer;
begin
  Result := 5;
end;

// A, B, C, D links onder elkaar, de gemeenschappelijke klem linksonder
function TjanStappenmotor.PinPos(I: Integer): TPoint;
begin
  if I < 4 then Result := Point(1, 10 + I * 24)
  else Result := Point(1, StapH - 16);
end;

function TjanStappenmotor.SpoelOhm: Double;
begin
  Result := 100;
end;

function TjanStappenmotor.SpoelStroom(I: Integer): Double;
begin
  Result := (FPinV[I] - FPinV[4]) / SpoelOhm;
end;

function TjanStappenmotor.SpoelAan(I: Integer): Boolean;
begin
  Result := Abs(SpoelStroom(I)) >= StapDrempel;
end;

function TjanStappenmotor.StappenPerToer: Integer;
begin
  Result := StapPerToer[FStapIdx];
end;

function TjanStappenmotor.Stappen: Double;
begin
  Result := FPos / 2;
end;

function TjanStappenmotor.Hoek: Double;
begin
  Result := Stappen * 360 / StappenPerToer;
end;

procedure TjanStappenmotor.NulZetten;
begin
  FPos := 0;
  FToon := 0;
  FRichting := 0;
  UpdateHintText;
  Invalidate;
end;

procedure TjanStappenmotor.SetStapIdx(const Value: Integer);
begin
  if (Value < Low(StapPerToer)) or (Value > High(StapPerToer)) or (Value = FStapIdx) then Exit;
  FStapIdx := Value;
  UpdateHintText;
  Invalidate;
end;

procedure TjanStappenmotor.StapClick(Sender: TObject);
begin
  if not FLock then StapIdx := TMenuItem(Sender).Tag;
end;

procedure TjanStappenmotor.NulClick(Sender: TObject);
begin
  if not FLock then NulZetten;
end;

procedure TjanStappenmotor.AddMenuItems(APop: TPopupMenu);
var
  Mi, Sub: TMenuItem;
  i: Integer;
begin
  Mi := TMenuItem.Create(APop);
  Mi.Caption := Tr(FTaal, 'Stappen per omwenteling', 'Steps per revolution', 'Pas par tour', 'Schritte pro Umdrehung');
  APop.Items.Add(Mi);
  for i := Low(StapPerToer) to High(StapPerToer) do
  begin
    Sub := TMenuItem.Create(APop);
    Sub.Caption := Format('%d (%s°)', [StapPerToer[i], FormatFloat('0.#', 360 / StapPerToer[i])]);
    Sub.Tag := i;
    Sub.RadioItem := True;
    Sub.Checked := i = FStapIdx;
    Sub.Enabled := not FLock;
    Sub.OnClick := StapClick;
    Mi.Add(Sub);
  end;
  Mi := TMenuItem.Create(APop);
  Mi.Caption := Tr(FTaal, 'Teller en as op nul', 'Reset counter and shaft', 'Remettre compteur et axe à zéro',
    'Zähler und Achse auf null');
  Mi.Enabled := not FLock;
  Mi.OnClick := NulClick;
  APop.Items.Add(Mi);
end;

// welke stand (in halve stappen, 0..7) vragen de spoelen? -1 = geen spoel,
// -2 = tegen elkaar in (twee spoelen tegenover elkaar, of alle vier)
function StapDoel(M: Integer): Integer;
begin
  case M of
    1: Result := 0;            // A
    3: Result := 1;            // A+B
    2: Result := 2;            // B
    6: Result := 3;            // B+C
    4: Result := 4;            // C
    12: Result := 5;           // C+D
    8: Result := 6;            // D
    9: Result := 7;            // D+A
    7: Result := 2;            // A+B+C: B in het midden
    14: Result := 4;           // B+C+D
    13: Result := 6;           // C+D+A
    11: Result := 0;           // D+A+B
    0: Result := -1;
  else
    Result := -2;              // A+C, B+D of alle vier
  end;
end;

procedure TjanStappenmotor.Tik(Sender: TObject);
var
  M, i, D, Hier: Integer;
  Oud: Boolean;
begin
  if (Parent = nil) or not Visible then Exit;
  M := 0;
  for i := 0 to 3 do
    if SpoelAan(i) then M := M or (1 shl i);
  Oud := FTrilt;
  D := StapDoel(M);
  FTrilt := D = -2;
  if D >= 0 then
  begin
    Hier := ((FPos mod 8) + 8) mod 8;
    D := D - Hier;
    if D > 4 then D := D - 8;
    if D < -3 then D := D + 8;
    // de rotor springt naar de spoel die trekt; staat die er recht
    // tegenover (of anderhalve stap ver), dan weet hij niet waarheen
    if (D <> 0) and (Abs(D) <= 2) then
    begin
      FPos := FPos + D;
      if D > 0 then FRichting := 1 else FRichting := -1;
      UpdateHintText;
    end
    else if Abs(D) > 2 then
      FTrilt := True;
  end;
  if (M <> FMasker) or (Oud <> FTrilt) then
  begin
    FMasker := M;
    Invalidate;
  end;
  // de tekening loopt de stand na
  if Abs(FToon - FPos) > 0.01 then
  begin
    FToon := FToon + (FPos - FToon) * 0.45;
    if Abs(FToon - FPos) < 0.03 then FToon := FPos;
    Invalidate;
  end;
end;

procedure TjanStappenmotor.Paint;
const
  Letters: array[0..3] of string = ('A', 'B', 'C', 'D');
var
  i, X, Y, PX, PY, Tw: Integer;
  A, S, C: Double;
  Aan: Boolean;
  T: string;
begin
  with Canvas do
  begin
    Pen.Style := psSolid;
    Pen.Width := 1;
    Font.Name := 'Arial';
    Font.Size := 8;
    Font.Style := [fsBold];
    Brush.Style := bsClear;
    // letters bij de klemmen
    for i := 0 to 3 do
    begin
      if SpoelAan(i) then Font.Color := RGBToColor(220, 50, 20) else Font.Color := clBlack;
      TextOut(PinPos(i).X + 10, PinPos(i).Y - 3, Letters[i]);
    end;
    Font.Color := clBlack;
    TextOut(PinPos(4).X + 10, PinPos(4).Y - 4, '-');
    // het huis (stator)
    Brush.Style := bsSolid;
    Brush.Color := RGBToColor(205, 205, 210);
    Pen.Color := RGBToColor(90, 90, 100);
    Ellipse(StapCX - 50, StapCY - 50, StapCX + 51, StapCY + 51);
    Brush.Color := RGBToColor(245, 245, 245);
    Ellipse(StapCX - 26, StapCY - 26, StapCX + 27, StapCY + 27);
    // de vier spoelen: A boven, B rechts, C onder, D links
    for i := 0 to 3 do
    begin
      A := i * Pi / 2;
      S := Sin(A); C := Cos(A);
      X := StapCX + Round(38 * S);
      Y := StapCY - Round(38 * C);
      Aan := SpoelAan(i);
      if Aan then Brush.Color := RGBToColor(235, 70, 30) else Brush.Color := RGBToColor(200, 140, 80);
      Pen.Color := RGBToColor(110, 60, 20);
      if (i = 0) or (i = 2) then
        Rectangle(X - 11, Y - 8, X + 12, Y + 9)
      else
        Rectangle(X - 8, Y - 11, X + 9, Y + 12);
      // wikkelingen
      Pen.Color := RGBToColor(120, 70, 25);
      if (i = 0) or (i = 2) then
      begin
        MoveTo(X - 6, Y - 7); LineTo(X - 6, Y + 8);
        MoveTo(X, Y - 7); LineTo(X, Y + 8);
        MoveTo(X + 6, Y - 7); LineTo(X + 6, Y + 8);
      end
      else
      begin
        MoveTo(X - 7, Y - 6); LineTo(X + 8, Y - 6);
        MoveTo(X - 7, Y); LineTo(X + 8, Y);
        MoveTo(X - 7, Y + 6); LineTo(X + 8, Y + 6);
      end;
      // letter in de spoel
      Brush.Style := bsClear;
      Font.Size := 7;
      if Aan then Font.Color := clWhite else Font.Color := RGBToColor(60, 30, 10);
      TextOut(X - TextWidth(Letters[i]) div 2, Y - TextHeight(Letters[i]) div 2, Letters[i]);
      Brush.Style := bsSolid;
    end;
    // de rotor: een magneetje, de noordpool (rood) wijst naar de stand
    A := FToon * Pi / 4;
    S := Sin(A); C := Cos(A);
    PX := Round(19 * S); PY := Round(19 * C);
    Pen.Width := 9;
    Pen.Color := RGBToColor(215, 40, 40);
    MoveTo(StapCX, StapCY); LineTo(StapCX + PX, StapCY - PY);
    Pen.Color := RGBToColor(40, 90, 200);
    MoveTo(StapCX, StapCY); LineTo(StapCX - PX, StapCY + PY);
    Pen.Width := 1;
    Pen.Color := clBlack;
    Brush.Color := RGBToColor(80, 80, 80);
    Ellipse(StapCX - 3, StapCY - 3, StapCX + 4, StapCY + 4);
    Brush.Style := bsClear;
    Font.Size := 7;
    Font.Color := clWhite;
    TextOut(StapCX + Round(13 * S) - 3, StapCY - Round(13 * C) - 6, 'N');
    if FTrilt then
    begin
      Font.Size := 12;
      Font.Color := clRed;
      TextOut(StapCX + 30, StapCY + 22, '!');
    end;
    // de as met een wijzer
    Brush.Style := bsSolid;
    Brush.Color := clWhite;
    Pen.Color := RGBToColor(90, 90, 100);
    Ellipse(StapDX - 24, StapDY - 24, StapDX + 25, StapDY + 25);
    for i := 0 to 11 do
    begin
      A := i * Pi / 6;
      if i mod 3 = 0 then X := 18 else X := 21;
      MoveTo(StapDX + Round(X * Sin(A)), StapDY - Round(X * Cos(A)));
      LineTo(StapDX + Round(23 * Sin(A)), StapDY - Round(23 * Cos(A)));
    end;
    A := FToon / 2 * 2 * Pi / StappenPerToer;
    Pen.Color := RGBToColor(200, 0, 0);
    Pen.Width := 3;
    MoveTo(StapDX, StapDY);
    LineTo(StapDX + Round(19 * Sin(A)), StapDY - Round(19 * Cos(A)));
    Pen.Width := 1;
    Pen.Color := clBlack;
    Brush.Color := RGBToColor(60, 60, 60);
    Ellipse(StapDX - 3, StapDY - 3, StapDX + 4, StapDY + 4);
    // hoek, stappen en richting
    Brush.Style := bsClear;
    Font.Size := 7;
    Font.Style := [];
    Font.Color := RGBToColor(40, 40, 40);
    T := Tr(FTaal, 'Hoek', 'Angle', 'Angle', 'Winkel') + ': ' + FormatFloat('0.#', Hoek) + '°';
    Tw := TextWidth(T);
    TextOut(StapDX - Tw div 2, 64, T);
    T := Tr(FTaal, 'Stappen', 'Steps', 'Pas', 'Schritte') + ': ' + FormatFloat('0.#', Stappen);
    TextOut(StapDX - TextWidth(T) div 2, 78, T);
    if FTrilt then
      T := Tr(FTaal, 'tegenover elkaar!', 'opposite coils!', 'bobines opposées !', 'gegenüber!')
    else if FRichting > 0 then
      T := Tr(FTaal, 'rechtsom', 'clockwise', 'sens horaire', 'rechtsherum')
    else if FRichting < 0 then
      T := Tr(FTaal, 'linksom', 'anticlockwise', 'sens antihoraire', 'linksherum')
    else
      T := '';
    if FTrilt then Font.Color := clRed;
    TextOut(StapDX - TextWidth(T) div 2, 92, T);
    Font.Color := RGBToColor(90, 90, 90);
    T := Format(Tr(FTaal, '%d stappen/omw', '%d steps/rev', '%d pas/tour', '%d Schritte/U'), [StappenPerToer]);
    TextOut(StapDX - TextWidth(T) div 2, 108, T);
  end;
  for i := 0 to 4 do
    PaintPin(PinPos(i).X, PinPos(i).Y, FPinV[i] >= RailMinVolt);
  PaintSelection;
end;

procedure TjanStappenmotor.UpdateHintText;
var
  S: string;
begin
  if FTrilt then
    S := Tr(FTaal, 'Twee spoelen tegenover elkaar trekken tegelijk: de rotor weet niet waarheen en blijft staan.',
      'Two opposite coils pull at the same time: the rotor does not know where to go and stays put.',
      'Deux bobines opposées tirent en même temps : le rotor ne sait pas où aller et reste sur place.',
      'Zwei gegenüberliegende Spulen ziehen gleichzeitig: Der Rotor weiß nicht, wohin, und bleibt stehen.')
  else
    S := Format(Tr(FTaal, 'Stappen: %s   hoek van de as: %s°', 'Steps: %s   shaft angle: %s°',
      'Pas : %s   angle de l''axe : %s°', 'Schritte: %s   Winkel der Achse: %s°'),
      [FormatFloat('0.#', Stappen), FormatFloat('0.#', Hoek)]);
  Hint := Tr(FTaal, 'Stappenmotor', 'Stepper motor', 'Moteur pas à pas', 'Schrittmotor') +
    Format(' (%d ', [StappenPerToer]) + Tr(FTaal, 'stappen per omwenteling)', 'steps per revolution)',
      'pas par tour)', 'Schritte pro Umdrehung)') + #13#10 + S + #13#10 +
    Tr(FTaal,
      'Vier spoelen A, B, C, D (elk 100 ohm) naar de gemeenschappelijke klem - (naar de - rail).' + #13#10 +
        'Een spoel trekt vanaf 20 mA, ook aan de uitgang van een poort. A, B, C, D na elkaar: rechtsom; D, C, B, A: linksom.' + #13#10 +
        'Rechtsklik: stappen per omwenteling, teller op nul.',
      'Four coils A, B, C, D (100 ohm each) to the common terminal - (to the - rail).' + #13#10 +
        'A coil pulls from 20 mA, also on the output of a gate. A, B, C, D in turn: clockwise; D, C, B, A: anticlockwise.' + #13#10 +
        'Right-click: steps per revolution, reset the counter.',
      'Quatre bobines A, B, C, D (100 ohms chacune) vers la borne commune - (vers le rail -).' + #13#10 +
        'Une bobine tire à partir de 20 mA, aussi à la sortie d''une porte. A, B, C, D l''une après l''autre : sens horaire ; D, C, B, A : sens antihoraire.' + #13#10 +
        'Clic droit : pas par tour, remettre le compteur à zéro.',
      'Vier Spulen A, B, C, D (je 100 Ohm) zur gemeinsamen Klemme - (zur - Schiene).' + #13#10 +
        'Eine Spule zieht ab 20 mA, auch am Ausgang eines Gatters. A, B, C, D nacheinander: rechtsherum; D, C, B, A: linksherum.' + #13#10 +
        'Rechtsklick: Schritte pro Umdrehung, Zähler auf null.');
end;

procedure TjanStappenmotor.SendStatusToBar;
var
  i: Integer;
  S: string;
begin
  if not Assigned(FOnStatus) then Exit;
  FOnStatus(Self, Tr(FTaal, 'Stappenmotor', 'Stepper motor', 'Moteur pas à pas', 'Schrittmotor') + ' > ', 0);
  S := '';
  for i := 0 to 3 do
    if SpoelAan(i) then S := S + Chr(Ord('A') + i);
  if S = '' then S := '-';
  FOnStatus(Self, Tr(FTaal, 'spoelen', 'coils', 'bobines', 'Spulen') + ': ' + S + '   ' +
    Tr(FTaal, 'stappen', 'steps', 'pas', 'Schritte') + ': ' + FormatFloat('0.#', Stappen) + '   ' +
    FormatFloat('0.#', Hoek) + '°', 1);
  FOnStatus(Self, Format('X=%d Y=%d', [Left, Top]), 2);
end;

{ TjanServo }

const
  ServoW = 186;
  ServoH = 118;
  ServoCX = 110;              // draaipunt van de arm
  ServoCY = 66;
  ServoBoog = 52;             // straal van de schaal
  ServoMinVolt = 4.0;         // daaronder werkt hij niet
  ServoMaxStuur = 5.0;        // stuurspanning voor 180 graden
  ServoSnelheid = 12;         // graden per tik (40 ms)

constructor TjanServo.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Width := ServoW;
  Height := ServoH;
  HelpKeyword := 'servo';
  FHoek := 90;
  FGestuurd := -1;
  FTimer := TTimer.Create(Self);
  FTimer.Interval := 40;
  FTimer.OnTimer := Tik;
  FTimer.Enabled := True;
end;

function TjanServo.PinCount: Integer;
begin
  Result := 3;
end;

// links: + boven, S in het midden, - onder (klem 0, 2, 1)
function TjanServo.PinPos(I: Integer): TPoint;
begin
  case I of
    0: Result := Point(1, 14);
    2: Result := Point(1, 44);
  else
    Result := Point(1, 74);
  end;
end;

function TjanServo.MotorOhm: Double;
begin
  Result := 100;
end;

function TjanServo.Voeding: Double;
begin
  Result := FPinV[0] - FPinV[1];
end;

function TjanServo.Stuurspanning: Double;
begin
  Result := FPinV[2] - FPinV[1];
end;

function TjanServo.Werkt: Boolean;
begin
  Result := Voeding >= ServoMinVolt;
end;

function TjanServo.Doel: Double;
var
  U: Double;
begin
  U := Stuurspanning;
  if U < 0 then U := 0;
  if U > ServoMaxStuur then U := ServoMaxStuur;
  Result := U / ServoMaxStuur * 180;
end;

procedure TjanServo.SetHoek(const Value: Double);
var
  V: Double;
begin
  V := Value;
  if V < 0 then V := 0;
  if V > 180 then V := 180;
  if V = FHoek then Exit;
  FHoek := V;
  Invalidate;
end;

procedure TjanServo.SetPin(const Value: Integer);
begin
  if (Value <> 0) and ((Value < 2) or (Value > BoardMegaPinTot) or ((Value > 13) and (Value < BoardMegaPinVan))) then Exit;
  if Value = FPin then Exit;
  FPin := Value;
  FGestuurd := -1;
  UpdateHintText;
  Invalidate;
end;

procedure TjanServo.PinClick(Sender: TObject);
begin
  if not FLock then Pin := TMenuItem(Sender).Tag;
end;

procedure TjanServo.AddMenuItems(APop: TPopupMenu);
var
  Mi, Sub: TMenuItem;
  i: Integer;
begin
  Mi := TMenuItem.Create(APop);
  Mi.Caption := Tr(FTaal, 'Echte servo op het Arduino-board', 'Real servo on the Arduino board',
    'Vrai servo sur la carte Arduino', 'Echter Servo am Arduino-Board');
  APop.Items.Add(Mi);
  for i := 1 to 13 do
  begin
    Sub := TMenuItem.Create(APop);
    if i = 1 then
    begin
      Sub.Caption := Tr(FTaal, 'geen', 'none', 'aucun', 'keiner');
      Sub.Tag := 0;
    end
    else
    begin
      Sub.Caption := BoardPinNaam(i);
      Sub.Tag := i;
    end;
    Sub.RadioItem := True;
    Sub.Checked := Sub.Tag = FPin;
    Sub.Enabled := not FLock;
    Sub.OnClick := PinClick;
    Mi.Add(Sub);
  end;
  BoardMenuMega(Mi, FPin, not FLock, PinClick);
end;

procedure TjanServo.Stuur(AltijdSturen: Boolean);
var
  V: Integer;
begin
  if (FPin < 2) or not (BoardVerbonden and Assigned(BoardServo)) then
  begin
    FGestuurd := -1;
    Exit;
  end;
  if not Werkt then Exit;
  V := Round(FHoek);
  if AltijdSturen or (V <> FGestuurd) then
    BoardServo(FPin, V);
  FGestuurd := V;
end;

procedure TjanServo.Tik(Sender: TObject);
var
  D: Double;
begin
  if (Parent = nil) or not Visible then Exit;
  if Werkt then
  begin
    D := Doel - FHoek;
    if Abs(D) > 0.05 then
    begin
      if D > ServoSnelheid then D := ServoSnelheid;
      if D < -ServoSnelheid then D := -ServoSnelheid;
      FHoek := FHoek + D;
      Invalidate;
    end;
  end;
  Stuur;
end;

procedure TjanServo.Paint;
var
  i, X, Y, X2, Y2: Integer;
  A: Double;
  T: string;

  function BoogPt(AHoek: Double; R: Integer): TPoint;
  begin
    // 0 graden rechts, 90 boven, 180 links (zoals op een gradenboog)
    Result := Point(ServoCX + Round(R * Cos(AHoek * Pi / 180)),
      ServoCY - Round(R * Sin(AHoek * Pi / 180)));
  end;

begin
  with Canvas do
  begin
    Pen.Style := psSolid;
    Pen.Width := 2;
    // de drie draadjes van de klemmen naar het huis
    Pen.Color := RGBToColor(210, 30, 30);
    MoveTo(PinPos(0).X + 7, PinPos(0).Y + 3); LineTo(22, PinPos(0).Y + 3); LineTo(22, 82); LineTo(40, 82);
    Pen.Color := RGBToColor(240, 150, 20);
    MoveTo(PinPos(2).X + 7, PinPos(2).Y + 3); LineTo(26, PinPos(2).Y + 3); LineTo(26, 88); LineTo(40, 88);
    Pen.Color := RGBToColor(90, 50, 30);
    MoveTo(PinPos(1).X + 7, PinPos(1).Y + 3); LineTo(30, PinPos(1).Y + 3); LineTo(30, 94); LineTo(40, 94);
    Pen.Width := 1;
    Brush.Style := bsClear;
    Font.Name := 'Arial';
    Font.Size := 8;
    Font.Style := [fsBold];
    Font.Color := RGBToColor(200, 20, 20);
    TextOut(PinPos(0).X + 10, PinPos(0).Y - 12, '+');
    Font.Color := RGBToColor(200, 110, 0);
    TextOut(PinPos(2).X + 10, PinPos(2).Y - 12, 'S');
    Font.Color := clBlack;
    TextOut(PinPos(1).X + 10, PinPos(1).Y - 12, '-');
    // het huis
    Brush.Style := bsSolid;
    Brush.Color := RGBToColor(40, 80, 160);
    Pen.Color := RGBToColor(20, 40, 90);
    Rectangle(40, ServoCY + 6, ServoW - 6, ServoH - 4);
    // de schaal van 0 tot 180 graden
    Pen.Color := RGBToColor(120, 120, 130);
    Brush.Style := bsClear;
    Arc(ServoCX - ServoBoog, ServoCY - ServoBoog, ServoCX + ServoBoog + 1, ServoCY + ServoBoog + 1,
      ServoCX + ServoBoog, ServoCY, ServoCX - ServoBoog, ServoCY);
    for i := 0 to 6 do
    begin
      A := i * 30;
      if i mod 3 = 0 then X := ServoBoog - 8 else X := ServoBoog - 4;
      MoveTo(BoogPt(A, X)); LineTo(BoogPt(A, ServoBoog));
    end;
    Font.Size := 7;
    Font.Style := [];
    Font.Color := RGBToColor(60, 60, 60);
    TextOut(ServoCX + ServoBoog + 3, ServoCY - 7, '0°');
    TextOut(ServoCX - TextWidth('90°') div 2, ServoCY - ServoBoog - 13, '90°');
    TextOut(ServoCX - ServoBoog - 3 - TextWidth('180°'), ServoCY - 7, '180°');
    // gevraagde hoek: een oranje driehoekje op de schaal
    if Werkt then
    begin
      Brush.Style := bsSolid;
      Brush.Color := RGBToColor(240, 150, 20);
      Pen.Color := RGBToColor(160, 90, 0);
      X := BoogPt(Doel, ServoBoog + 1).X; Y := BoogPt(Doel, ServoBoog + 1).Y;
      X2 := BoogPt(Doel - 5, ServoBoog + 8).X; Y2 := BoogPt(Doel - 5, ServoBoog + 8).Y;
      Polygon([Point(X, Y), Point(X2, Y2), BoogPt(Doel + 5, ServoBoog + 8)]);
    end;
    // de arm
    Pen.Color := clBlack;
    Pen.Width := 9;
    MoveTo(ServoCX, ServoCY); LineTo(BoogPt(FHoek, 40));
    Pen.Color := clWhite;
    Pen.Width := 7;
    MoveTo(ServoCX, ServoCY); LineTo(BoogPt(FHoek, 40));
    Pen.Width := 1;
    Pen.Color := clBlack;
    Brush.Style := bsSolid;
    Brush.Color := clWhite;
    Ellipse(ServoCX - 7, ServoCY - 7, ServoCX + 8, ServoCY + 8);
    Brush.Color := RGBToColor(120, 120, 120);
    Ellipse(ServoCX - 2, ServoCY - 2, ServoCX + 3, ServoCY + 3);
    // hoek en stuurspanning in het huis
    Brush.Style := bsClear;
    Font.Color := clWhite;
    Font.Size := 9;
    Font.Style := [fsBold];
    TextOut(46, ServoCY + 10, FormatFloat('0', FHoek) + '°');
    Font.Size := 7;
    Font.Style := [];
    if Werkt then
      T := 'S: ' + VoltText(Stuurspanning)
    else
      T := Tr(FTaal, 'geen voeding', 'no power', 'pas d''alim.', 'keine Spannung');
    TextOut(46, ServoCY + 28, T);
    if FPin >= 2 then
    begin
      Font.Color := RGBToColor(120, 230, 230);
      TextOut(ServoW - 10 - TextWidth(BoardPinNaam(FPin)), ServoCY + 28, BoardPinNaam(FPin));
    end;
  end;
  PaintPin(PinPos(0).X, PinPos(0).Y, FPinV[0] >= RailMinVolt);
  PaintPin(PinPos(1).X, PinPos(1).Y, FPinV[1] >= RailMinVolt);
  PaintPin(PinPos(2).X, PinPos(2).Y, FPinV[2] >= RailMinVolt);
  PaintSelection;
end;

procedure TjanServo.UpdateHintText;
var
  S, B: string;
begin
  if not Werkt then
    S := Tr(FTaal, 'Hij krijgt te weinig voeding (minstens 4 V tussen + en -): de arm staat stil.',
      'It gets too little power (at least 4 V between + and -): the arm does not move.',
      'Il reçoit trop peu d''alimentation (au moins 4 V entre + et -) : le bras ne bouge pas.',
      'Er bekommt zu wenig Spannung (mindestens 4 V zwischen + und -): Der Arm bewegt sich nicht.')
  else
    S := Format(Tr(FTaal, 'Stuurspanning %s: de arm draait naar %s°.', 'Control voltage %s: the arm turns to %s°.',
      'Tension de commande %s : le bras tourne vers %s°.', 'Steuerspannung %s: Der Arm dreht sich auf %s°.'),
      [VoltText(Stuurspanning), FormatFloat('0', Doel)]);
  if FPin >= 2 then
  begin
    if BoardVerbonden then
      B := Format(Tr(FTaal, 'De echte servo op %s draait mee.', 'The real servo on %s turns along.',
        'Le vrai servo sur %s tourne aussi.', 'Der echte Servo an %s dreht mit.'), [BoardPinNaam(FPin)])
    else
      B := Format(Tr(FTaal, 'Echte servo op %s: geen board verbonden.', 'Real servo on %s: no board connected.',
        'Vrai servo sur %s : aucune carte connectée.', 'Echter Servo an %s: kein Board verbunden.'), [BoardPinNaam(FPin)]);
    S := S + #13#10 + B;
  end;
  Hint := Tr(FTaal, 'Servomotor', 'Servo motor', 'Servomoteur', 'Servomotor') + ': ' +
    FormatFloat('0', FHoek) + '°' + #13#10 + S + #13#10 +
    Tr(FTaal,
      'Drie klemmen: + en - voor de motor, S voor het stuursignaal. 0 V op S geeft 0°, 5 V geeft 180°.' + #13#10 +
        'Bv. een potentiometer tussen + en - met de loper aan S. Rechtsklik: een echte servo op het Arduino-board.',
      'Three terminals: + and - for the motor, S for the control signal. 0 V on S gives 0°, 5 V gives 180°.' + #13#10 +
        'E.g. a potentiometer between + and - with the wiper on S. Right-click: a real servo on the Arduino board.',
      'Trois bornes : + et - pour le moteur, S pour le signal de commande. 0 V sur S donne 0°, 5 V donne 180°.' + #13#10 +
        'Par ex. un potentiomètre entre + et - avec le curseur sur S. Clic droit : un vrai servo sur la carte Arduino.',
      'Drei Klemmen: + und - für den Motor, S für das Steuersignal. 0 V an S ergibt 0°, 5 V ergibt 180°.' + #13#10 +
        'Z. B. ein Potentiometer zwischen + und - mit dem Schleifer an S. Rechtsklick: ein echter Servo am Arduino-Board.');
end;

procedure TjanServo.SendStatusToBar;
begin
  if not Assigned(FOnStatus) then Exit;
  FOnStatus(Self, Tr(FTaal, 'Servomotor', 'Servo motor', 'Servomoteur', 'Servomotor') + ' > ', 0);
  FOnStatus(Self, FormatFloat('0', FHoek) + '°   S = ' + VoltText(Stuurspanning) + '   ' +
    Tr(FTaal, 'voeding', 'supply', 'alim.', 'Speisung') + ' = ' + VoltText(Voeding), 1);
  FOnStatus(Self, Format('X=%d Y=%d', [Left, Top]), 2);
end;

{ TjanVentilator }

const
  VentW = 90;
  VentH = 110;
  VentCX = 45;
  VentCY = 40;
  VentMinVolt = 1.0;          // daaronder draait hij niet
  VentToerPerVolt = 100;      // omw/min per volt

constructor TjanVentilator.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Width := VentW;
  Height := VentH;
  HelpKeyword := 'ventilator';
  FTimer := TTimer.Create(Self);
  FTimer.Interval := 40;
  FTimer.OnTimer := Tik;
  FTimer.Enabled := True;
end;

function TjanVentilator.KanDraaien: Boolean;
begin
  Result := False;
end;

function TjanVentilator.StdMaat: TPoint;
begin
  Result := Point(VentW, VentH);
end;

function TjanVentilator.ExtraBreedte: Integer;
begin
  Result := 0;
end;

procedure TjanVentilator.AddMenuItems(APop: TPopupMenu);
begin
  // geen soorten zoals bij de weerstand
end;

function TjanVentilator.PinPos(I: Integer): TPoint;
begin
  if I = 0 then Result := Point(1, 82) else Result := Point(VentW - 8, 82);
end;

function TjanVentilator.Ohm: Double;
begin
  Result := 25;
end;

function TjanVentilator.Toeren: Double;
var
  U: Double;
begin
  U := FInVolt - FUitVolt;
  if Abs(U) < VentMinVolt then Result := 0
  else Result := U * VentToerPerVolt;
end;

function TjanVentilator.Aan: Boolean;
begin
  Result := Toeren <> 0;
end;

procedure TjanVentilator.Tik(Sender: TObject);
var
  T, Stap: Double;
begin
  if (Parent = nil) or not Visible then Exit;
  T := Toeren;
  if Abs(T - FToeren) > 0.5 then
    FToeren := FToeren + (T - FToeren) * 0.12
  else
    FToeren := T;
  if FToeren = 0 then Exit;
  // op het scherm niet sneller dan 45 graden per tik
  Stap := FToeren * 0.025;
  if Stap > 45 then Stap := 45;
  if Stap < -45 then Stap := -45;
  FHoek := FHoek + Stap;
  while FHoek >= 360 do FHoek := FHoek - 360;
  while FHoek < 0 do FHoek := FHoek + 360;
  Invalidate;
end;

procedure TjanVentilator.Paint;
var
  k: Integer;
  A: Double;
  T: string;

  function P(R: Integer; AGraden: Double): TPoint;
  begin
    Result := Point(VentCX + Round(R * Sin(AGraden * Pi / 180)),
      VentCY - Round(R * Cos(AGraden * Pi / 180)));
  end;

begin
  with Canvas do
  begin
    Pen.Style := psSolid;
    Pen.Width := 1;
    // de draden naar het motortje
    Pen.Color := clBlack;
    MoveTo(PinPos(0).X + 7, PinPos(0).Y + 3); LineTo(VentCX - 9, PinPos(0).Y + 3);
    MoveTo(PinPos(1).X, PinPos(1).Y + 3); LineTo(VentCX + 9, PinPos(1).Y + 3);
    // het motortje met een M
    Brush.Style := bsSolid;
    Brush.Color := RGBToColor(200, 200, 205);
    Rectangle(VentCX - 9, 76, VentCX + 10, 93);
    Brush.Style := bsClear;
    Font.Name := 'Arial';
    Font.Size := 8;
    Font.Style := [fsBold];
    Font.Color := clBlack;
    TextOut(VentCX - TextWidth('M') div 2, 78, 'M');
    // het huis (rooster)
    Brush.Style := bsSolid;
    Brush.Color := RGBToColor(235, 240, 245);
    Pen.Color := RGBToColor(90, 90, 100);
    Pen.Width := 2;
    Ellipse(VentCX - 36, VentCY - 36, VentCX + 37, VentCY + 37);
    Pen.Width := 1;
    // drie schoepen
    Brush.Color := RGBToColor(90, 160, 220);
    Pen.Color := RGBToColor(30, 80, 130);
    for k := 0 to 2 do
    begin
      A := FHoek + k * 120;
      Polygon([P(6, A - 30), P(31, A - 14), P(32, A + 12), P(6, A + 30)]);
    end;
    Brush.Color := RGBToColor(70, 70, 80);
    Ellipse(VentCX - 6, VentCY - 6, VentCX + 7, VentCY + 7);
    // toerental
    Brush.Style := bsClear;
    Font.Size := 7;
    Font.Style := [];
    Font.Color := RGBToColor(60, 60, 60);
    T := FormatFloat('0', Abs(Toeren)) + ' ' + Tr(FTaal, 'omw/min', 'rpm', 'tr/min', 'U/min');
    TextOut(VentCX - TextWidth(T) div 2, 96, T);
  end;
  PaintPin(PinPos(0).X, PinPos(0).Y, FInVolt >= RailMinVolt);
  PaintPin(PinPos(1).X, PinPos(1).Y, FUitVolt >= RailMinVolt);
  PaintSelection;
end;

procedure TjanVentilator.UpdateHintText;
var
  S: string;
begin
  if Toeren > 0 then
    S := Format(Tr(FTaal, 'Hij draait rechtsom: %s omw/min.', 'It turns clockwise: %s rpm.',
      'Il tourne dans le sens horaire : %s tr/min.', 'Er dreht sich rechtsherum: %s U/min.'), [FormatFloat('0', Toeren)])
  else if Toeren < 0 then
    S := Format(Tr(FTaal, 'Hij draait linksom: %s omw/min.', 'It turns anticlockwise: %s rpm.',
      'Il tourne dans le sens antihoraire : %s tr/min.', 'Er dreht sich linksherum: %s U/min.'), [FormatFloat('0', -Toeren)])
  else
    S := Tr(FTaal, 'Hij staat stil: minder dan 1 V.', 'It stands still: less than 1 V.',
      'Il est à l''arrêt : moins de 1 V.', 'Er steht still: weniger als 1 V.');
  Hint := Tr(FTaal, 'Ventilator', 'Fan', 'Ventilateur', 'Ventilator') + ': ' + OhmText(Ohm) + #13#10 +
    StroomRegel(FStroom) + #13#10 + S + #13#10 +
    Tr(FTaal,
      'Een gewone motor: hij draait rond zolang er stroom door gaat, sneller bij meer spanning.' + #13#10 +
        'Wissel je + en - om, dan draait hij andersom.',
      'An ordinary motor: it keeps turning as long as current flows, faster with more voltage.' + #13#10 +
        'Swap + and - and it turns the other way.',
      'Un moteur ordinaire : il tourne tant que le courant passe, plus vite avec plus de tension.' + #13#10 +
        'Inversez + et - et il tourne dans l''autre sens.',
      'Ein gewöhnlicher Motor: Er dreht sich, solange Strom fließt, schneller bei mehr Spannung.' + #13#10 +
        'Vertauscht man + und -, dreht er sich andersherum.');
end;

procedure TjanVentilator.SendStatusToBar;
begin
  if not Assigned(FOnStatus) then Exit;
  FOnStatus(Self, Tr(FTaal, 'Ventilator', 'Fan', 'Ventilateur', 'Ventilator') + ' > ', 0);
  FOnStatus(Self, FormatFloat('0', Abs(Toeren)) + ' ' + Tr(FTaal, 'omw/min', 'rpm', 'tr/min', 'U/min') +
    '   I = ' + FormatFloat('0', FStroom * 1000) + ' mA', 1);
  FOnStatus(Self, Format('X=%d Y=%d', [Left, Top]), 2);
end;

// ============================================================
// Hall-hoeksensor (AS5600): meet de hoek van een as, 0..360 graden
// ============================================================

const
  HoekW = 150;
  HoekH = 118;
  HoekCX = 40;          // midden van het schijfje
  HoekCY = 42;
  HoekR = 28;
  HoekDrempels: array[0..9] of Integer = (30, 45, 60, 90, 120, 135, 180, 225, 270, 315);

// een hoek tussen 0 en 360 graden (ook voor negatieve hoeken)
function Hoek360(H: Double): Double;
begin
  Result := H - 360 * Int(H / 360);
  if Result < 0 then Result := Result + 360;
end;

// de hoek van (X, Y) in graden, zoals ArcTan2(X, Y) uit Math
function HoekVan(X, Y: Double): Double;
begin
  if Y > 0 then Result := ArcTan(X / Y)
  else if Y < 0 then Result := ArcTan(X / Y) + Pi
  else if X >= 0 then Result := Pi / 2
  else Result := -Pi / 2;
  Result := Result * 180 / Pi;
end;

{ TjanHoekSensor }

constructor TjanHoekSensor.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Width := HoekW;
  Height := HoekH;
  HelpKeyword := 'hoeksensor';
  FDrempel := 90;
  FNr := -1;
  FHandHoek := 0;
  FTimer := TTimer.Create(Self);
  FTimer.Interval := 50;
  FTimer.OnTimer := Tik;
  FTimer.Enabled := True;
end;

destructor TjanHoekSensor.Destroy;
begin
  FTimer.Enabled := False;
  inherited Destroy;
end;

function TjanHoekSensor.PinCount: Integer;
begin
  Result := 2;
end;

// het contact onderaan: klem 0 links, klem 1 rechts
function TjanHoekSensor.PinPos(I: Integer): TPoint;
begin
  if I = 0 then Result := Point(1, HoekH - 18)
  else Result := Point(HoekW - 8, HoekH - 18);
end;

function TjanHoekSensor.KanDraaien: Boolean;
begin
  Result := False;
end;

function TjanHoekSensor.StdMaat: TPoint;
begin
  Result := Point(HoekW, HoekH);
end;

function TjanHoekSensor.ExtraBreedte: Integer;
begin
  Result := 0;
end;

// de dichtstbijzijnde motor op hetzelfde paneel (stappenmotor, servo of
// ventilator), of nil
function TjanHoekSensor.Motor: TControl;
var
  i: Integer;
  C: TControl;
  D, Best: Double;
begin
  Result := nil;
  if Parent = nil then Exit;
  Best := 1e30;
  for i := 0 to Parent.ControlCount - 1 do
  begin
    C := Parent.Controls[i];
    if (C is TjanStappenmotor) or (C is TjanServo) or (C is TjanVentilator) then
    begin
      D := Sqr((C.Left + C.Width / 2) - (Left + Width / 2)) + Sqr((C.Top + C.Height / 2) - (Top + Height / 2));
      if D < Best then
      begin
        Best := D;
        Result := C;
      end;
    end;
  end;
end;

// de hoek bepalen (board, motor of muis) en het contact zetten
procedure TjanHoekSensor.Meet;
var
  M: TControl;
  H: Double;
  Bron: string;
begin
  M := Motor;
  if (FNr >= 0) and BoardVerbonden then
  begin
    H := BoardAnaloog[FNr] * 360.0 / 1024;
    Bron := 'board';
  end
  else if M is TjanStappenmotor then
  begin
    H := TjanStappenmotor(M).Hoek;
    Bron := 'stap';
  end
  else if M is TjanServo then
  begin
    H := TjanServo(M).Hoek;
    Bron := 'servo';
  end
  else if M is TjanVentilator then
  begin
    H := TjanVentilator(M).AsHoek;
    Bron := 'vent';
  end
  else
  begin
    H := FHandHoek;
    Bron := 'hand';
  end;
  // altijd tussen 0 en 360
  H := Hoek360(H);
  if H >= 359.95 then H := 0;
  if (Abs(H - FHoek) > 0.05) or (Bron <> FBron) then
  begin
    FHoek := H;
    FBron := Bron;
    UpdateHintText;
    Invalidate;
  end;
  // het contact: dicht vanaf de drempel
  Aan := Round(FHoek) >= FDrempel;
end;

procedure TjanHoekSensor.Tik(Sender: TObject);
begin
  if (Parent = nil) or not Visible then Exit;
  Meet;
end;

procedure TjanHoekSensor.SetDrempel(const Value: Integer);
begin
  if (Value < 0) or (Value > 359) or (Value = FDrempel) then Exit;
  FDrempel := Value;
  UpdateHintText;
  Invalidate;
  if Parent <> nil then Meet;
end;

procedure TjanHoekSensor.SetNr(const Value: Integer);
begin
  if (Value < -1) or (Value > 15) or (Value = FNr) then Exit;
  FNr := Value;
  UpdateHintText;
  Invalidate;
  if Parent <> nil then Meet;
end;

procedure TjanHoekSensor.SetHandHoek(const Value: Double);
var
  V: Double;
begin
  V := Hoek360(Value);
  if V = FHandHoek then Exit;
  FHandHoek := V;
  if Parent <> nil then Meet;
end;

procedure TjanHoekSensor.DrempelClick(Sender: TObject);
begin
  if not FLock then Drempel := TMenuItem(Sender).Tag;
end;

procedure TjanHoekSensor.NrClick(Sender: TObject);
begin
  if not FLock then Nr := TMenuItem(Sender).Tag;
end;

procedure TjanHoekSensor.AddMenuItems(APop: TPopupMenu);
var
  Mi, Sub: TMenuItem;
  i: Integer;
begin
  Mi := TMenuItem.Create(APop);
  Mi.Caption := Tr(FTaal, 'Drempel (contact dicht vanaf)', 'Threshold (contact closed from)',
    'Seuil (contact fermé à partir de)', 'Schwelle (Kontakt geschlossen ab)');
  APop.Items.Add(Mi);
  for i := Low(HoekDrempels) to High(HoekDrempels) do
    BoardMenuPin(Mi, IntToStr(HoekDrempels[i]) + '°', HoekDrempels[i], HoekDrempels[i] = FDrempel, not FLock, DrempelClick);
  Mi := TMenuItem.Create(APop);
  Mi.Caption := Tr(FTaal, 'Echte AS5600 op het Arduino-board', 'Real AS5600 on the Arduino board',
    'Vrai AS5600 sur la carte Arduino', 'Echter AS5600 am Arduino-Board');
  APop.Items.Add(Mi);
  BoardMenuPin(Mi, Tr(FTaal, 'geen', 'none', 'aucun', 'keiner'), -1, FNr < 0, not FLock, NrClick);
  for i := 0 to 5 do
    BoardMenuPin(Mi, 'A' + IntToStr(i), i, i = FNr, not FLock, NrClick);
  Sub := TMenuItem.Create(APop);
  Sub.Caption := 'Arduino Mega';
  Mi.Add(Sub);
  for i := 6 to 15 do
    BoardMenuPin(Sub, 'A' + IntToStr(i), i, i = FNr, not FLock, NrClick);
end;

// de schuif onder het kastje: 0 graden links, 359 rechts
function HoekSchuif: TRect;
begin
  Result := Rect(16, HoekH - 37, HoekW - 16, HoekH - 31);
end;

// met de schuif de hoek kiezen (alleen zonder motor en zonder board), in
// stappen van 1 graad
procedure TjanHoekSensor.DraaiNaar(X, Y: Integer);
var
  R: TRect;
  A: Integer;
begin
  R := HoekSchuif;
  A := Round((X - R.Left) / (R.Right - R.Left) * 360);
  if A < 0 then A := 0;
  if A > 359 then A := 359;
  HandHoek := A;
end;

function TjanHoekSensor.HandleClick(X, Y: Integer): Boolean;
var
  R: TRect;
begin
  Result := False;
  if FLock or (FBron <> 'hand') then Exit;
  R := HoekSchuif;
  InflateRect(R, 6, 7);
  if not PtInRect(R, Point(X, Y)) then Exit;
  Result := True;
  FDraait := True;
  DraaiNaar(X, Y);
end;

procedure TjanHoekSensor.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  if FDraait then
  begin
    if ssLeft in Shift then DraaiNaar(X, Y) else FDraait := False;
    Exit;
  end;
  inherited MouseMove(Shift, X, Y);
end;

procedure TjanHoekSensor.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if FDraait then
  begin
    FDraait := False;
    Exit;
  end;
  // Soort is 0 (geen drukknop): TjanSchakelaar2.MouseUp laat het contact met rust
  inherited MouseUp(Button, Shift, X, Y);
end;

procedure TjanHoekSensor.Paint;
var
  A, Ca, Sa, Ad: Double;
  P: array[0..2] of TPoint;
  i, X1, Y1, X2, Y2, YC: Integer;
  S: string;
  R: TRect;
begin
  with Canvas do
  begin
    // het kastje
    Brush.Style := bsSolid;
    Brush.Color := RGBToColor(40, 70, 120);
    Pen.Color := RGBToColor(20, 40, 80);
    Pen.Width := 1;
    Rectangle(8, 0, HoekW - 8, HoekH - 26);
    // de schuif: zonder motor en zonder board kies je er de hoek mee
    R := HoekSchuif;
    if FBron = 'hand' then Brush.Color := RGBToColor(220, 235, 250) else Brush.Color := RGBToColor(60, 90, 140);
    Pen.Color := RGBToColor(10, 25, 55);
    Rectangle(R);
    if FBron = 'hand' then
    begin
      i := R.Left + Round((R.Right - R.Left) * FHoek / 360);
      Brush.Color := RGBToColor(30, 30, 40);
      Rectangle(i - 3, R.Top - 4, i + 4, R.Bottom + 4);
    end;
    Brush.Color := RGBToColor(40, 70, 120);
    // schaal rond het schijfje, streepjes om de 45 graden
    Pen.Color := RGBToColor(170, 190, 220);
    for i := 0 to 7 do
    begin
      A := i * 45 * Pi / 180;
      MoveTo(HoekCX + Round((HoekR + 3) * Sin(A)), HoekCY - Round((HoekR + 3) * Cos(A)));
      LineTo(HoekCX + Round((HoekR + 7) * Sin(A)), HoekCY - Round((HoekR + 7) * Cos(A)));
    end;
    // de drempel: een oranje driehoekje op de schaal
    Ad := FDrempel * Pi / 180;
    Brush.Color := RGBToColor(255, 160, 30);
    Pen.Color := Brush.Color;
    P[0] := Point(HoekCX + Round((HoekR + 3) * Sin(Ad)), HoekCY - Round((HoekR + 3) * Cos(Ad)));
    P[1] := Point(HoekCX + Round((HoekR + 10) * Sin(Ad - 0.12)), HoekCY - Round((HoekR + 10) * Cos(Ad - 0.12)));
    P[2] := Point(HoekCX + Round((HoekR + 10) * Sin(Ad + 0.12)), HoekCY - Round((HoekR + 10) * Cos(Ad + 0.12)));
    Polygon(P);
    // het magneetje: een schijf, half rood (N) en half blauw (Z)
    A := FHoek * Pi / 180;
    Sa := Sin(A); Ca := Cos(A);
    X1 := HoekCX - HoekR; Y1 := HoekCY - HoekR; X2 := HoekCX + HoekR; Y2 := HoekCY + HoekR;
    Pen.Color := RGBToColor(20, 30, 50);
    Brush.Color := RGBToColor(40, 90, 200);
    Ellipse(X1, Y1, X2 + 1, Y2 + 1);
    Brush.Color := RGBToColor(215, 40, 40);
    // de noordhelft: de taart van -90 tot +90 graden rond de wijzer
    Pie(X1, Y1, X2 + 1, Y2 + 1,
      HoekCX + Round(HoekR * Ca), HoekCY + Round(HoekR * Sa),
      HoekCX - Round(HoekR * Ca), HoekCY - Round(HoekR * Sa));
    // de as in het midden
    Brush.Color := RGBToColor(200, 200, 200);
    Ellipse(HoekCX - 5, HoekCY - 5, HoekCX + 6, HoekCY + 6);
    // N en Z
    Brush.Style := bsClear;
    Font.Name := 'Arial'; Font.Style := [fsBold]; Font.Size := 8;
    Font.Color := clWhite;
    TextOut(HoekCX + Round(17 * Sa) - 4, HoekCY - Round(17 * Ca) - 7, 'N');
    TextOut(HoekCX - Round(17 * Sa) - 4, HoekCY + Round(17 * Ca) - 7, 'Z');
    // teksten rechts
    Font.Size := 7;
    if (FNr >= 0) and BoardVerbonden then Font.Color := RGBToColor(140, 230, 160) else Font.Color := RGBToColor(200, 215, 240);
    if FNr >= 0 then S := 'AS5600 A' + IntToStr(FNr) else S := 'Hall AS5600';
    TextOut(80, 5, S);
    Font.Size := 13;
    Font.Color := clWhite;
    TextOut(80, 20, FormatFloat('0', FHoek) + '°');
    Font.Size := 7; Font.Style := [];
    Font.Color := RGBToColor(255, 190, 90);
    TextOut(80, 46, '≥ ' + IntToStr(FDrempel) + '°');
    // het contact onderaan: open of dicht
    YC := PinPos(0).Y + 3;
    Pen.Color := clBlack;
    Pen.Width := 1;
    MoveTo(PinPos(0).X + 7, YC); LineTo(HoekW div 2 - 18, YC);
    MoveTo(HoekW div 2 + 18, YC); LineTo(PinPos(1).X, YC);
    Brush.Style := bsSolid; Brush.Color := clBlack;
    Ellipse(HoekW div 2 - 21, YC - 3, HoekW div 2 - 15, YC + 3);
    Ellipse(HoekW div 2 + 15, YC - 3, HoekW div 2 + 21, YC + 3);
    Pen.Width := 2;
    if Aan then
    begin
      Pen.Color := clRed;
      MoveTo(HoekW div 2 - 18, YC); LineTo(HoekW div 2 + 18, YC);
    end
    else
    begin
      Pen.Color := clBlack;
      MoveTo(HoekW div 2 - 18, YC); LineTo(HoekW div 2 + 14, YC - 11);
    end;
    Pen.Width := 1;
    Brush.Style := bsClear;
    Font.Size := 7; Font.Color := clNavy;
    if Aan then S := Tr(FTaal, 'dicht', 'closed', 'fermé', 'geschlossen')
    else S := Tr(FTaal, 'open', 'open', 'ouvert', 'offen');
    TextOut(HoekW div 2 - TextWidth(S) div 2, YC + 6, S);
  end;
  PaintPin(PinPos(0).X, PinPos(0).Y, FPinV[0] >= RailMinVolt);
  PaintPin(PinPos(1).X, PinPos(1).Y, FPinV[1] >= RailMinVolt);
  PaintSelection;
end;

procedure TjanHoekSensor.UpdateHintText;
var
  S: string;
begin
  if FBron = 'board' then
    S := Tr(FTaal, 'Het board is verbonden: de hoek komt van de echte AS5600 (0 tot 5 V = 0 tot 360°).',
      'The board is connected: the angle comes from the real AS5600 (0 to 5 V = 0 to 360°).',
      'La carte est connectée : l''angle vient du vrai AS5600 (0 à 5 V = 0 à 360°).',
      'Das Board ist verbunden: Der Winkel kommt vom echten AS5600 (0 bis 5 V = 0 bis 360°).')
  else if FBron = 'stap' then
    S := Tr(FTaal, 'Meet de as van de stappenmotor.', 'Measures the shaft of the stepper motor.',
      'Mesure l''axe du moteur pas à pas.', 'Misst die Achse des Schrittmotors.')
  else if FBron = 'servo' then
    S := Tr(FTaal, 'Meet de as van de servomotor.', 'Measures the shaft of the servo motor.',
      'Mesure l''axe du servomoteur.', 'Misst die Achse des Servomotors.')
  else if FBron = 'vent' then
    S := Tr(FTaal, 'Meet de as van de ventilator.', 'Measures the shaft of the fan.',
      'Mesure l''axe du ventilateur.', 'Misst die Achse des Ventilators.')
  else
    S := Tr(FTaal, 'Geen motor op het paneel: kies de hoek met de schuif.',
      'No motor on the panel: set the angle with the slider.',
      'Pas de moteur sur le panneau : réglez l''angle avec le curseur.',
      'Kein Motor auf dem Panel: Stellen Sie den Winkel mit dem Schieber ein.');
  Hint := Tr(FTaal, 'Hall-hoeksensor', 'Hall angle sensor', 'Capteur d''angle à effet Hall', 'Hall-Winkelsensor') +
    ': ' + FormatFloat('0', FHoek) + '°' + #13#10 + S + #13#10 +
    Tr(FTaal,
      'Het contact is dicht vanaf de drempel (oranje driehoekje). Rechtsklik: drempel, echte AS5600 op A0 tot A15.',
      'The contact is closed from the threshold (orange triangle). Right-click: threshold, real AS5600 on A0 to A15.',
      'Le contact est fermé à partir du seuil (triangle orange). Clic droit : seuil, vrai AS5600 sur A0 à A15.',
      'Der Kontakt ist ab der Schwelle geschlossen (oranges Dreieck). Rechtsklick: Schwelle, echter AS5600 an A0 bis A15.');
end;

procedure TjanHoekSensor.SendStatusToBar;
begin
  if not Assigned(FOnStatus) then Exit;
  FOnStatus(Self, Tr(FTaal, 'Hall-hoeksensor', 'Hall angle sensor', 'Capteur d''angle à effet Hall', 'Hall-Winkelsensor') + ' > ', 0);
  if Aan then
    FOnStatus(Self, FormatFloat('0', FHoek) + '°  (≥ ' + IntToStr(FDrempel) + '°: ' +
      Tr(FTaal, 'dicht', 'closed', 'fermé', 'geschlossen') + ')', 1)
  else
    FOnStatus(Self, FormatFloat('0', FHoek) + '°  (< ' + IntToStr(FDrempel) + '°: ' +
      Tr(FTaal, 'open', 'open', 'ouvert', 'offen') + ')', 1);
  FOnStatus(Self, Format('X=%d Y=%d', [Left, Top]), 2);
end;

// ============================================================
// Transportband met blokjes van metaal en plastic
// ============================================================

const
  BandW = 300;
  BandH = 90;
  BandL = 16;             // waar de band begint en eindigt (binnen het onderdeel)
  BandR = BandW - 16;
  BandBoven = 36;         // bovenkant van de band
  BandOnder = 46;
  BlokW = 26;
  BlokH = 20;
  BlokTop = BandBoven - BlokH;
  BandTussen = 56;        // afstand van blokje tot blokje
  BandMinVolt = 3.0;      // daaronder staat de band stil
  BandPixPerVolt = 4.0;   // snelheid: pixels per seconde per volt
  // de vaste volgorde: M = metaal, P = plastic
  BandPatroon = 'MPMMPMPP';

{ TjanTransportband }

constructor TjanTransportband.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Width := BandW;
  Height := BandH;
  HelpKeyword := 'transportband';
  FSoort := 0;
  Vullen;
  FTimer := TTimer.Create(Self);
  FTimer.Interval := 40;
  FTimer.OnTimer := Tik;
  FTimer.Enabled := True;
end;

function TjanTransportband.KanDraaien: Boolean;
begin
  Result := False;
end;

function TjanTransportband.StdMaat: TPoint;
begin
  Result := Point(BandW, BandH);
end;

function TjanTransportband.ExtraBreedte: Integer;
begin
  Result := 0;
end;

function TjanTransportband.PinPos(I: Integer): TPoint;
begin
  if I = 0 then Result := Point(1, 72) else Result := Point(BandW - 8, 72);
end;

function TjanTransportband.Ohm: Double;
begin
  Result := 60;
end;

function TjanTransportband.Snelheid: Double;
var
  U: Double;
begin
  U := FInVolt - FUitVolt;
  if Abs(U) < BandMinVolt then Result := 0
  else Result := U * BandPixPerVolt;
end;

function TjanTransportband.VolgendMetaal: Boolean;
begin
  case FSoort of
    1: Result := True;
    2: Result := False;
  else
    begin
      Result := BandPatroon[FPatIdx mod Length(BandPatroon) + 1] = 'M';
      Inc(FPatIdx);
    end;
  end;
end;

procedure TjanTransportband.Voeg(AX: Double);
var
  N: Integer;
begin
  N := Length(FBlokX);
  SetLength(FBlokX, N + 1);
  SetLength(FBlokM, N + 1);
  FBlokX[N] := AX;
  FBlokM[N] := VolgendMetaal;
end;

// de band opnieuw vullen: blokjes over de hele lengte, de volgorde van voor af
procedure TjanTransportband.Vullen;
var
  X: Double;
begin
  SetLength(FBlokX, 0);
  SetLength(FBlokM, 0);
  FPatIdx := 0;
  // van rechts naar links, zodat het eerste blokje van de volgorde vooraan ligt
  X := BandR - BlokW - 10;
  while X >= BandL do
  begin
    Voeg(X);
    X := X - BandTussen;
  end;
  Invalidate;
end;

procedure TjanTransportband.Tik(Sender: TObject);
var
  V, D, MinX, MaxX: Double;
  Dt: Double;
  T: QWord;
  i, j: Integer;
begin
  if (Parent = nil) or not Visible then Exit;
  V := Snelheid;
  // de echte tijd sinds de vorige tik (hoogstens 0,1 s, zodat geen blokje
  // in een keer onder de sensor door springt)
  T := GetTickCount64;
  if FLaatst = 0 then FLaatst := T;
  Dt := (T - FLaatst) / 1000;
  FLaatst := T;
  if Dt > 0.1 then Dt := 0.1;
  if V = 0 then Exit;
  D := V * Dt;
  FSchuif := FSchuif + D;
  for i := 0 to High(FBlokX) do FBlokX[i] := FBlokX[i] + D;
  // blokjes die van de band vallen, weghalen
  j := 0;
  for i := 0 to High(FBlokX) do
    if (FBlokX[i] < BandR) and (FBlokX[i] + BlokW > BandL) then
    begin
      FBlokX[j] := FBlokX[i];
      FBlokM[j] := FBlokM[i];
      Inc(j);
    end;
  SetLength(FBlokX, j);
  SetLength(FBlokM, j);
  // een nieuw blokje aan het begin van de band
  MinX := 1e9; MaxX := -1e9;
  for i := 0 to High(FBlokX) do
  begin
    if FBlokX[i] < MinX then MinX := FBlokX[i];
    if FBlokX[i] > MaxX then MaxX := FBlokX[i];
  end;
  if V > 0 then
  begin
    if (Length(FBlokX) = 0) or (MinX - (BandL - BlokW) >= BandTussen) then Voeg(BandL - BlokW);
  end
  else
  begin
    if (Length(FBlokX) = 0) or (BandR - MaxX >= BandTussen) then Voeg(BandR);
  end;
  Invalidate;
end;

function TjanTransportband.MetaalOp(GX: Integer): Boolean;
var
  i: Integer;
  X1, X2: Double;
begin
  Result := False;
  for i := 0 to High(FBlokX) do
    if FBlokM[i] then
    begin
      X1 := FBlokX[i]; if X1 < BandL then X1 := BandL;
      X2 := FBlokX[i] + BlokW; if X2 > BandR then X2 := BandR;
      if (GX >= Left + X1) and (GX <= Left + X2) then Exit(True);
    end;
end;

function TjanTransportband.BlokBoven: Integer;
begin
  Result := Top + BlokTop;
end;

procedure TjanTransportband.SetSoort(const Value: Integer);
begin
  if (Value < 0) or (Value > 2) or (Value = FSoort) then Exit;
  FSoort := Value;
  Vullen;
  UpdateHintText;
end;

procedure TjanTransportband.SoortClick(Sender: TObject);
begin
  if not FLock then Soort := TMenuItem(Sender).Tag;
end;

procedure TjanTransportband.LeegClick(Sender: TObject);
begin
  Vullen;
end;

procedure TjanTransportband.AddMenuItems(APop: TPopupMenu);
var
  Mi: TMenuItem;
begin
  Mi := TMenuItem.Create(APop);
  Mi.Caption := Tr(FTaal, 'Blokjes', 'Blocks', 'Blocs', 'Klötze');
  APop.Items.Add(Mi);
  BoardMenuPin(Mi, Tr(FTaal, 'metaal en plastic', 'metal and plastic', 'métal et plastique', 'Metall und Kunststoff'), 0, FSoort = 0, not FLock, SoortClick);
  BoardMenuPin(Mi, Tr(FTaal, 'alleen metaal', 'metal only', 'métal seulement', 'nur Metall'), 1, FSoort = 1, not FLock, SoortClick);
  BoardMenuPin(Mi, Tr(FTaal, 'alleen plastic', 'plastic only', 'plastique seulement', 'nur Kunststoff'), 2, FSoort = 2, not FLock, SoortClick);
  Mi := TMenuItem.Create(APop);
  Mi.Caption := Tr(FTaal, 'Band opnieuw vullen', 'Refill the belt', 'Remplir le tapis à nouveau', 'Band neu füllen');
  Mi.OnClick := LeegClick;
  APop.Items.Add(Mi);
end;

procedure TjanTransportband.Paint;
var
  i, X1, X2, K: Integer;
  T: string;
begin
  with Canvas do
  begin
    Pen.Style := psSolid;
    Pen.Width := 1;
    // het frame onder de band
    Brush.Style := bsSolid;
    Brush.Color := RGBToColor(150, 155, 165);
    Pen.Color := RGBToColor(90, 95, 105);
    Rectangle(BandL + 20, BandOnder, BandL + 28, 64);
    Rectangle(BandR - 28, BandOnder, BandR - 20, 64);
    // de band zelf
    Brush.Color := RGBToColor(45, 45, 50);
    Pen.Color := RGBToColor(20, 20, 25);
    Rectangle(BandL, BandBoven, BandR, BandOnder);
    // streepjes die meeschuiven
    Pen.Color := RGBToColor(90, 90, 100);
    K := Round(FSchuif) mod 12;
    if K < 0 then K := K + 12;
    i := BandL + K;
    while i < BandR do
    begin
      MoveTo(i, BandBoven + 2); LineTo(i, BandOnder - 2);
      Inc(i, 12);
    end;
    // de rollen aan de uiteinden
    Brush.Color := RGBToColor(190, 190, 200);
    Pen.Color := RGBToColor(60, 60, 70);
    Ellipse(BandL - 7, BandBoven - 1, BandL + 7, BandOnder + 3);
    Ellipse(BandR - 7, BandBoven - 1, BandR + 7, BandOnder + 3);
    // de blokjes (alleen het stuk dat op de band ligt)
    Font.Name := 'Arial'; Font.Size := 7; Font.Style := [fsBold];
    for i := 0 to High(FBlokX) do
    begin
      X1 := Round(FBlokX[i]); X2 := X1 + BlokW;
      if X1 < BandL then X1 := BandL;
      if X2 > BandR then X2 := BandR;
      if X2 <= X1 then Continue;
      Brush.Style := bsSolid;
      if FBlokM[i] then
      begin
        Brush.Color := RGBToColor(165, 170, 180);
        Pen.Color := RGBToColor(80, 85, 95);
      end
      else
      begin
        Brush.Color := RGBToColor(250, 205, 60);
        Pen.Color := RGBToColor(170, 120, 10);
      end;
      Rectangle(X1, BlokTop, X2, BandBoven);
      if (X1 = Round(FBlokX[i])) and (X2 = Round(FBlokX[i]) + BlokW) then
      begin
        if FBlokM[i] then
        begin
          // een glansstreep op het metaal
          Pen.Color := RGBToColor(225, 228, 235);
          MoveTo(X1 + 3, BlokTop + 3); LineTo(X2 - 4, BlokTop + 3);
          T := 'Fe';
          Font.Color := RGBToColor(40, 45, 55);
        end
        else
        begin
          T := 'PE';
          Font.Color := RGBToColor(120, 80, 0);
        end;
        Brush.Style := bsClear;
        TextOut(X1 + (BlokW - TextWidth(T)) div 2, BlokTop + 5, T);
      end;
    end;
    // het motortje onderaan, met de draden naar de klemmen
    Pen.Color := clBlack;
    MoveTo(PinPos(0).X + 7, PinPos(0).Y + 3); LineTo(BandW div 2 - 10, PinPos(0).Y + 3);
    MoveTo(PinPos(1).X, PinPos(1).Y + 3); LineTo(BandW div 2 + 10, PinPos(1).Y + 3);
    Brush.Style := bsSolid;
    Brush.Color := RGBToColor(200, 200, 205);
    Rectangle(BandW div 2 - 10, 66, BandW div 2 + 11, 83);
    MoveTo(BandW div 2, 66); LineTo(BandR - 24, 50);   // de riem naar de rol
    Brush.Style := bsClear;
    Font.Size := 8; Font.Color := clBlack;
    TextOut(BandW div 2 - TextWidth('M') div 2, 68, 'M');
    Font.Size := 7; Font.Style := [];
    Font.Color := RGBToColor(60, 60, 60);
    if Snelheid = 0 then T := Tr(FTaal, 'stil', 'stopped', 'arrêté', 'steht')
    else if Snelheid > 0 then T := Tr(FTaal, 'loopt', 'running', 'en marche', 'läuft') + ' →'
    else T := '← ' + Tr(FTaal, 'loopt', 'running', 'en marche', 'läuft');
    TextOut(BandW div 2 + 18, 70, T);
  end;
  PaintPin(PinPos(0).X, PinPos(0).Y, FInVolt >= RailMinVolt);
  PaintPin(PinPos(1).X, PinPos(1).Y, FUitVolt >= RailMinVolt);
  PaintSelection;
end;

procedure TjanTransportband.UpdateHintText;
var
  S: string;
begin
  if Snelheid = 0 then
    S := Tr(FTaal, 'De band staat stil: minder dan 3 V.', 'The belt stands still: less than 3 V.',
      'Le tapis est à l''arrêt : moins de 3 V.', 'Das Band steht still: weniger als 3 V.')
  else
    S := Tr(FTaal, 'De band loopt.', 'The belt is running.', 'Le tapis roule.', 'Das Band läuft.');
  Hint := Tr(FTaal, 'Transportband', 'Conveyor belt', 'Tapis roulant', 'Förderband') + ': ' + OhmText(Ohm) + #13#10 +
    StroomRegel(FStroom) + #13#10 + S + #13#10 +
    Tr(FTaal,
      'Een motortje laat de band lopen vanaf 3 V, sneller bij meer spanning. Grijs (Fe) is metaal, geel (PE) is plastic.' + #13#10 +
        'Rechtsklik: welke blokjes, of de band opnieuw vullen.',
      'A small motor runs the belt from 3 V, faster with more voltage. Grey (Fe) is metal, yellow (PE) is plastic.' + #13#10 +
        'Right-click: which blocks, or refill the belt.',
      'Un petit moteur fait rouler le tapis à partir de 3 V, plus vite avec plus de tension. Gris (Fe) : métal, jaune (PE) : plastique.' + #13#10 +
        'Clic droit : quels blocs, ou remplir le tapis à nouveau.',
      'Ein kleiner Motor lässt das Band ab 3 V laufen, schneller bei mehr Spannung. Grau (Fe) ist Metall, gelb (PE) ist Kunststoff.' + #13#10 +
        'Rechtsklick: welche Klötze, oder das Band neu füllen.');
end;

procedure TjanTransportband.SendStatusToBar;
begin
  if not Assigned(FOnStatus) then Exit;
  FOnStatus(Self, Tr(FTaal, 'Transportband', 'Conveyor belt', 'Tapis roulant', 'Förderband') + ' > ', 0);
  FOnStatus(Self, MilliAmpText(Abs(FStroom)), 1);
  FOnStatus(Self, Format('X=%d Y=%d', [Left, Top]), 2);
end;

// ============================================================
// Inductieve sensor: ziet metaal op de band, plastic niet
// ============================================================

const
  IndW = 104;
  IndH = 80;
  IndCilB = 22;           // breedte van de cilinder
  IndBereik = 14;         // hoe ver hij metaal ziet (pixels, ongeveer 4 mm)

{ TjanInductieSensor }

constructor TjanInductieSensor.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Width := IndW;
  Height := IndH;
  HelpKeyword := 'inductiesensor';
  FTimer := TTimer.Create(Self);
  FTimer.Interval := 40;
  FTimer.OnTimer := Tik;
  FTimer.Enabled := True;
end;

function TjanInductieSensor.PinCount: Integer;
begin
  Result := 2;
end;

function TjanInductieSensor.PinPos(I: Integer): TPoint;
begin
  if I = 0 then Result := Point(1, 21) else Result := Point(IndW - 8, 21);
end;

function TjanInductieSensor.KanDraaien: Boolean;
begin
  Result := False;
end;

function TjanInductieSensor.StdMaat: TPoint;
begin
  Result := Point(IndW, IndH);
end;

function TjanInductieSensor.ExtraBreedte: Integer;
begin
  Result := 0;
end;

// geen hendel: alleen metaal zet hem om
function TjanInductieSensor.HandleClick(X, Y: Integer): Boolean;
begin
  Result := False;
end;

procedure TjanInductieSensor.AddMenuItems(APop: TPopupMenu);
begin
  // geen soorten zoals bij de schakelaar
end;

procedure TjanInductieSensor.Tik(Sender: TObject);
var
  i, GX, Gat: Integer;
  C: TControl;
  Ziet, OpBand: Boolean;
begin
  if (Parent = nil) or not Visible then Exit;
  Ziet := False;
  OpBand := False;
  GX := Left + IndW div 2;
  for i := 0 to Parent.ControlCount - 1 do
  begin
    C := Parent.Controls[i];
    if (C is TjanTransportband) and (GX >= C.Left + BandL) and (GX <= C.Left + BandR) then
    begin
      // de neus van de sensor (onderkant) vlak boven de blokjes?
      Gat := TjanTransportband(C).BlokBoven - (Top + IndH);
      if (Gat >= -6) and (Gat <= IndBereik) then
      begin
        OpBand := True;
        if TjanTransportband(C).MetaalOp(GX) then Ziet := True;
      end;
    end;
  end;
  if OpBand <> FBand then
  begin
    FBand := OpBand;
    UpdateHintText;
  end;
  Aan := Ziet;
end;

procedure TjanInductieSensor.Paint;
var
  CX, YC, i: Integer;
  S: string;
begin
  CX := IndW div 2;
  YC := PinPos(0).Y + 3;
  with Canvas do
  begin
    Pen.Style := psSolid;
    Pen.Width := 1;
    // het contact bovenaan: open of dicht
    Pen.Color := clBlack;
    MoveTo(PinPos(0).X + 7, YC); LineTo(CX - 16, YC);
    MoveTo(CX + 16, YC); LineTo(PinPos(1).X, YC);
    Brush.Style := bsSolid; Brush.Color := clBlack;
    Ellipse(CX - 19, YC - 3, CX - 13, YC + 3);
    Ellipse(CX + 13, YC - 3, CX + 19, YC + 3);
    Pen.Width := 2;
    if Aan then
    begin
      Pen.Color := clRed;
      MoveTo(CX - 16, YC); LineTo(CX + 16, YC);
    end
    else
    begin
      Pen.Color := clBlack;
      MoveTo(CX - 16, YC); LineTo(CX + 12, YC - 11);
    end;
    Pen.Width := 1;
    // de cilinder met schroefdraad, de neus onderaan
    Brush.Style := bsSolid;
    Brush.Color := RGBToColor(185, 190, 200);
    Pen.Color := RGBToColor(80, 85, 95);
    Rectangle(CX - IndCilB div 2, 32, CX + IndCilB div 2, IndH - 8);
    Pen.Color := RGBToColor(130, 135, 145);
    i := 36;
    while i < IndH - 12 do
    begin
      MoveTo(CX - IndCilB div 2 + 1, i); LineTo(CX + IndCilB div 2 - 1, i + 2);
      Inc(i, 4);
    end;
    // twee moeren
    Brush.Color := RGBToColor(150, 155, 165);
    Pen.Color := RGBToColor(70, 75, 85);
    Rectangle(CX - IndCilB div 2 - 4, 42, CX + IndCilB div 2 + 4, 47);
    Rectangle(CX - IndCilB div 2 - 4, 56, CX + IndCilB div 2 + 4, 61);
    // de neus (blauw kunststof)
    Brush.Color := RGBToColor(40, 90, 200);
    Pen.Color := RGBToColor(20, 40, 90);
    Rectangle(CX - IndCilB div 2, IndH - 8, CX + IndCilB div 2, IndH);
    // het ledje
    if Aan then Brush.Color := RGBToColor(255, 150, 20) else Brush.Color := RGBToColor(110, 70, 30);
    Pen.Color := RGBToColor(80, 40, 0);
    Ellipse(CX - 4, 33, CX + 4, 41);
    // opschrift
    Brush.Style := bsClear;
    Font.Name := 'Arial'; Font.Size := 7; Font.Style := [];
    Font.Color := clNavy;
    if Aan then S := Tr(FTaal, 'metaal', 'metal', 'métal', 'Metall')
    else if FBand then S := Tr(FTaal, 'niets', 'nothing', 'rien', 'nichts')
    else S := Tr(FTaal, 'te ver', 'too far', 'trop loin', 'zu weit');
    TextOut(CX + IndCilB div 2 + 3, IndH - 12, S);
  end;
  PaintPin(PinPos(0).X, PinPos(0).Y, FPinV[0] >= RailMinVolt);
  PaintPin(PinPos(1).X, PinPos(1).Y, FPinV[1] >= RailMinVolt);
  PaintSelection;
end;

procedure TjanInductieSensor.UpdateHintText;
var
  S: string;
begin
  if not FBand then
    S := Tr(FTaal, 'Zet de sensor vlak boven een transportband: de blauwe neus net boven de blokjes.',
      'Put the sensor right above a conveyor belt: the blue tip just above the blocks.',
      'Placez le capteur juste au-dessus d''un tapis roulant : le nez bleu juste au-dessus des blocs.',
      'Setzen Sie den Sensor direkt über ein Förderband: die blaue Spitze knapp über den Klötzen.')
  else if Aan then
    S := Tr(FTaal, 'Er is metaal onder de sensor: het contact is dicht.', 'There is metal under the sensor: the contact is closed.',
      'Il y a du métal sous le capteur : le contact est fermé.', 'Unter dem Sensor ist Metall: Der Kontakt ist geschlossen.')
  else
    S := Tr(FTaal, 'Geen metaal onder de sensor: het contact is open.', 'No metal under the sensor: the contact is open.',
      'Pas de métal sous le capteur : le contact est ouvert.', 'Kein Metall unter dem Sensor: Der Kontakt ist offen.');
  Hint := Tr(FTaal, 'Inductieve sensor', 'Inductive sensor', 'Capteur inductif', 'Induktiver Sensor') + #13#10 + S + #13#10 +
    Tr(FTaal,
      'Hij ziet metaal zonder het aan te raken, tot een paar millimeter ver; plastic ziet hij niet.',
      'It detects metal without touching it, up to a few millimetres away; it does not see plastic.',
      'Il détecte le métal sans le toucher, jusqu''à quelques millimètres ; il ne voit pas le plastique.',
      'Er erkennt Metall ohne Berührung, bis wenige Millimeter weit; Kunststoff sieht er nicht.');
end;

procedure TjanInductieSensor.SendStatusToBar;
begin
  if not Assigned(FOnStatus) then Exit;
  FOnStatus(Self, Tr(FTaal, 'Inductieve sensor', 'Inductive sensor', 'Capteur inductif', 'Induktiver Sensor') + ' > ', 0);
  if Aan then
    FOnStatus(Self, Tr(FTaal, 'metaal: dicht', 'metal: closed', 'métal : fermé', 'Metall: geschlossen'), 1)
  else
    FOnStatus(Self, Tr(FTaal, 'geen metaal: open', 'no metal: open', 'pas de métal : ouvert', 'kein Metall: offen'), 1);
  FOnStatus(Self, Format('X=%d Y=%d', [Left, Top]), 2);
end;
