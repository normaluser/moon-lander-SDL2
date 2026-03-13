{*****************************************************************************
  Copyright (C) 2026 NormalUser

  This program is free software; you can redistribute it and/or
  modify it under the terms of the GNU General Public License
  as published by the Free Software Foundation; either version 2
  of the License, or (at your option) any later version.

  This program is distributed in the hope that it will be useful,
  but WITHOUT ANY WARRANTY; without even the implied warranty of
  MERCHANTABILITY OR FITNESS FOR A PARTICULAR PURPOSE.

  See the GNU General Public License for more details.

  You should have received a copy of the GNU General Public License
  along with this program; if not, write to the Free Software
  Foundation, Inc., 59 Temple Place - Suite 330, Boston, MA  02111-1307, USA.
*****************************************************************************}

unit un.Menue;

{$Mode objfpc} {$H+}    { "$H+" necessary for conversion of String to PChar !!; H+ => AnsiString }
{$COPERATORS OFF}

// ******************** interface *************************

interface

procedure init_Widgets;
procedure doWidgets;
procedure drawWidgets;

// ******************** implementation ********************

implementation

USES SDL2, SDL2_Image, SDL2_Mixer, JsonTools, sysutils,
     un.Defs,
     un.Structs,
     un.Draw,
     un.Text,
     un.Texture,
     un.Parameters,
     un.Utils;

TYPE me      = RECORD
                 txt  : String[60];                      { text }
                 x, y : Integer;                         { coordinate x, y }
               end;
     an      = RECORD
                 w, sw,
                 min, max : Integer;
               end;

CONST maxanz =  11;                                      { max Anz of Menue Points }

VAR menu        : ARRAY[1..maxanz] of me;                { Array Menu }
    ant         : ARRAY[1..maxanz] of an;                { Array Answers }
    he          : ARRAY[1..maxanz] of String[60];
    wa          : ARRAY[2..maxanz, 0..1] of String[20];  { Array Answers as String }

function toggle(a, unter, ober, wahl: Integer) : Integer;      { Number, lower limit, upper limit }
VAR w : boolean;
begin
  toggle := a;
  w := true;
  if ((wahl = 8) OR (wahl = 9) OR (wahl = 10)) then w := false;
  if w = true then
  begin
    if a > ober  then toggle := unter;
    if a < unter then toggle := ober;
  end
  else
  begin
    if a > ober  then toggle := ober;
    if a < unter then toggle := unter;
  end
end;

// *****************   DRAW   *****************

procedure blit(Texture : PSDL_Texture; x, y : Integer);
VAR dest : TSDL_Rect;
begin
  dest.x := x;
  dest.y := y;
  SDL_QueryTexture(Texture, NIL, NIL, @dest.w, @dest.h);
  SDL_RenderCopy(app.Renderer, Texture, NIL, @dest);
end;

// *****************   Stage  *****************

procedure draw_Bar(a : TSDL_Rect; wwith, vol, max : integer);
begin
  a.w := round((wwith - 4) * vol DIV max);
  SDL_SetRenderDrawColor(app.Renderer, 0, 255, 0, 255);                 { green }
  SDL_RenderFillRect(app.Renderer, @a);                                 { bar graph }
  a.x := a.x - 3;   a.y := a.y - 3;
  a.w := wwith + 2; a.h := a.h + 6;
  SDL_SetRenderDrawColor(app.Renderer, 255, 255, 255, 255);             { white }
  SDL_RenderDrawRect(app.Renderer, @a);                                 { lines }
end;

procedure drawWidgets;
var i : Byte;
    r : TSDL_Rect;
begin
  drawTextLine(app.Renderer, '>', menu[anz].x - 30, menu[anz].y, 0, 255, 0, ORD(FONT_BIG), TEXT_ALIGN_LEFT);
  for i := 1 to maxAnz do
  begin
    if i = anz then drawTextLine(app.Renderer, menu[i].txt, menu[i].x , menu[i].y,   0, 255,   0, ORD(FONT_BIG), TEXT_ALIGN_LEFT)
               else drawTextLine(app.Renderer, menu[i].txt, menu[i].x , menu[i].y, 255, 255, 255, ORD(FONT_BIG), TEXT_ALIGN_LEFT);
    drawTextLine(app.Renderer, he[anz], 600, 650, 255, 255, 255, ORD(FONT_BIG), TEXT_ALIGN_CENTER);
  end;

  for i := 2 to 7 do
  begin
    if i = anz then drawTextLine(app.Renderer, '< ' + wa[i, ant[i].w] + ' >', menu[i].x + 400, menu[i].y,   0, 255,   0, ORD(FONT_BIG), TEXT_ALIGN_LEFT)
               else drawTextLine(app.Renderer, '< ' + wa[i, ant[i].w] + ' >', menu[i].x + 400, menu[i].y, 255, 255, 255, ORD(FONT_BIG), TEXT_ALIGN_LEFT);
  end;

  for i := 8 to 10 do
  begin
    r.x := menu[8].x + 400; r.y := menu[8].y; r.w := 260; r.h :=  40;        { Gravity bar graph }
    draw_Bar(r, 284, ant[8].w, 100);

    r.x := menu[9].x + 400; r.y := menu[9].y; r.w := 260; r.h :=  40;        { Sound bar graph }
    draw_Bar(r, 284, game.SoundVol, 100);

    r.x := menu[10].x + 400; r.y := menu[10].y; r.w := 260; r.h :=  40;      { Music bar graph }
    draw_Bar(r, 284, game.MusicVol, 100);
  end;
