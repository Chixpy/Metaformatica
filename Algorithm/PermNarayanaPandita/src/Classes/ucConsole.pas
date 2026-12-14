unit ucConsole;
{< Console helpers: terminal detection, paging and abort keys.

  (c) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$inline ON}

interface

function StdInIsTTY : Boolean;
function StdOutIsTTY : Boolean;
function StdErrIsTTY : Boolean;
procedure WriteMetaLn(const aText : String);
{< Writes a meta line to stderr, using CRLF on a terminal (CRT leaves the
  terminal without the usual LF -> CR translation). }
procedure WriteMetaLines(const aText : String);
{< Writes every line of aText with WriteMetaLn. }
function ReadAbortKey : Boolean;
{< Non-blocking check: @True if q, Q or Esc was pressed. }
function PausePage : Boolean;
{< Waits for Enter or an abort key. @False if the user aborted. }

implementation

uses
  CRT
{$IFDEF UNIX}
  , TermIO
{$ENDIF}
  ;

function StdInIsTTY : Boolean;
begin
{$IFDEF UNIX}
  Result := IsATTY(Input) <> 0;
{$ELSE}
  Result := True;
{$ENDIF}
end;

function StdOutIsTTY : Boolean;
begin
{$IFDEF UNIX}
  Result := IsATTY(Output) <> 0;
{$ELSE}
  Result := True;
{$ENDIF}
end;

function StdErrIsTTY : Boolean;
begin
{$IFDEF UNIX}
  Result := IsATTY(ErrOutput) <> 0;
{$ELSE}
  Result := True;
{$ENDIF}
end;

procedure WriteMetaLn(const aText : String);
begin
  if StdErrIsTTY then
    Write(StdErr, #13, aText, #13#10)
  else
    WriteLn(StdErr, aText);
end;

procedure WriteMetaLines(const aText : String);
var
  i, Start : Integer;
begin
  Start := 1;
  i := 1;
  while i <= Length(aText) do
  begin
    if (aText[i] = #10) or (aText[i] = #13) then
    begin
      if i > Start then
        WriteMetaLn(Copy(aText, Start, i - Start));

      // Skip the second char of a CRLF pair.
      if (aText[i] = #13) and (i < Length(aText)) and
        (aText[i + 1] = #10) then
        Inc(i);

      Start := i + 1;
    end;

    Inc(i);
  end;

  if Start <= Length(aText) then
    WriteMetaLn(Copy(aText, Start, Length(aText) - Start + 1));
end;

function ReadAbortKey : Boolean;
var
  k : Char;
begin
  Result := False;
  if not KeyPressed then
    Exit;

  k := ReadKey;
  Result := (k = 'q') or (k = 'Q') or (k = #27);
end;

function PausePage : Boolean;
var
  k : Char;
begin
  Write(StdErr, '-- More -- (Enter: continue, q: abort) ');

  repeat
    k := ReadKey;
  until (k = #13) or (k = #10) or (k = 'q') or (k = 'Q') or (k = #27);

  if StdErrIsTTY then
    Write(StdErr, #13#10)
  else
    WriteLn(StdErr);

  Result := not ((k = 'q') or (k = 'Q') or (k = #27));
end;

end.
