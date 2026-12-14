unit ucCLI;
{< Command line options and parsing for PermNarayanaPandita.

  (c) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$inline ON}

interface

uses
  SysUtils;

type
  TColorMode = (cmAuto, cmAlways, cmNever);

  TCLIOptions = record
    Chars : String;
    OutputFile : String;
    OnlyPermutations : Boolean;
    NoCyclic : Boolean;
    NoInverse : Boolean;
    Unicode : Boolean;
    ColorMode : TColorMode;
    PageSize : Integer;
    NoPause : Boolean;
    ShowHelp : Boolean;
  end;

const
  kDefaultPageSize = 20;
  kConsoleWarnLength = 6;
  kFileWarnLength = 8;

procedure InitOptions(out Options : TCLIOptions);
function ParseCommandLine(out Options : TCLIOptions;
  out ErrorMsg : String) : Boolean;
function ValidateOptions(const Options : TCLIOptions;
  out WarningMsg, ErrorMsg : String) : Boolean;
procedure PrintHelp(const ProgName : String);

implementation

function ParseColorMode(const aValue : String;
  out aMode : TColorMode) : Boolean;
begin
  Result := True;

  if (aValue = '') or (aValue = 'always') then
    aMode := cmAlways
  else if aValue = 'auto' then
    aMode := cmAuto
  else if aValue = 'never' then
    aMode := cmNever
  else
    Result := False;
end;

procedure InitOptions(out Options : TCLIOptions);
begin
  Options.Chars := '';
  Options.OutputFile := '';
  Options.OnlyPermutations := False;
  Options.NoCyclic := False;
  Options.NoInverse := False;
  Options.Unicode := False;
  Options.ColorMode := cmAuto;
  Options.PageSize := kDefaultPageSize;
  Options.NoPause := False;
  Options.ShowHelp := False;
end;

function ParseCommandLine(out Options : TCLIOptions;
  out ErrorMsg : String) : Boolean;
var
  i : Integer;
  Arg, Value : String;
  CharsSet, EndOptions : Boolean;
begin
  InitOptions(Options);
  ErrorMsg := '';
  Result := False;
  CharsSet := False;
  EndOptions := False;

  i := 1;
  while i <= ParamCount do
  begin
    Arg := ParamStr(i);

    if EndOptions then
    begin
      if CharsSet then
      begin
        ErrorMsg := 'Only one character list is allowed.';
        Exit;
      end;
      Options.Chars := Arg;
      CharsSet := True;
    end
    else if Arg = '--' then
      EndOptions := True
    else if (Arg = '-h') or (Arg = '--help') then
      Options.ShowHelp := True
    else if (Arg = '-p') or (Arg = '--permutations') then
      Options.OnlyPermutations := True
    else if (Arg = '-c') or (Arg = '--no-cyclic') then
      Options.NoCyclic := True
    else if (Arg = '-i') or (Arg = '--no-inverse') then
      Options.NoInverse := True
    else if (Arg = '-u') or (Arg = '--unicode') then
      Options.Unicode := True
    else if Arg = '--no-pause' then
      Options.NoPause := True
    else if (Arg = '-o') or (Arg = '--output') then
    begin
      Inc(i);
      if i > ParamCount then
      begin
        ErrorMsg := 'Missing value for ' + Arg + '.';
        Exit;
      end;
      Options.OutputFile := ParamStr(i);
    end
    else if Copy(Arg, 1, 9) = '--output=' then
      Options.OutputFile := Copy(Arg, 10, MaxInt)
    else if Arg = '--color' then
      Options.ColorMode := cmAlways
    else if Copy(Arg, 1, 8) = '--color=' then
    begin
      Value := Copy(Arg, 9, MaxInt);
      if not ParseColorMode(Value, Options.ColorMode) then
      begin
        ErrorMsg := 'Invalid color mode: ' + Value +
          ' (expected auto, always or never).';
        Exit;
      end;
    end
    else if Arg = '--page' then
    begin
      Inc(i);
      if i > ParamCount then
      begin
        ErrorMsg := 'Missing value for --page.';
        Exit;
      end;
      if not TryStrToInt(ParamStr(i), Options.PageSize) or
        (Options.PageSize < 1) then
      begin
        ErrorMsg := 'Invalid page size: ' + ParamStr(i);
        Exit;
      end;
    end
    else if Copy(Arg, 1, 7) = '--page=' then
    begin
      Value := Copy(Arg, 8, MaxInt);
      if not TryStrToInt(Value, Options.PageSize) or
        (Options.PageSize < 1) then
      begin
        ErrorMsg := 'Invalid page size: ' + Value;
        Exit;
      end;
    end
    else if (Arg <> '') and (Arg[1] = '-') then
    begin
      ErrorMsg := 'Unknown option: ' + Arg;
      Exit;
    end
    else
    begin
      if CharsSet then
      begin
        ErrorMsg := 'Only one character list is allowed.';
        Exit;
      end;
      Options.Chars := Arg;
      CharsSet := True;
    end;

    Inc(i);
  end;

  if Options.ShowHelp then
  begin
    Result := True;
    Exit;
  end;

  if not CharsSet then
  begin
    ErrorMsg := 'Missing character list.';
    Exit;
  end;

  Result := True;
