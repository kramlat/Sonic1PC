# Sonic 2 special stage: the update to the final game's

The port's stage is Beta 4's (`docs/Sonic2SpecialStageB4.md`), running in the engine we have now. The roadmap item is to bring it to the final's (`s2disasm`: `SpecialStage` at s2.asm line 6537). The user's rules: keep the current engine base (the final compresses
its data only because the ROM loads slowly; the C version does not need that), final fidelity, and the remake's own extension of special stages A to D (a second page, for the versus tie breakers) stays open.

## Measured against Beta 4 (2026-11-29)

* **Same:** the 56 track segments and the stage art that matter (rings, PvP text, the diagonal shadow; the others differ by one trailing byte), the main palette and the results palette, the star art. The perspective data is the final's but for one byte (offset 6577: $40 in Beta 4, $67 in the final).
* **Different:** the stage layouts (7 stages: 46, 44, 44, 56, 44, 62 and 74 steps) and the objects' lists (7: 489, 723, 1028, 843, 939, 1353, 1491 bytes) are not Beta 4's at all; all ten palettes (the seven stages' and the three of the versus play); the ring requirements (two tables, Team and Alone, below); the emerald's art (583 bytes, Beta 4 276) and palette; the results art.
* **The versus play** in the final runs stages 4 to 6 (`loc_8E3A`: stage 4, then +1 for each tie breaker) with the other palettes (`SpecialStage_Palettes` entries 7 to 9): no stages of its own. The port's stages 7 to 9 stay as copies of 4 to 6 with the rings' check where the emerald's was (Beta 4's versus rounds).
* **Ring requirements** (`SpecialStage_RingReq_Team`/`_Alone`, 4 a stage, the last unused): Team 40,80,140 / 50,100,140 / 60,110,160 / 40,100,150 / 55,110,200 / 80,140,220 / 100,190,210; Alone 30,70,130 / 50,100,140 / 50,110,160 / 40,110,150 / 50,90,160 / 80,140,210 / 100,150,190. Team is the Sonic and Tails game, Alone is either alone.

## Stages

