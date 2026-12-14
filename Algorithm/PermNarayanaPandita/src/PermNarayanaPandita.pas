program PermNarayanaPandita;
{< Console visualizer for the lexicographic permutation algorithm.

  See Readme.md

  (c) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$inline ON}{$WARN 6058 OFF}

uses
  SysUtils,
  ucCLI, ucConsole, ucPermutation, ucPermFormat;

const
  kAbortCheckEvery = 256;

procedure Run(const Options : TCLIOptions);
var
  Perm : cPermutation;
  Step : TPermStep;
  OutFile : TextFile;
  ToFile, Aborted, UseColor, Paging : Boolean;
  Generated, Shown, PageLines : Int64;
  LastShown : String;

  procedure WriteRawLine(const aLine : String);
  begin
    if ToFile then
      WriteLn(OutFile, aLine)
    else
      WriteLn(aLine);
  end;

  procedure EmitLine(const aLine : String);
  begin
    if ToFile then
      WriteLn(OutFile, aLine)
    else
      WriteLn(aLine);

    Inc(Shown);
    Inc(PageLines);

    if Aborted then
      Exit;

    if (not ToFile) and Paging and (PageLines >= Options.PageSize) then
    begin
      PageLines := 0;
      if not PausePage then
        Aborted := True;
    end;
  end;

begin
  ToFile := Options.OutputFile <> '';
  if ToFile then
  begin
    AssignFile(OutFile, Options.OutputFile);
    {$I-}
    Rewrite(OutFile);
    {$I+}
    if IOResult <> 0 then
    begin
      WriteMetaLn('Error: cannot create output file: ' +
        Options.OutputFile);
      Halt(1);
    end;
  end;

  UseColor := (Options.ColorMode = cmAlways) or
    ((Options.ColorMode = cmAuto) and (not ToFile) and StdOutIsTTY);
  Paging := (not Options.NoPause) and (not ToFile) and
    StdOutIsTTY and StdInIsTTY;

  Aborted := False;
  Generated := 1;
  Shown := 0;
  PageLines := 0;
  LastShown := '';

  Perm := cPermutation.Create(Options.Chars);
  try
    // The first permutation has no process line.
    if ((Length(Perm.Data) <= 1) or Options.OnlyPermutations) and
      IsCanonical(Perm.Data, Options.NoCyclic, Options.NoInverse) then
    begin
      EmitLine(Perm.Data);
      LastShown := Perm.Data;
    end;

    while (not Aborted) and Perm.Next(Step) do
    begin
      Inc(Generated);

      if ToFile and (Generated mod kAbortCheckEvery = 0) and
        StdInIsTTY and ReadAbortKey then
        Aborted := True;

      if (not Aborted) and
        IsCanonical(Step.After, Options.NoCyclic, Options.NoInverse) then
      begin
        if Options.OnlyPermutations then
          EmitLine(Step.After)
        else
          EmitLine(FormatStep(Step, Options.Unicode, UseColor));
        LastShown := Step.After;
      end;
    end;

    // Mark the end of the process (the permutation list already ends with it).
    if (not Aborted) and (not Options.OnlyPermutations) and
      (Length(Perm.Data) > 1) then
    begin
      if LastShown <> '' then
        WriteRawLine(LastShown + ' -> FINISHED')
      else
        WriteRawLine('FINISHED');
    end;
  finally
    Perm.Free;
    if ToFile then
      CloseFile(OutFile);
  end;

  if Aborted then
    WriteMetaLn('Aborted by user.');
  WriteMetaLn('Generated: ' + IntToStr(Generated) +
    '; shown: ' + IntToStr(Shown) + '.');
end;

var
  Options : TCLIOptions;
  ErrorMsg, WarningMsg : String;
begin
  if not ParseCommandLine(Options, ErrorMsg) then
  begin
    WriteMetaLn('Error: ' + ErrorMsg);
    WriteMetaLn('Use --help for usage.');
    Halt(1);
  end;

  if Options.ShowHelp then
  begin
    PrintHelp(ExtractFileName(ParamStr(0)));
    Exit;
  end;

  if not ValidateOptions(Options, WarningMsg, ErrorMsg) then
  begin
    WriteMetaLn('Error: ' + ErrorMsg);
    Halt(1);
  end;

  if WarningMsg <> '' then
    WriteMetaLines(WarningMsg);

  Run(Options);
end.
