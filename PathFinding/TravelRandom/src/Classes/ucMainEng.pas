unit ucMainEng;
{< Main engine.

  This file is part of TravelRandom.

  (c) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$inline ON}{$WARN 6058 OFF}
interface
uses
  SysUtils, Math, CTypes,
  SDL3,
  ucCHXSDL3Engine, uCHXSDL3TypeHelpers;

const
  kInitialNCities = 20;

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
    Cities, BestPath : TSDLFPointDynArray;
    LowestDistance : CFloat;

    Iterations : Integer;
    StepPerFrame : Boolean;

    procedure ChangeCities;
    function CalcDistance(const Path : TSDLFPointDynArray): CFloat;
    procedure SwapCity(var CityList : TSDLFPointDynArray;
      const i, j : Integer);
  end;

implementation

{ cMainEng }

procedure cMainEng.ChangeCities;
var
  i : Integer;
begin
  Iterations := 0;

  SetLength(Cities, NCities);
  for i := Low(Cities) to High(Cities) do
    Cities[i].InitRandom(0, Window.Width, 0, Window.Height);

  LowestDistance := CalcDistance(Cities);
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

procedure cMainEng.SwapCity(var CityList : TSDLFPointDynArray;
  const i, j : Integer);
var
  Temp : TSDL_FPoint;
begin
  Temp := CityList[i];
  CityList[i] := CityList[j];
  CityList[j] := Temp;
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
  CurrDistance : CFloat;
  aPos1, aPos2 : Integer;
begin
  repeat
    // Swap two cities random
    aPos1 := RandomRange(Low(Cities), Length(Cities));
    repeat // Don't swap with itself
      aPos2 := RandomRange(Low(Cities), Length(Cities));
    until (aPos1 <> aPos2) or (Length(Cities) < 2);

    SwapCity(Cities, aPos1, aPos2);

    // Testing path length

    CurrDistance := CalcDistance(Cities);

    if CurrDistance < LowestDistance then
    begin
      LowestDistance := CurrDistance;
      BestPath := Copy(Cities, 0, Length(Cities));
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
  Render.SetDrawColor(1, 0.3);
  Render.PolygonBorder(Cities);

  // Cities
  Render.SetDrawColor(0.2, 0.2, 1);
  Render.Points(Cities);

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
