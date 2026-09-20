unit ucCell;
{< Main engine.

  This file is part of Mitosis.

  (c) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$inline ON}{$WARN 6058 OFF}
interface
uses
  SysUtils, Math, CTypes, Generics.Collections,
  SDL3,
  ucCHXSDL3Engine, ucCHXSDL3Renderer, uCHXSDL3TypeHelpers;

type

  { cCell }

  cCell = class
    Position : TSDL_FPoint;
    Radius, MaxRadius : CFloat;
    Color : TSDL_FColor;

    MoveDir : TSDL_FPoint;
    MoveTime : CFloat; // Seconds

    constructor Create(const aPos : TSDL_FPoint; const aR : Double;
      const aColor : TSDL_FColor);
    destructor Destroy; override;

    function Update(const SecElapsed: CFloat) : cCell;
    procedure Draw(const Render : cCHXSDL3Renderer);

    function Clicked(const aX, aY : CFloat): Boolean;
    function DoMitosis : cCell;
    { Instead of destroying current object and create two new ones,
      creates only one and inits self again.}
  end;

  cCellGenList = specialize TObjectList<cCell>;
  cCellList = class(cCellGenList)
    // procedure UpdateAll(const SecElapsed : CFloat);
    // We will control screen borders in main loop.
    procedure DrawAll(const Render : cCHXSDL3Renderer);
  end;

implementation

{
  cCell
}

constructor cCell.Create(const aPos : TSDL_FPoint; const aR : Double;
  const aColor : TSDL_FColor);
begin
  inherited Create;

  Position := aPos;
  Radius := aR;
  MaxRadius := aR * 2;
  Color := aColor;

  MoveTime := 0;
end;

destructor cCell.Destroy;
begin

  inherited Destroy;
end;

function cCell.Update(const SecElapsed: CFloat) : cCell;
begin
  Result := nil;
  if SecElapsed > MoveTime then
  begin
    MoveTime := Random * 10 + 1;
    MoveDir.InitRandomPolar(Random * 10 + 1);
  end;

  MoveTime -= SecElapsed;

  Position.Add(MoveDir * SecElapsed);
  Radius += SecElapsed;

  if Radius < MaxRadius then Exit;

  Result := DoMitosis;
end;

procedure cCell.Draw(const Render : cCHXSDL3Renderer);
begin
  Render.Circle(Position.X, Position.Y, Radius, SDLFColor(0, 0.5), Color)
end;

function cCell.Clicked(const aX, aY : CFloat): Boolean;
begin
  Result := Position.InDistance(SDLFPoint(aX, aY), Radius, True);
end;

function cCell.DoMitosis : cCell;
begin
  Result := cCell.Create(Position, MaxRadius * (Random * 0.3 + 0.35), Color);

  Radius := MaxRadius * (Random * 0.3 + 0.35);
  MaxRadius := Radius * 2;
end;

{
  cCellList
}

procedure cCellList.DrawAll(const Render : cCHXSDL3Renderer);
var
  aCell : cCell;
begin
  for aCell in Self do
    aCell.Draw(Render);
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