1. **Data (done 2026-11-29).** `tools/import_s2final_ss.pl` writes the final's layouts, objects (as ten stages), perspective data and ten palettes over Beta 4's files (names kept: `SSData/B4Map1` layouts, `B4Map2` objects, `B4Map0` perspective, `S2Palette/SSB4Stage1-7`, `SSB4Vs1-3`), and adds `SSFinalEmeralds`, `SSFinalEmerald` (palette) and `SSFinalResults` (art, not wired). `SS4Stage_Required` has the two ring tables. Tests adjusted: the stage lists are up to 74 steps; the rings test puts the rings in the middle lane because its world stands on one segment.
2. **The emerald and the results screen** with the final's art and palette (the emerald object `$59`'s frames, the card).
3. **The final's code differences** in the stage's loop (to be measured: `SSTrack_Draw`, `SSObjectsManager`, the START banner and the ring requirement text, the checkpoint gates, the 2P flow), one at a time with tests.
4. **Versus**: the tie breakers' stages 4 to 6 with the 2P palettes; the remake's A to D page.
5. **Play test** (the user's, later).

## Stage 2 and the emerald (2026-11-29)

* **Results screen (done):** object $6F ported (`SpecialResults.c`, mapping `SSFinalResultsCard`), viewer `SONIC2_SS_RESULTS`.
* **The emerald ($59):** the final's art ("Emerald from special stage.nem") decodes byte-identical to the art the port already loads, so only the palette changed: `EmeraldColours` reads the final's `SS Emerald.bin` (three words a stage, line 4 colours 11-13, loc_35F76) instead of Beta 4's table. `SSFinalEmeralds` (art) therefore stays unused.
* **Next:** measure the final's stage loop against Beta 4's (SSTrack_Draw, SSObjectsManager, START banner, checkpoint text, 2P flow), then the versus tie breakers.

## Stage 3 measured (2026-11-29): what differs in the stage loop

The loop's structure (SpecialStage, s2.asm 6537) matches Beta 4's. The differences are in the objects and the palette cycle:

* **Done:** PalCycle_SS star twinkle (line 0 colours 14/15, every 4th frame, 8 greys, second star starts at 4).
* **Checkpoint system (not done, the big one):** the final's list markers are $FF end, $FE checkpoint message, $FD emerald (message in 2P), $FC checkpoint without ring check (`SS_NoCheckpoint_flag`). Beta 4's port treats $FC as the edge-colour flash (PaletteFlash, colour 7 of line 3): the final has no such flash. The final's checkpoint is Obj5A: on a straight track a rainbow arc of 7 sprites (`Obj5A_Rainbow_Positions`, frames 0,1,1,1,2,4,6,8,9) with palette cycling of the track's three lights (`SSRainbowPaletteColors`), then the winged hand (frames $14 wings, $15 hand, thumb down on fail) and the words GET / RINGS / COOL! / NOT / ENOUGH (text flies out via CalcAngle), `SS_Check_Rings_flag` ends the stage after $30 frames and a fade. The port's gate/emblem ($5A, Obj_SS4Emblem) is Beta 4's.
* **RINGS TO GO counter (not done):** Obj5A_CreateRingsToGoText: "RING S TO GO" sprites with a BCD count (1 to 3 digits), flashing 6/8 frames, hidden after 12 frames of zero, shifted 8 px left under 2.
* **2P flow:** `SS2p_RingBuffer`, per-act ring reset (`Obj5A_VSReset`), "MOST RINGS WINS", TIE, act 3 handing over to the results: next stage.

## Stage 3c (2026-11-29): RINGS TO GO, and the $FC marker

* `$FC` in the object list now starts the RINGS TO GO count (the final's Obj5A with the no-checkpoint flag); Beta 4's edge-colour flash (`PaletteFlash`) is gone, the final has none. The count (`Obj_SS4RingsToGo`): digits at x $5A/$52/$4A, "RING" at $68.., S at $88 (hidden and the rest 8 left when 1 or 0 left), "TO GO!" at $98..; flashes 6 frames in 8; stays 12 frames at zero; hidden while a checkpoint's or the emerald's words are up (`msg_hidden`), not in versus. Seen in play: "18 RINGS TO GO!".
* Not yet: the rainbow arc's exact positions/frames vs the port's gate arch, the checkpoint's `SS_NoCheckpoint`/straight-track rule, 2P flow.

## Stage 3d (2026-11-29): checkpoint timing

The gate's arch (9 rows, frames 0,1,1,1,2,4,6,8,9) is identical to the final's `Obj5A_Rainbow_Positions`. Timings changed to the final's: hand, wings and words stay $46 frames (Beta 4: $3C); a passed gate's "GET n RINGS" follows after $46; a failed early gate ends the stage $46+$30 frames after the hand appears. Still open: the straight-track-only rule for the rainbow, the 2P flow (ring buffer, MOST RINGS WINS, act 3).

## Stage 3e (2026-11-30): checked, nothing to change

* **START banner (Obj5F):** the port's `Obj_SS4Start` already matches the final's: starts at (128,-64), falls at $100, stops at y $48, waits $F frames, scatters the seven pieces at speed 8, $1E frames later the stage starts and "GET n RINGS" appears (versus: the two phrases).
* **Rainbow on straight tracks only:** the final's Obj5A_Init waits until the track mapping is a straight one; the port's gate starts when the segment of place $14 has gone (`loc_319DC`), the same intent by Beta 4's mechanism. Kept.
* **Left for stage 4:** the versus flow against the final's (`SS2p_RingBuffer`, act 3, MOST RINGS WINS, TIE, stages 4-6 with the 2P palettes) and the remake's A-D tie-breaker page. Stage 5 is the user's play test.

## Stage 4a (2026-12-01): the versus round words

The round's result words follow the final: Sonic's round $C, the other's $E, a draw $10 (the port's `VersusSentence` already had the final's numbering). New: where the name is Tails (`!options_miles_swap`, the same switch the results screen uses) the other's round reads "TAILS WINS!" (the final's $14, `byte_35CDB`); the prototype name keeps "MILES WINS!". Still to compare: the final's per-act ring buffer (`SS2p_RingBuffer`, `Obj5A_VSReset`), the score bytes (`SS_2P_BCD_Score`: +$10 Sonic, +1 the other, tie +$11 less $10), act 3 handing over to the versus results, and the A-D tie-breaker page.

## Stage 4b (2026-12-01): the versus round's words and end, as the final has them

* After a round that is not the last, the words that say what the next one asks are the final's `$A` (MOST RINGS WINS: `Obj5A_Handshake` and `Obj5A_MostRingsWin`), where Beta 4 had `$12` (WIN TWICE WIN ALL!, which the final never prints).
* A draw's TIE! words stay $46 frames, then the next round's words, or after the third round the stage ends with no music fade.
* After the third round that has a winner the music fades and the stage ends $30 frames after the hand has gone; an early gate's fail in the ordinary stage fades the music $30 frames before the end too.
* Still to compare: the results page the stage leads to (`SS2p_RingBuffer` and the score bytes against the port's `VersusFlow`), the stages 4-6 with the 2P palettes, the A-D tie-breaker page.
