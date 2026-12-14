unit ucPermFormat;
{< Text formatting for permutation steps.

  (c) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$inline ON}

interface

uses
  SysUtils,
  ucPermutation;

const
  kAsciiArrow = ' -> ';
  kUnicodeArrow = ' → ';

  kAnsiReset = #27'[0m';
  kAnsiRed = #27'[31m';
  kAnsiCyan = #27'[36m';
  kAnsiYellow = #27'[33m';

function MarkPositions(const aData : String;
  const aPos1, aPos2 : Integer; const aColor : Boolean) : String;
{< Marks the two 1-based positions with brackets. }
function MarkRange(const aData : String;
  const aStart, aEnd : Integer; const aColor : Boolean) : String;
{< Marks the 1-based range with brackets. }
function FormatStep(const aStep : TPermStep;
  const aUnicode, aColor : Boolean) : String;
{< Returns the full process line for a step. }

implementation

function MarkPositions(const aData : String;
  const aPos1, aPos2 : Integer; const aColor : Boolean) : String;
var
  i : Integer;
begin
  Result := '';
  for i := 1 to Length(aData) do
  begin
    if (i = aPos1) or (i = aPos2) then
    begin
      if aColor then
      begin
        if i = aPos1 then
          Result := Result + kAnsiRed
        else
          Result := Result + kAnsiCyan;
      end;
      Result := Result + '[';
    end;

    Result := Result + aData[i];

    if (i = aPos1) or (i = aPos2) then
    begin
      Result := Result + ']';
      if aColor then
        Result := Result + kAnsiReset;
    end;
  end;
end;

function MarkRange(const aData : String;
  const aStart, aEnd : Integer; const aColor : Boolean) : String;
var
  i : Integer;
begin
  if (aStart < 1) or (aEnd < aStart) then
    Exit(aData);

  Result := '';
  for i := 1 to Length(aData) do
  begin
    if i = aStart then
    begin
      if aColor then
        Result := Result + kAnsiYellow;
      Result := Result + '[';
    end;

    Result := Result + aData[i];

    if i = aEnd then
    begin
      Result := Result + ']';
      if aColor then
        Result := Result + kAnsiReset;
    end;
  end;
end;

function FormatStep(const aStep : TPermStep;
  const aUnicode, aColor : Boolean) : String;
var
  Arrow : String;
begin
  if aUnicode then
    Arrow := kUnicodeArrow
  else
    Arrow := kAsciiArrow;

  Result := aStep.Before + Arrow +
    MarkPositions(aStep.Before, aStep.Pivot, aStep.Successor, aColor) + Arrow +
    MarkRange(aStep.AfterSwap, aStep.Pivot + 1,
      Length(aStep.AfterSwap), aColor) + Arrow +
    aStep.After;
end;

end.
