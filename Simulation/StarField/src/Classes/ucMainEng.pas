unit ucMainEng;
{< 3D StarField.

  (c) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$inline ON}{$WARN 6058 OFF}
interface
uses
  SysUtils, Math, CTypes,
  SDL3,
  uCHXMath,
  ucCHXSDL3Engine, uCHXSDL3TypeHelpers,
  uc3DStar;

const
  kNStars = 250;
  kAngleInc = 0.03;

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
    StarList, VisibleStars: c3DStarList;
    NStars: Integer;
    Speed: CFloat;

    DrawShapes, DrawTrails: Boolean;

    procedure InitStar(const aStar: c3DStar; const ResetZ: Boolean);
  end;

implementation

{ cMainEng }

procedure cMainEng.InitStar(const aStar: c3DStar; const ResetZ: Boolean);
var
  SpaceDeep: CFloat;
begin
  if not Assigned(aStar) then Exit;

  SpaceDeep := Window.Width * 2;

  aStar.CurrPos.InitRandomXY(-SpaceDeep, SpaceDeep, -SpaceDeep, SpaceDeep);
  if not ResetZ then
    aStar.CurrPos.Z := (Random * SpaceDeep) + (SpaceDeep * 0.5)
  else
    aStar.CurrPos.Z := SpaceDeep * 1.5;

  aStar.PrevPos := aStar.CurrPos;

  aStar.Radius := Random * Window.Width / 20 + 1;
  aStar.Color.Init3D(Random, Random, Random);

  // Test one star:
  // aStar.Init(0, 0, 1);
  // aStar.Radius := 1;
  // aStar.Color.Init3D(1, 1, 1);
end;

procedure cMainEng.Setup;
var
  i: Integer;
  aStar: c3DStar;
begin
  ShowFrameRate := True; ShowHelp := True;

  StarList := c3DStarList.Create(True);
  StarList.Capacity := kNStars;
  NStars := kNStars;
  for i := 1 to NStars do
  begin
    aStar := c3DStar.Create;
    InitStar(aStar, False);
    StarList.Add(aStar);
  end;

  VisibleStars := c3DStarList.Create(False);

  Speed := 0; DrawShapes := False; DrawTrails := False;
end;

procedure cMainEng.Finish;
begin
  VisibleStars.Free;
  StarList.Free; // Free all stars too
end;

procedure cMainEng.Compute(var ExitProg : Boolean);
var
  CurrStar, SortedStar: c3DStar;
  CurrPos, SortedPos: Integer;
  Distances: Array of CFloat;
  StarDst: CFloat;
begin
  // All of this can be in a Starfield manager.

  StarList.UpdateAll(Speed, Window.Width div 2, Window.Height div 2,
    FocalLengthV(Window.Height));

  // Reseting stars left behind camera
  // Maybe we don't want reset stars until they past much more the camera.
  // Doing big rotations will show that they disappear.
  for CurrStar in StarList do
    if CurrStar.PrevPos.Z <= 0 then InitStar(CurrStar, True);

  VisibleStars.Clear;
  if not DrawShapes then
  begin
    VisibleStars.AddRange(StarList); // Only copy them, order not matters
    Exit;
  end;

  // Sorting stars by distance and removing hidden ones.

  VisibleStars.Capacity := StarList.Count; // Maybe only needed in setup
  SetLength(Distances, StarList.Count);

  // I think that this is faster than using Sort(IComparer<T>) as
  //   it will calculate distances multiple times per star.
  for CurrPos := 0 to (StarList.Count - 1) do
  begin
    CurrStar := StarList[CurrPos];
    StarDst := CurrStar.CurrPos.GetSqrMag3D;

    // Current star sorted position
    SortedPos := 0;
    while SortedPos < VisibleStars.Count do
    begin
      if StarDst < Distances[SortedPos] then
        Break; // Sorted position found

      // Checking if current star is hidden by sorted star
      SortedStar := VisibleStars[SortedPos];
      if CurrStar.CurrProj.InDistanceXY(SortedStar.CurrProj,
        Abs(CurrStar.CurrProj.Z - SortedStar.CurrProj.Z), True) then
      begin
        SortedPos := -1;
        Break; // while SortedPos < VisibleStars.Count do
      end;

      Inc(SortedPos);
    end;

    if SortedPos < 0 then // Current star is hidden
      Continue; // for CurrPos := 0 to (StarList.Count - 1)

    // Adding current star
    Insert(StarDst, Distances, SortedPos);
    VisibleStars.Insert(SortedPos, CurrStar);

    // Removing stars hidden by current one
    Inc(SortedPos);
    while SortedPos < VisibleStars.Count do
    begin
      SortedStar := VisibleStars[SortedPos];
      if CurrStar.CurrProj.InDistanceXY(SortedStar.CurrProj,
        Abs(CurrStar.CurrProj.Z - SortedStar.CurrProj.Z), True) then
      begin
        Delete(Distances, SortedPos, 1);
        VisibleStars.Delete(SortedPos);
      end
      else
       Inc(SortedPos);
    end;
  end;
end;

procedure cMainEng.Draw;
begin
  Render.Clear(0, 0, 0);

  VisibleStars.DrawAll(Render, DrawShapes, DrawTrails);

  if ShowHelp then DrawHelp;
end;

procedure cMainEng.DrawHelp;
begin
  Window.PushRenderSize(Window.WindowWidth div 2, Window.WindowHeight div 2);
  Render.PushDrawColor(1, 0, 1, 1);
  Render.DebugTextF(0, 0, 'Visible Stars: %d / %d Speed: %.4g',
    [VisibleStars.Count, StarList.Count, Speed]);
  Render.DebugText(0, 10, '[ESC]: Exit');
  Render.DebugText(0, 20, '[F1]: Toggle this help');
  Render.DebugText(0, 30, '[F10..F12]: Decrease / Toggle / Increase FPS');
  Render.DebugText(0, 40, '[A] / [Z]: Change speed');
  Render.DebugText(0, 50, '[ARROWS]: Change direction');
  Render.DebugText(0, 60, '[T]: Toggle trails');
  Render.DebugText(0, 70, '[S]: Toggle shapes');
  Render.PopdrawColor;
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
        // SDLK_ESC, SDLK_F10, SDLK_F11, SDLK_F12: Managed by cCHXSDL3Engine.

        SDLK_F1: ShowHelp := not ShowHelp;

        SDLK_T: DrawTrails := not DrawTrails;

        SDLK_S: DrawShapes := not DrawShapes;

        SDLK_UP: StarList.RotateAllZY(-kAngleInc);
        SDLK_DOWN: StarList.RotateAllZY(kAngleInc);
        SDLK_LEFT: StarList.RotateAllXZ(-kAngleInc);
        SDLK_RIGHT: StarList.RotateAllXZ(kAngleInc);

        SDLK_A: Speed := Speed + 1;

        SDLK_Z:
          if Speed >= 1 then
            Speed := Speed - 1
          else
            Speed := 0;

      otherwise // of aEvent.key.key
        Handled := False;
      end; // case aEvent.key.key
    end;
  end; // case aEvent.type_
end;

end.
