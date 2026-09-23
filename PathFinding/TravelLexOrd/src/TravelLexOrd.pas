program TravelLexOrd;
{<
  See Readme.md

  (c) 2026 Chixpy https://github.com/Chixpy
}
{$mode ObjFPC}{$H+}{$inline ON}{$WARN 6058 OFF}
uses
  SysUtils, CTypes, SDL3, ucMainEng;

const
  kProgVersion = '1.0';

  // Values for first run and initial config file.
  kHeight = 200;
  kWidth = kHeight * 4 div 3;
  kScale = 900 div kHeight;
  kFullScreen = False;
  kRender = '';

var
  SDLEng : cMainEng;
  ProgName, IniName : String;

begin
  ProgName := ExtractFileName(ParamStr(0));
  IniName := ChangeFileExt(ProgName, '.ini');
  ChDir(ExtractFilePath(ParamStr(0)));

  // Seems to be a good practice with SDL3.
  SDL_SetAppMetadata(PAnsiChar(ProgName), kProgVersion,
    PAnsiChar('com.chixpy.' + ProgName));
  SDL_SetAppMetadataProperty(SDL_PROP_APP_METADATA_CREATOR_STRING, 'Chixpy');
  SDL_SetAppMetadataProperty(SDL_PROP_APP_METADATA_COPYRIGHT_STRING,
    '(C) 2026 Chixpy');
  SDL_SetAppMetadataProperty(SDL_PROP_APP_METADATA_URL_STRING,
    'https://github.com/Chixpy');
  SDL_SetAppMetadataProperty(SDL_PROP_APP_METADATA_TYPE_STRING, 'application');

  SDLEng := cMainEng.Create(ChangeFileExt(ProgName, ''), IniName, False);
  try
    // Create an initial config
    if not FileExists(IniName) then
    begin
      SDLEng.Config.Width := kWidth;
      SDLEng.Config.Height := kHeight;
      SDLEng.Config.Scale := kScale;
      SDLEng.Config.FullScreen := kFullScreen;
      SDLEng.Config.Render := kRender;
    end;

    SDLEng.Init;
    SDLEng.Run;

    // Create the config file
    if not FileExists(IniName) then
    begin
      if SDLEng.Config.Render = '' then
        SDLEng.Config.Render := SDLEng.Window.GetSupportedRenderers;

      SDLEng.Config.SaveToFile(IniName, False);
    end;
  finally
    SDLEng.Free;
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
