# Sonic 2: the ending and the credits (the final game's)

The port's Sonic 2 still uses Sonic 1's ending and credits game modes as stand-ins (`Sonic2Screens.c`: `GM_Ending`, `GM_Credits` are Sonic 1's). The final game's are different and are to be ported from the final disassembly
(`~/Projects/reference/s2disasm`, `s2.asm` lines 13002-14400). The final boss of Death Egg (`DEZFinalBoss.c`) ends in `GameMode_Sega` until this exists.

## What the final does

`EndingSequence` (line 13002) picks one of three runs from the character and the emeralds (`Ending_Routine`): Sonic (0), Super Sonic when all 7 emeralds are held and the player is not Tails alone (2), and Tails
alone (4). It loads the character's art (`ArtNem_EndingSonic`/`EndingSuperSonic`/`EndingTails`), a flicky, an eagle and a chicken, the closing images (the final Tornado, the small Tornados, the "movie" pictures, the
"Sonic the Hedgehog 2" end image), a palette per scene (Ending Sonic / Tails / Background / Photos / Super Sonic, and the cycle) and four Enigma screen maps (`MapEng_Ending1-4`) plus the two close-ups
of the plane (`MapEng_EndingSonicPlane`, `MapEng_EndingTailsPlane`). Its objects: `CA` the cut scene at the end of the game, `CC` the trigger of the rescue plane and the birds, `CE` Sonic and Tails jumping off the plane, `CF`
the plane's helixes, `CB` background clouds, `CD` birds. The music is `MusID_Ending` ($95). `EndgameCredits` (line 13147) is entered when `Credits_Trigger` is set: the credits text screens (`ArtNem_CreditText`, the same file the
title's "SONIC AND MILES TAILS PROWER IN" card uses), `MusID_Credits` ($9E) and the "Sonic the Hedgehog 2" image at the end (`MapEng_EndGameLogo`, `ArtNem_EndingTitle`).

## What the port has

Nothing of the above: no ending art, maps, palettes or objects in `res/` (only `TitleFCredit`, the credit text art, from the title screen). `Obj_Credits` (`ObjId_Credits`) is Sonic 1's.
The music ids `mus_Credits` ($9E) and the ending's `MusID_Ending` ($95) must be checked in `SoundIds.h`.

## Stages

1. **Assets** (`tools/import_s2final_ending.pl`, like `import_s2final_title.pl`): the Nemesis art, Enigma maps and palettes copied into `res/` as they are, the sprite mappings converted with `asm2map.pl`, the animation scripts of
   `CD` and `CF` as data. Additive, nothing wired.
2. **The ending's game mode** (`GM_Ending` of Sonic 2, in the engine we have now): the setup, the three runs, the object routines `CA`, `CC`, `CE`, `CF`, `CB`, `CD`, one at a time, each with a test.
3. **The credits** (`GM_Credits` of Sonic 2): the text screens, the music, the end image, and back to the title.
4. **Wiring:** DEZ's final boss goes to the ending (`DEZFinalBoss.c` leaves `GameMode_Sega`), the sound test and level select cases, the best-ending conditions.

Shared with Sky Chase: the ending's clouds object (`CB`) is also used in SCZ (the user, 2026-11-28): build it once, and compare it with the port's Wing Fortress clouds (`Obj_SFZClouds`, `$B3`).

Open questions for the user: whether the Tails-alone and Super Sonic runs are wanted exactly as the final has them (they are in the final), and whether the credits keep the final's text or the user's own.

## Super Sonic: the end-of-act bug and its fix (user's design)

The bug (present in the final game, the betas and the Simon Wai prototype): transforming right as the act ends (after the signpost or the egg prison) makes the end-of-act code detransform Sonic at once, and he is left walking in mid-air with no control.

Fix (the way Sonic 3 & Knuckles does it: beating a boss or miniboss auto-detransforms Sonic, and nothing transforms him until the next stage; Sonic 2's equivalent of a miniboss beaten is **entering the sign zone**), a deviation in normal play: when Sonic enters the end zone (the signpost's, or the egg prison's) a Super Sonic is detransformed at once (cleanly, by the one detransform path), and the double-jump flag is **disabled completely** (not just ignored) until the next stage's start resets it. Nothing can then transform at the end. The ending's own Super Sonic route (seven emeralds) is as the game has it.

### Built (2026-11-29)

The levels' Super Sonic is in (`SuperSonic.h`, `Sonic.c`; tests `tests/test_supersonic.c`): a second jump press in the air with 50 rings and all seven emeralds transforms him (levels only: the ending's Super Sonic run is the final's own, driven by the cut scene), a ring drains each second and he is Sonic again at 0. The signpost and the egg prison call `SuperSonic_EndZone()`: a running Super Sonic is detransformed by the one detransform path and the transform stays locked until the next stage's start (`SuperSonic_LevelStart`).
Not done yet: the transformation's own animation and palette cycle (the port has only the flag, the alpha's Super animations and the glow), so the transform is instant for now.
The ending: the Death Egg star field falls behind Sonic (the DEZ level's own data and deformation, `LevelScroll_EndingDEZ`) until the rescue plane's picture wipes it for the sky; the Tails-alone run has Sonic at the plane's controls (the final's own `objB2_a` mappings, frames 4-7). The credits are a hybrid: the final's 21 screens and two of the remake's own.