end;

function ValidateOptions(const Options : TCLIOptions;
  out WarningMsg, ErrorMsg : String) : Boolean;
var
  i : Integer;
  Seen : array[0..255] of Boolean;
  HasRepeated : Boolean;
  OutDir : String;
begin
  WarningMsg := '';
  ErrorMsg := '';
  Result := False;

  if Options.Chars = '' then
  begin
    ErrorMsg := 'The character list is empty.';
    Exit;
  end;

  FillChar(Seen, SizeOf(Seen), 0);
  HasRepeated := False;

  for i := 1 to Length(Options.Chars) do
  begin
    if (Ord(Options.Chars[i]) < 32) or (Ord(Options.Chars[i]) > 126) then
    begin
      ErrorMsg := 'Only printable ASCII characters (32..126) are supported.';
      Exit;
    end;

    if Seen[Ord(Options.Chars[i])] then
      HasRepeated := True;
    Seen[Ord(Options.Chars[i])] := True;
  end;

  if HasRepeated then
    WarningMsg := WarningMsg +
      'Repeated characters: only distinct permutations of the multiset ' +
      'will be generated.' + LineEnding;

  if Options.OutputFile <> '' then
  begin
    OutDir := ExtractFileDir(Options.OutputFile);
    if (OutDir <> '') and not DirectoryExists(OutDir) then
    begin
      ErrorMsg := 'Output directory does not exist: ' + OutDir;
      Exit;
    end;

    if Length(Options.Chars) > kFileWarnLength then
      WarningMsg := WarningMsg + 'More than ' +
        IntToStr(kFileWarnLength) +
        ' characters: the output file can be very long.' + LineEnding;
  end
  else if Length(Options.Chars) > kConsoleWarnLength then
    WarningMsg := WarningMsg + 'More than ' +
      IntToStr(kConsoleWarnLength) +
      ' characters: the console output can be very long.' + LineEnding;

  Result := True;
end;

procedure PrintHelp(const ProgName : String);
begin
  WriteLn('Usage: ', ProgName, ' [options] <characters>');
  WriteLn;
  WriteLn('Generates the permutations of <characters> in lexicographic order');
  WriteLn('(Narayana Pandita) and shows each step.');
  WriteLn;
  WriteLn('Options:');
  WriteLn('  -o, --output <file>   Write the output to <file>.');
  WriteLn('  -p, --permutations    Show only the resulting permutations.');
  WriteLn('  -c, --no-cyclic       Skip cyclic equivalents (abc = bca = cab).');
  WriteLn('  -i, --no-inverse      Skip inverse equivalents (abc = cba).');
  WriteLn('  -u, --unicode         Use UTF-8 arrows.');
  WriteLn('      --color[=MODE]    Color output: auto (default), always,');
  WriteLn('                        never.');
  WriteLn('      --page <n>        Lines per page when pausing (default ',
    kDefaultPageSize, ').');
  WriteLn('      --no-pause        Do not pause between pages.');
  WriteLn('  -h, --help            Show this help.');
  WriteLn;
  WriteLn('Examples:');
  WriteLn('  ', ProgName, ' abcd');
  WriteLn('  ', ProgName, ' -c -i abcdef');
  WriteLn('  ', ProgName, ' -p -o perms.txt abcdefg');
end;

end.