end;

// *****************   DEMO  *****************

procedure fancy;
begin
  game.opt_fancy_Terrain := Boolean(ant[2].w);
//  he[2] := 'Fancy Terrain is set to: ' + wa[anz, ant[2].w];
end;

procedure progressive;
begin
  game.opt_prog_grav := Boolean(ant[3].w);
//  he[3] := 'progressive Gravity is set to: ' + wa[anz, ant[3].w];
end;

procedure landing;
begin
  game.opt_lp_warn := Boolean(ant[4].w);
//  he[4] := 'landing speed warning is set to: ' + wa[anz, ant[4].w];
end;

procedure variable;
begin
  game.opt_lp_bonus := Boolean(ant[5].w);
//  he[5] := 'variable landing speed is set to: ' + wa[anz, ant[5].w];
end;

procedure fullscreen_mode;
VAR flags : UInt32;
begin
//  he[6] := 'FullScreen: ' + wa[anz, ant[6].w] + '  (USE AT YOUR OWN RISK UNDER "WINDOWS")';
  if ant[6].w = 0 then flags := 0
                  else flags := SDL_WINDOW_FULLSCREEN;

  if SDL_SetWindowFullscreen(app.Window, flags) < 0 then
    errorMessage(SDL_GetError());
end;

procedure model;
begin
  if ant[7].w = 0 then
  begin
    game.miniship.Textur := game.miniship1.Textur;   { Eagle }
    Eagle.Textur         := game.lander1.Textur;
  end
  else
  begin
    game.miniship.Textur := game.miniship2.Textur;   { Rocket }
    Eagle.Textur         := game.lander2.Textur;
  end;
  Eagle.Rect.w := eagle.textur^.rec.w;
  Eagle.Rect.h := eagle.textur^.rec.h;

  blitAtlasImage(eagle.Textur, Eagle.Rect.x, Eagle.Rect.y, 0);
  digitalisiere_Eagle(Eagle.Rect.w, Eagle.Rect.h, Eagle.Rect);
//  he[7] := 'Lander Model: ' + wa[anz, ant[7].w];
end;

procedure sl_gravity;
begin
  gravity_Pr := ant[8].w;
  menu_Grav := gravity_Pr * 0.001;
  game.Gravity := menu_Grav + gravity;
  he[8] := 'Gravity: ' + intToStr(ant[8].w) + ' (Standard = 50)';
end;

procedure sound;
begin
  Mix_Volume(-1, ROUND(MIX_MAX_VOLUME * ant[9].w * 0.01));
  he[9] := 'Sound volume: ' + IntToStr(ant[9].w) + ' %';
  game.SoundVol := ant[9].w;
end;

procedure music;
begin
  Mix_VolumeMusic(ROUND(MIX_MAX_VOLUME * ant[10].w * 0.01));
  he[10] := 'Music volume: ' + IntToStr(ant[10].w) + ' %';
  game.MusicVol := ant[10].w;
end;

procedure resume;
begin
  game.Menue := False;
  app.keyboard[SDL_ScanCode_RETURN] := 0;
  app.keyboard[SDL_ScanCode_SPACE] := 0;
  saveGameParameter;
end;

procedure quit_game;
begin
  game.exitloop := True;
end;

procedure action;
begin
  case anz of
    1: resume;
    2: fancy;
    3: progressive;
    4: landing;
    5: variable;
    6: fullscreen_mode;
    7: model;
    8: sl_gravity;
    9: sound;
   10: music;
   11: quit_game;
  end;
end;

