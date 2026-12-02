// janSimLogic.pas, deel: namen van onderdelen (TjanNaam). Ingevoegd met {$I jsl_naam.inc}

// de taal van onderdeel C (bijna elk onderdeel heeft een eigenschap BTaal)
function TaalVan(C: TControl): string;
begin
  Result := '';
  if (C <> nil) and IsPublishedProp(C, 'BTaal') then Result := GetStrProp(C, 'BTaal');
end;

{ TjanNaam }

const
  NaamOnder = 4;          // eerste plaats: zoveel pixels onder het onderdeel

constructor TjanNaam.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Width := 40;
  Height := 16;
  FTimer := TTimer.Create(Self);
  FTimer.Interval := 100;
  FTimer.OnTimer := Tik;
  FTimer.Enabled := True;
  Cursor := crSizeAll;
end;

destructor TjanNaam.Destroy;
begin
  FTimer.Enabled := False;
  Application.RemoveAsyncCalls(Self);
  if FDoel <> nil then FDoel.RemoveFreeNotification(Self);
  inherited Destroy;
end;

procedure TjanNaam.Koppel(ADoel: TControl; ADX, ADY: Integer);
begin
  if FDoel <> nil then FDoel.RemoveFreeNotification(Self);
  FDoel := ADoel;
  FDX := ADX;
  FDY := ADY;
  if FDoel <> nil then
  begin
    FDoel.FreeNotification(Self);
    Parent := FDoel.Parent;
    SetBounds(FDoel.Left + FDX, FDoel.Top + FDY, Width, Height);
  end;
end;

procedure TjanNaam.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FDoel) then
  begin
    FDoel := nil;
    Visible := False;
    // niet in deze melding zelf vrijgeven
    Application.QueueAsyncCall(Opruimen, 0);
  end;
end;

procedure TjanNaam.Opruimen(Data: PtrInt);
begin
  Free;
end;

