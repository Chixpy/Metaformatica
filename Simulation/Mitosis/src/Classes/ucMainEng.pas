unit ucMainEng;
{< Main engine.

  This file is part of Mitosis.

  (c) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$inline ON}{$WARN 6058 OFF}
interface
uses
  SysUtils, Math, CTypes,
  SDL3,
  ucCHXSDL3Engine, uCHXSDL3TypeHelpers,
  ucCell;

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

    CellList : cCellList;

    procedure CreateCell;
    procedure MouseClick(const X, Y: CFloat);
  end;

implementation

{ cMainEng }

procedure cMainEng.CreateCell;
var
  aRadius : CFloat;
begin
  aRadius := Random * 5 + 20;
  CellList.Add(cCell.Create(SDLFPoint(
    Random * (Window.Width - 3 * aRadius) + aRadius * 1.5,
    Random * (Window.Height - 3 * aRadius) + aRadius * 1.5),
    aRadius, SDLFColorFastHUE(Random, 0.5)));
end;

procedure cMainEng.MouseClick(const X, Y: CFloat);
var
  aCell : cCell;
  i : Integer;
begin
  i := 0; aCell := nil;
  while (i < CellList.Count) and (not Assigned(aCell)) do
  begin
    if CellList[i].Clicked(X, Y) then
    begin
      aCell := CellList[i];
      // Break;
    end;
    Inc(i);
  end;

  if Assigned(aCell) then
    CellList.Add(aCell.DoMitosis);
end;

procedure cMainEng.Setup;
begin
  ShowFrameRate := True; ShowHelp := True;

  CellList := cCellList.Create(True);
  CreateCell;
  CreateCell;
end;

procedure cMainEng.Finish;
begin
  CellList.Free;
end;

procedure cMainEng.Compute(var ExitProg : Boolean);
var
  i : Integer;
  aCell : cCell;
begin
  for i := 0 to (CellList.Count - 1) do
  begin
    aCell := CellList[i].Update(FPSMng.LastFullTime / 1000);

    if Assigned(aCell) then
      CellList.Add(aCell);

    aCell := CellList[i];

    // Checking collision with window borders

    if (aCell.Position.X - aCell.Radius <= 0) then
    begin
      aCell.Position.X := aCell.Radius;
      aCell.MoveDir.X := -aCell.MoveDir.X;
    end
    else if (aCell.Position.X + aCell.Radius >= Window.Width) then
    begin
      aCell.Position.X := Window.Width - aCell.Radius;
      aCell.MoveDir.X := -aCell.MoveDir.X;
    end;

    if (aCell.Position.Y - aCell.Radius <= 0) then
    begin
      aCell.Position.Y := aCell.Radius;
      aCell.MoveDir.Y := -aCell.MoveDir.Y;
    end
    else if (aCell.Position.Y + aCell.Radius >= Window.Height) then
    begin
      aCell.Position.Y := Window.Height - aCell.Radius;
      aCell.MoveDir.Y := -aCell.MoveDir.Y;
    end;
  end;
end;

procedure cMainEng.Draw;
begin
  Render.Clear(0.05);
  Render.SetDrawColor(1);

  CellList.DrawAll(Render);

  if ShowHelp then DrawHelp;
end;

procedure cMainEng.DrawHelp;
begin
  Window.PushRenderSize(Window.WindowWidth div 2, Window.WindowHeight div 2);
  Render.PushDrawColor(1, 0, 1);
  Render.DebugTextF(0, 0, '# Cells: %d', [CellList.Count]);
  Render.DebugText(0, 10, '[ESC]: Exit');
  Render.DebugText(0, 20, '[F1]: Toggle this help');
  Render.DebugText(0, 30, '[F10-F12]: Dec / Toggle / Inc FPS');
  Render.DebugText(0, 40, '[Click]: Force mitosis');
  Render.DebugText(0, 50, '[C]: Create new Cell');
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

        SDLK_F1 : ShowHelp := not ShowHelp;

        SDLK_C : CreateCell;

      otherwise // of aEvent.key.key
        Handled := False;
      end;
    end;

    SDL_EVENT_MOUSE_BUTTON_DOWN :
    begin
      MouseClick(aEvent.Button.X, aEvent.Button.Y);
      Handled := True;
    end;

  otherwise // of aEvent.type_
    ;
  end;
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
