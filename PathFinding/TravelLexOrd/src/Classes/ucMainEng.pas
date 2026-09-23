unit ucMainEng;
{< Main engine.

  This file is part of TravelLexOrd.

  (c) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$inline ON}{$WARN 6058 OFF}
interface
uses
  SysUtils, Math, CTypes,
  SDL3,
  ucCHXSDL3Engine, uCHXSDL3TypeHelpers;

const
  kInitialNCities = 9;

type

  { cMainEng }

  cMainEng = class(cCHXSDL3Engine)
  protected
    ShowHelp: Boolean;

    procedure Setup; override; { It's abstract. }
    procedure Finish; override; { It's abstract. }
    procedure Compute(var ExitProg : Boolean); override; { It's abstract. }
    procedure DrawHelp;
    procedure Draw; override; { It's abstract. }
    procedure HandleEvent(const aEvent : TSDL_Event; var Handled : Boolean;
      var ExitProg : Boolean); override; { It's virtual. }

  public
    NCities : Integer;
    Cities, CurrPath, BestPath : TSDLFPointDynArray;
    LowestDistance : CFloat;

    OrderList : Array of Integer;

    Iterations : Integer;
    StepPerFrame : Boolean;
    Finished : Boolean;

    procedure ChangeCities;
    function CalcDistance(const Path : TSDLFPointDynArray): CFloat;
    procedure SwapOrder(var aOrderList : Array of Integer;
      const i, j : Integer);
    procedure NextLexOrder; inline;
  end;

implementation

{ cMainEng }

procedure cMainEng.ChangeCities;
var
  i : Integer;
begin
  Iterations := 0;
  Finished := False;

  SetLength(Cities, NCities);
  SetLength(OrderList, NCities);
  for i := Low(Cities) to High(Cities) do
  begin
    Cities[i].InitRandom(0, Window.Width, 0, Window.Height);
    OrderList[i] := i;
  end;

  LowestDistance := CalcDistance(Cities);
  CurrPath := Copy(Cities, 0, Length(Cities));
  BestPath := Copy(Cities, 0, Length(Cities));
end;

function cMainEng.CalcDistance(const Path : TSDLFPointDynArray): CFloat;
var
  i : Integer;
begin
  Result := 0;

  for i := Low(Path) to (High(Path) - 1) do
    Result += Path[i].Distance(Path[i + 1]);

  Result += Path[High(Path)].Distance(Path[Low(Path)]);
end;

procedure cMainEng.SwapOrder(var aOrderList : Array of Integer;
  const i, j : Integer);
var
  Temp : Integer;
begin
  Temp := aOrderList[i];
  aOrderList[i] := aOrderList[j];
  aOrderList[j] := Temp;
end;

procedure cMainEng.NextLexOrder;
var
  i, j : integer;
begin
  // https://www.quora.com/How-would-you-explain-an-algorithm-that-generates-permutations-using-lexicographic-ordering

  // Step 1: Search the **last** pair `Arr[i] < Arr[i + 1]`

  i := High(OrderList) - 1;
  // while (i >= 0) and (OrderList[i] >= OrderList[i + 1]) do
  // Optimization: As cyclic order, we keep first city fixed.
  while (i >= 1) and (OrderList[i] >= OrderList[i + 1]) do
    Dec(i);

  // if i = -1 then
  if i = 0 then // With previous optimization
  begin
    Finished := True;
    Exit;
  end;

  // Step 2: Search the last position with higher value than Arr[i]

  j := High(OrderList);
  while (OrderList[i] >= OrderList[j]) do // OrderList[i + 1] at least
    Dec(j);

  // Step 3: Swap i and j elements

  SwapOrder(OrderList, i, j);

  // Step 4: Reverse array from i + 1 to the end.

  Inc(i);
  j := High(OrderList);
  while i < j do
  begin
    SwapOrder(OrderList, i, j);
    Inc(i); Dec(j);
  end;
end;

procedure cMainEng.Setup;
begin
  ShowFrameRate := True; ShowHelp := True;
  StepPerFrame := True;

  NCities := kInitialNCities;
  ChangeCities; // Inits arrays and LowestDistance too
end;

procedure cMainEng.Finish;
begin

end;

procedure cMainEng.Compute(var ExitProg : Boolean);
var
  i : Integer;
  CurrDistance : CFloat;
begin
  if Finished then Exit;

  repeat
    // Getting next city order.
    NextLexOrder;

    for i := 0 to High(OrderList) do
      CurrPath[i] := Cities[OrderList[i]];

    // Testing path length

    CurrDistance := CalcDistance(CurrPath);

    if CurrDistance < LowestDistance then
    begin
      LowestDistance := CurrDistance;
      BestPath := Copy(CurrPath, 0, Length(CurrPath));
    end;

    Inc(Iterations);
  until StepPerFrame or (FPSMng.TimePassed > (LastComputeTime + LastIdleTime));
end;

procedure cMainEng.Draw;
begin
  Render.Clear(0.05);

  // Best Path
  Render.SetDrawColor(0.1, 0.5, 0.1);
  Render.PolygonBorder(BestPath);

  // Current Path
  Render.SetDrawColor(1, 0.2);
  Render.PolygonBorder(CurrPath);

  // Cities
  Render.SetDrawColor(0.2, 0.2, 1);
  Render.Points(Cities);

  if Finished then
  begin
    Window.PushRenderSize(Window.WindowWidth div 3, Window.WindowHeight div 3);
    Render.PushDrawColor(1);
    Render.DebugText((Window.Width - 64) div 2, Window.Height - 8, 'Finished');
    Render.PopDrawColor;
    Window.PopRenderSize;
  end;

  if ShowHelp then DrawHelp;
end;

procedure cMainEng.DrawHelp;
begin
  Window.PushRenderSize(Window.WindowWidth div 2, Window.WindowHeight div 2);
  Render.PushDrawColor(1, 0, 1);
  Render.DebugTextF(0, 0, 'Cities: %d Iterations: %d Best: %.6g',
    [Length(Cities), Iterations, LowestDistance]);
  Render.DebugText(0, 10, '[ESC]: Exit');
  Render.DebugText(0, 20, '[F1]: Toggle this help');
  Render.DebugText(0, 30, '[F10-F12]: Dec / Toggle / Inc FPS');
  Render.DebugText(0, 40, '[C]: Change cities position');
  Render.DebugText(0, 50, '[UP]/[DOWN]: Change number of cities');
  Render.DebugText(0, 60, '[F]: Toggle only one swap per frame');
  Render.PopDrawColor;
  Window.PopRenderSize;
end;

procedure cMainEng.HandleEvent(const aEvent : TSDL_Event;
  var Handled : Boolean; var ExitProg : Boolean);
begin
  inherited;
  if ExitProg or Handled then Exit;

  case aEvent.type_ of
    SDL_EVENT_KEY_DOWN:
    begin
      Handled := True;
      case aEvent.key.key of
        // SDLK_ESC, SDLK_F10, SDLK_F11, SDLK_F12: Managed by cCHXSDLRenderer

        SDLK_F1: ShowHelp := not ShowHelp;

        SDLK_C : ChangeCities;

        SDLK_F : StepPerFrame := not StepPerFrame;

        SDLK_UP :
        begin
          Inc(NCities);
          ChangeCities;
        end;
        SDLK_DOWN :
        begin
          if NCities > 2 then
          begin
            Dec(NCities);
            ChangeCities;
          end;
        end;

      otherwise
        Handled := False;
      end; // of case aEvent.key.key
    end;
  end; // of case aEvent.type_
end;

end.
{<
  This source is free software; you can redistribute it and/or modify it under
  the terms of the GNU General Public License as published by the Free
  Software Foundation; either version 3 of the License, or (at your option)
  any later version.

  This code is distributed in the hope that it will be useful, but WITHOUT ANY
  WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE.  See the GNU General Public License for more
  details.

  A copy of the GNU General Public License is available on the World Wide Web
  at <http://www.gnu.org/copyleft/gpl.html>. You can also obtain it by writing
  to the Free Software Foundation, Inc., 59 Temple Place - Suite 330, Boston,
  MA 02111-1307, USA.
}