procedure TjanNaam.SetTekst(const Value: string);
begin
  // geen ; (scheidingsteken in het paneelbestand) en geen regeleinden
  FTekst := StringReplace(StringReplace(StringReplace(Trim(Value), ';', ',', [rfReplaceAll]),
    #13, ' ', [rfReplaceAll]), #10, ' ', [rfReplaceAll]);
  PasMaatAan;
  Invalidate;
end;

procedure TjanNaam.PasMaatAan;
begin
  Canvas.Font.Name := 'Arial';
  Canvas.Font.Size := 8;
  Canvas.Font.Style := [fsBold];
  Width := Canvas.TextWidth(FTekst) + 6;
  Height := Canvas.TextHeight('Hg') + 2;
end;

// het onderdeel volgen als het verschoven is (ook bij een groep verslepen)
procedure TjanNaam.Tik(Sender: TObject);
begin
  if (FDoel = nil) or FSleept then Exit;
  if FDoel.Parent <> Parent then Parent := FDoel.Parent;
  if Visible <> FDoel.Visible then Visible := FDoel.Visible;
  if (Left <> FDoel.Left + FDX) or (Top <> FDoel.Top + FDY) then
    SetBounds(FDoel.Left + FDX, FDoel.Top + FDY, Width, Height);
end;

procedure TjanNaam.Paint;
begin
  with Canvas do
  begin
    Font.Name := 'Arial';
    Font.Size := 8;
    Font.Style := [fsBold];
    Font.Color := RGBToColor(20, 40, 110);
    Brush.Style := bsSolid;
    Brush.Color := RGBToColor(255, 255, 235);
    Pen.Color := RGBToColor(200, 200, 170);
    Rectangle(0, 0, Width, Height);
    Brush.Style := bsClear;
    TextOut(3, 1, FTekst);
  end;
end;

procedure TjanNaam.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Pop: TPopupMenu;
  Mi: TMenuItem;
  Pt: TPoint;
  Taal: string;
begin
  if Button = mbRight then
  begin
    Taal := TaalVan(FDoel);
    Pop := TPopupMenu.Create(Self);
    Mi := TMenuItem.Create(Pop);
    Mi.Caption := Tr(Taal, 'Naam wijzigen...', 'Change name...', 'Modifier le nom...', 'Namen ändern...');
    Mi.OnClick := WijzigClick;
    Pop.Items.Add(Mi);
    Mi := TMenuItem.Create(Pop);
    Mi.Caption := Tr(Taal, 'Naam wissen', 'Delete name', 'Effacer le nom', 'Namen löschen');
    Mi.OnClick := WisClick;
    Pop.Items.Add(Mi);
    Pt := ClientToScreen(Point(0, Height));
    Pop.Popup(Pt.X, Pt.Y);
    Exit;
  end;
  if Button = mbLeft then
  begin
    FSleept := True;
    FMuis := Point(X, Y);
  end;
end;

procedure TjanNaam.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  if FSleept and (ssLeft in Shift) then
    SetBounds(Left + X - FMuis.X, Top + Y - FMuis.Y, Width, Height);
end;

procedure TjanNaam.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if FSleept then
  begin
    FSleept := False;
    if FDoel <> nil then
    begin
      FDX := Left - FDoel.Left;
      FDY := Top - FDoel.Top;
    end;
  end;
end;

procedure TjanNaam.WijzigClick(Sender: TObject);
begin
  if FDoel <> nil then NaamVragen(FDoel);
end;

procedure TjanNaam.WisClick(Sender: TObject);
begin
  if FDoel <> nil then NaamGeven(FDoel, '');
end;

// ---------------- hulpfuncties ----------------

function NaamLabelVan(C: TControl): TjanNaam;
var
  i: Integer;
begin
  Result := nil;
  if (C = nil) or (C.Parent = nil) then Exit;
  for i := 0 to C.Parent.ControlCount - 1 do
    if (C.Parent.Controls[i] is TjanNaam) and (TjanNaam(C.Parent.Controls[i]).Doel = C) then
      Exit(TjanNaam(C.Parent.Controls[i]));
end;

function NaamVan(C: TControl): string;
var
  L: TjanNaam;
begin
  L := NaamLabelVan(C);
  if L = nil then Result := '' else Result := L.Tekst;
end;

procedure NaamGeven(C: TControl; const ATekst: string);
var
  L: TjanNaam;
begin
  if (C = nil) or (C.Parent = nil) then Exit;
  L := NaamLabelVan(C);
  if Trim(ATekst) = '' then
  begin
    if L <> nil then L.Free;
    Exit;
  end;
  if L = nil then
  begin
    L := TjanNaam.Create(C.Owner);
    L.Koppel(C, 0, C.Height + NaamOnder);
  end;
  L.Tekst := ATekst;
  L.BringToFront;
end;

procedure NaamVragen(C: TControl);
var
  Dlg: TInputBoxForm;
  S, Taal: string;
begin
  Taal := TaalVan(C);
  Dlg := TInputBoxForm.Create(nil);
  try
    if Dlg.Execute(Tr(Taal, 'Naam', 'Name', 'Nom', 'Name'),
      Tr(Taal, 'Geef een naam (leeg = geen naam):', 'Enter a name (empty = no name):',
        'Donnez un nom (vide = pas de nom) :', 'Geben Sie einen Namen ein (leer = kein Name):'),
      NaamVan(C), S) then
      NaamGeven(C, S);
  finally
    Dlg.Free;
  end;
end;

procedure NaamRegels(P: TWinControl; L: TStrings);
var
  i: Integer;
  N: TjanNaam;
begin
  if P = nil then Exit;
  for i := 0 to P.ControlCount - 1 do
    if P.Controls[i] is TjanNaam then
    begin
      N := TjanNaam(P.Controls[i]);
      if (N.Doel = nil) or (N.Tekst = '') then Continue;
      L.Add(Format('TjanNaam;%s;%d;%d;%d;%d;%s;', [N.Doel.ClassName, N.Doel.Left, N.Doel.Top,
        N.DX, N.DY, N.Tekst]));
    end;
end;

procedure NaamLaden(P: TWinControl; const S: string);
var
  T: TStringList;
  i, X, Y: Integer;
  C, Gevonden: TControl;
begin
  if P = nil then Exit;
  T := TStringList.Create;
  try
    T.Delimiter := ';';
    T.StrictDelimiter := True;
    T.DelimitedText := S;
    // klasse;links;boven;dx;dy;tekst
    if T.Count < 6 then Exit;
    X := StrToIntDef(T[1], -99999);
    Y := StrToIntDef(T[2], -99999);
    Gevonden := nil;
    for i := 0 to P.ControlCount - 1 do
    begin
      C := P.Controls[i];
      if (C.ClassName = T[0]) and (C.Left = X) and (C.Top = Y) then
      begin
        Gevonden := C;
        Break;
      end;
    end;
    if Gevonden = nil then Exit;
    NaamGeven(Gevonden, T[5]);
    if NaamLabelVan(Gevonden) <> nil then
      NaamLabelVan(Gevonden).Koppel(Gevonden, StrToIntDef(T[3], 0), StrToIntDef(T[4], Gevonden.Height + NaamOnder));
  finally
    T.Free;
  end;
end;

// "Naam..." in de rechtsklikmenu's van de modellen (stopwatch, slagboom ...):
// het onderdeel zit in de Tag van het menu-item
type
  TNaamKlik = class
    procedure Klik(Sender: TObject);
  end;

var
  NaamKlik: TNaamKlik = nil;

procedure TNaamKlik.Klik(Sender: TObject);
begin
  if (Sender is TMenuItem) and (TMenuItem(Sender).Tag <> 0) then
    NaamVragen(TControl(TMenuItem(Sender).Tag));
end;

procedure VoegNaamToe(Pop: TPopupMenu; C: TControl);
var
  Mi: TMenuItem;
  Taal: string;
begin
  if (Pop = nil) or (C = nil) then Exit;
  if NaamKlik = nil then NaamKlik := TNaamKlik.Create;
  Taal := TaalVan(C);
  if Pop.Items.Count > 0 then
  begin
    Mi := TMenuItem.Create(Pop);
    Mi.Caption := '-';
    Pop.Items.Add(Mi);
  end;
  Mi := TMenuItem.Create(Pop);
  Mi.Caption := Tr(Taal, 'Naam...', 'Name...', 'Nom...', 'Name...');
  Mi.Tag := PtrInt(C);
  Mi.OnClick := NaamKlik.Klik;
  Pop.Items.Add(Mi);
end;
