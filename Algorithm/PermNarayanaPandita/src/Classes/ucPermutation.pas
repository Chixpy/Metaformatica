unit ucPermutation;
{< Lexicographic permutation generator (Narayana Pandita).

  (c) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$inline ON}

interface

uses
  SysUtils;

type
  TPermStep = record
    Before : String;
    AfterSwap : String;
    After : String;
    Pivot : Integer;
    Successor : Integer;
    Valid : Boolean;
  end;

  cPermutation = class
  private
    FData : String;
  public
    constructor Create(const aData : String);
    function Next(out aStep : TPermStep) : Boolean;
    {< Advances to the next permutation.

      @param(aStep Data of the step: before, after the swap and after the
        suffix reversal, plus the 1-based pivot and successor positions.)
      @returns(@True if there was a next permutation, @False at the end.)
    }
    property Data : String read FData;
  end;

function ReverseSuffix(const aData : String; const aStart : Integer) : String;
{< Returns aData with the range aStart..Length(aData) reversed. }

function RotateLeft(const aData : String; const aShift : Integer) : String;
{< Returns aData rotated aShift positions to the left. }

function IsMinRotation(const aData : String) : Boolean;
{< @True if aData is the lexicographically smallest of its rotations. }

function IsMinReflection(const aData : String) : Boolean;
{< @True if aData is lexicographically smaller than or equal to its reverse. }

function IsCanonical(const aData : String;
  const aNoCyclic, aNoInverse : Boolean) : Boolean;
{< @True if aData is the canonical representative of its equivalence class
  under the selected filters (cyclic rotations and/or reflection). }

implementation

function ReverseSuffix(const aData : String; const aStart : Integer) : String;
var
  i, j : Integer;
  Tmp : Char;
begin
  Result := aData;
  i := aStart;
  j := Length(Result);
  while i < j do
  begin
    Tmp := Result[i];
    Result[i] := Result[j];
    Result[j] := Tmp;
    Inc(i);
    Dec(j);
  end;
end;

function RotateLeft(const aData : String; const aShift : Integer) : String;
var
  Len : Integer;
begin
  Len := Length(aData);
  if (Len = 0) or (aShift <= 0) then
    Exit(aData);

  Result := Copy(aData, aShift + 1, Len - aShift) + Copy(aData, 1, aShift);
end;

function IsMinRotation(const aData : String) : Boolean;
var
  k : Integer;
begin
  for k := 1 to Length(aData) - 1 do
    if RotateLeft(aData, k) < aData then
      Exit(False);

  Result := True;
end;

function IsMinReflection(const aData : String) : Boolean;
begin
  Result := aData <= ReverseSuffix(aData, 1);
end;

function IsCanonical(const aData : String;
  const aNoCyclic, aNoInverse : Boolean) : Boolean;
var
  k : Integer;
  R : String;
begin
  if aNoCyclic and aNoInverse then
  begin
    // Dihedral class: check all rotations of the permutation and of its
    // reverse.
    for k := 0 to Length(aData) - 1 do
    begin
      if k = 0 then
        R := aData
      else
        R := RotateLeft(aData, k);

      if (R < aData) or (ReverseSuffix(R, 1) < aData) then
        Exit(False);
    end;
    Result := True;
  end
  else if aNoCyclic then
    Result := IsMinRotation(aData)
  else if aNoInverse then
    Result := IsMinReflection(aData)
  else
    Result := True;
end;

{ cPermutation }

constructor cPermutation.Create(const aData : String);
begin
  inherited Create;
  FData := aData;
end;

function cPermutation.Next(out aStep : TPermStep) : Boolean;
var
  i, j : Integer;
  Tmp : Char;
begin
  aStep.Before := '';
  aStep.AfterSwap := '';
  aStep.After := '';
  aStep.Pivot := 0;
  aStep.Successor := 0;
  aStep.Valid := False;

  // Find the pivot: last i with FData[i] < FData[i + 1].
  i := Length(FData) - 1;
  while (i >= 1) and (FData[i] >= FData[i + 1]) do
    Dec(i);

  // No pivot: this was the last permutation.
  if i < 1 then
    Exit(False);

  // Find the successor: last j with FData[j] > FData[i].
  j := Length(FData);
  while FData[j] <= FData[i] do
    Dec(j);

  aStep.Before := FData;
  aStep.Pivot := i;
  aStep.Successor := j;

  // Swap i and j.
  Tmp := FData[i];
  FData[i] := FData[j];
  FData[j] := Tmp;
  aStep.AfterSwap := FData;

  // Reverse the suffix.
  FData := ReverseSuffix(FData, i + 1);
  aStep.After := FData;
  aStep.Valid := True;

  Result := True;
end;

end.
