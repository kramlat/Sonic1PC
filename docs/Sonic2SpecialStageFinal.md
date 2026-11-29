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