procedure init_Widgets;
CONST xx = xSizeHalf - 300;                       { x - Coord. of the Menue    }
begin
  anz := 1;                                       { Cursor preset to 1st place }
  wa[2,0] := 'Off';     wa[2,1] := 'On';          { Answer as string           }
  wa[3,0] := 'Off';     wa[3,1] := 'On';
  wa[4,0] := 'Off';     wa[4,1] := 'On';
  wa[5,0] := 'Off';     wa[5,1] := 'On';
  wa[6,0] := 'Off';     wa[6,1] := 'On';
  wa[7,0] := 'Eagle';   wa[7,1] := 'Rocket';

  menu[1].txt  := 'Resume';                        menu[1].x  := xx;    menu[1].y  := 90;
  menu[2].txt  := 'Fancy Terrain';                 menu[2].x  := xx;    menu[2].y  := 140;
  menu[3].txt  := 'progressive Gravity';           menu[3].x  := xx;    menu[3].y  := 190;
  menu[4].txt  := 'Landing Pad speed warning';     menu[4].x  := xx;    menu[4].y  := 240;
  menu[5].txt  := 'variable speed Landing Pads';   menu[5].x  := xx;    menu[5].y  := 290;
  menu[6].txt  := 'Fullscreen';                    menu[6].x  := xx;    menu[6].y  := 340;
  menu[7].txt  := 'Lander Model (Eagle / Rocket)'; menu[7].x  := xx;    menu[7].y  := 390;
  menu[8].txt  := 'Gravity';                       menu[8].x  := xx;    menu[8].y  := 440;
  menu[9].txt  := 'Sound Vol';                     menu[9].x  := xx;    menu[9].y  := 490;
  menu[10].txt := 'Musik Vol';                     menu[10].x := xx;    menu[10].y := 540;
  menu[11].txt := 'Quit Game';                     menu[11].x := xx;    menu[11].y := 590;

  { Answer String                                  lower limit answer  higher Limit answer  step size          helptext  }

  ant[1].w  := 1;                                  ant[1].min  := 0;   ant[1].max  := 0;    ant[1].sw  := 1;   he[1]  := 'Back to Game!';
  ant[2].w  := Integer(game.opt_fancy_Terrain);    ant[2].min  := 0;   ant[2].max  := 1;    ant[2].sw  := 1;   he[2]  := 'change terrain color';
  ant[3].w  := Integer(game.opt_prog_grav);        ant[3].min  := 0;   ant[3].max  := 1;    ant[3].sw  := 1;   he[3]  := 'change progressive Gravity';
  ant[4].w  := Integer(game.opt_lp_warn);          ant[4].min  := 0;   ant[4].max  := 1;    ant[4].sw  := 1;   he[4]  := 'change landing speed warning';
  ant[5].w  := Integer(game.opt_lp_bonus);         ant[5].min  := 0;   ant[5].max  := 1;    ant[5].sw  := 1;   he[5]  := 'change variable speed [next level]';
  ant[6].w  := 0;                                  ant[6].min  := 0;   ant[6].max  := 1;    ant[6].sw  := 1;   he[6]  := 'change Fullscreen (be careful!)';
  ant[7].w  := 0;                                  ant[7].min  := 0;   ant[7].max  := 1;    ant[7].sw  := 1;   he[7]  := 'change Lander Model [Eagle / Rocket]';
  ant[8].w  := gravity_Pr;                         ant[8].min  := 0;   ant[8].max  := 100;  ant[8].sw  := 1;   he[8]  := 'change Gravity (Standard 50) [0..100]';
  ant[9].w  := game.SoundVol;                      ant[9].min  := 0;   ant[9].max  := 100;  ant[9].sw  := 1;   he[9]  := 'change Sound Vol [0..100]';
  ant[10].w := game.MusicVol;                      ant[10].min := 0;   ant[10].max := 100;  ant[10].sw := 10;  he[10] := 'change Music Vol [0..100]';
  ant[11].w := 1;                                  ant[11].min := 0;   ant[11].max := 0;    ant[11].sw := 1;   he[11] := 'Quit the Game!';

  sl_gravity;       { initialise gravity }
  sound;            { initialise sound }
  music;            { initialise music }
end;

procedure doWidgets;
begin
  if (app.keyboard[SDL_SCANCODE_UP] = 1) then
  begin
    app.keyboard[SDL_SCANCODE_UP] := 0;
    DEC(anz); if anz < 1 then anz := maxanz;
  end;

  if (app.keyboard[SDL_SCANCODE_DOWN] = 1) then
  begin
    app.keyboard[SDL_SCANCODE_DOWN] := 0;
    INC(anz); if anz > maxanz then anz := 1;
  end;

  if (app.keyboard[SDL_SCANCODE_LEFT] = 1) then
  begin
    if anz = 9 then begin app.keyboard[SDL_SCANCODE_LEFT] := 1; SDL_Delay(50); end else app.keyboard[SDL_SCANCODE_LEFT] := 0;
    ant[anz].w := toggle(ant[anz].w - ant[anz].sw, ant[anz].min, ant[anz].max, anz);
    if (anz <> 1) AND (anz <> 11) then action;
  end;

  if (app.keyboard[SDL_SCANCODE_RIGHT] = 1) then
  begin
    if anz = 9 then begin app.keyboard[SDL_SCANCODE_RIGHT] := 1; SDL_Delay(50); end else app.keyboard[SDL_SCANCODE_RIGHT] := 0;
    ant[anz].w := toggle(ant[anz].w + ant[anz].sw, ant[anz].min, ant[anz].max, anz);
    if (anz <> 1) AND (anz <> 11) then action;
  end;

  if ((app.keyboard[SDL_SCANCODE_SPACE] = 1) OR (app.keyboard[SDL_SCANCODE_RETURN] = 1)) then
  begin
    if (anz = 1) OR (anz = 11) then action;
  end;
end;

end.
