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

unit un.Sound;

{$Mode objfpc} {$H+}
{$COPERATORS OFF}

// ******************** interface *************************

interface

procedure playMusic(play : Boolean);
procedure playSound(id, channel : Integer);
procedure init_Sounds;

// ******************** implementation ********************

implementation

USES SDL2_Mixer,
     un.Defs,
     un.Utils,
     un.Structs;

procedure loadSounds;
VAR i : Byte;
begin
  sounds[1] := Mix_LoadWAV('sounds/eagle_has_landed.wav');
  if sounds[1] = NIL then logMessage('Soundfile: "eagle_has_landed"');
  sounds[2] := Mix_LoadWAV('sounds/explosion2.wav');
  if sounds[2] = NIL then logMessage('Soundfile: "explosion2"');
  sounds[3] := Mix_LoadWAV('sounds/jet_lp.wav');
  if sounds[3] = NIL then logMessage('Soundfile: "jet_lp"');
  sounds[4] := Mix_LoadWAV('sounds/Blaster_1.wav');
  if sounds[4] = NIL then logMessage('Soundfile: "blaster_1"');
  sounds[5] := Mix_LoadWAV('sounds/Retro_3.wav');
  if sounds[5] = NIL then logMessage('Soundfile: "retro_3.wav"');
  sounds[6] := Mix_LoadWAV('sounds/beep1b.wav');
  if sounds[6] = NIL then logMessage('Soundfile: "beep1b.wav"');
  sounds[7] := Mix_LoadWAV('sounds/honk.wav');
  if sounds[7] = NIL then logMessage('Soundfile: "honk.wav"');
  sounds[8] := Mix_LoadWAV('sounds/Space_Bubbles_2.wav');
  if sounds[8] = NIL then logMessage('Soundfile: "space_bubbles_2.wav"');

  for i := 1 to PRED(SND_MAX) do
    Mix_VolumeChunk(sounds[i], MIX_MAX_VOLUME);
end;

procedure loadMusic;
begin
  if music <> NIL then
  begin
    Mix_HaltMusic;
    Mix_FreeMusic(music);
    music := NIL;
  end;
  music := Mix_LoadMUS('music/epic-cinematic-background-248926.ogg');
  if music = NIL then logMessage('Music not found');
  Mix_VolumeMusic(MIX_MAX_VOLUME);
end;

procedure playMusic(play : Boolean);
VAR m : Integer;
begin
  if play = True then m := -1 else m := 0;
  Mix_PlayMusic(music, m);
end;

procedure playSound(id, channel : Integer);
begin
  Mix_PlayChannel(channel, sounds[id], 0);
end;

procedure init_Sounds;
begin
  loadSounds;
  loadMusic;
  playMusic(True);
end;

end.
