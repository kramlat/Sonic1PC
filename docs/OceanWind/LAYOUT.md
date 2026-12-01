# Ocean Wind chunk sheets (concept pass, 2026-11-30)

128x128 chunks, 16 columns wide (room for the 256-chunk limit: 16 x 16). Chunk number = row*16 + column. Genesis colour steps; transparent background. Spikes are an object, not a chunk.

## Foreground (OWZ_foreground_chunks.png, 16 x 6)
Surface heights: low = y 96, high = y 32 (ground pieces join at those).
* Row 0 (0-15): 0 empty, 1 solid sand, 2 flat low, 3 flat high, 4 gentle up, 5 gentle down, 6/7 45 degree sand ramp up/down, 8 hump, 9 four small bumps, 10 low hump, 11 step high->low, 12/13 steep S-curve bank up/down (96 px), 14 shoreline, 15 flat mid (y 64).
* Row 1 (16-31): 16-17 big hill (2 wide), 18-19 long gentle slope up (2 wide), 20-21 long slope down (2 wide), 22 striped parasol, 23 palm, 24 palm mirrored, 25 cliff face, 26 cliff top (grass edge, sand slope), 27 X-braced pillars, 28 high deck on posts, 29 pier middle, 30 pier left end, 31 pier right end.
* Row 2 (32-47): 32/33 wooden plank bridge up/down (rise 64, rails), 34/35 steep wooden ramp 45 degrees up/down, 36/37 kicker (curved launch ramp) right/left, 38 wooden hump bridge, 40 plank floor on posts, 41 lounger, 42 surfboards, 43 sandcastle, 44 beach ball and towel, 45 blue parasol, 46 crate and barrel, 47 life ring on post.
* Row 3 (48-63): 48-49 wooden corkscrew (2 wide), 50-51 corkscrew with rail (2 wide).
* Rows 4-5: wooden loop-de-loop, 2 x 2 chunks at columns 0-1 (chunks 64, 65 / 80, 81); ground at y 224 of the 256 px block, running radius 104.

## Background (OWZ_background_chunks.png, 16 x 4)
* Row 0: 0-7 sky bands (dark to pale, dithered joins), 8-11 sky with clouds, 12-13 big cloud (2 wide), 14 small clouds, 15 wisps.
* Row 1: 0 horizon (sky above y 60, sea below), 1-3 island pieces, 4-5 far cliff with grass top, 6-7 horizon with shifted ripples (animation frames).
* Row 2: 0-3 sea, four ripple frames (shift 8 px), 4 deep sea, 5 shoreline foam into sand.
* Row 3: 0-2 far cliff pieces with an arch (concept art), 3-4 distant timber trestle over the sea.

## v2 (2026-11-30, after the user's loop edits)
`OWZ_foreground_chunks_user_edit.png` is the user's edited sheet, untouched. `OWZ_foreground_chunks_v2.png` is made from it by `reshade_and_connect.pl` (input renamed to `user.pam`, i.e. `magick <user_edit>.png -depth 8 user.pam`):
* Loops re-shaded: five-tone wood lit from the upper left, plank seams and bolts, white running edge on the inside, one dark outline; the floor is drawn like the piers' deck (frost line, plank seams every 16 px), posts and the loop's vertical leg shaded as cylinders like the piers' posts.
* Third loop: chunks 68-69 / 84-85, the second loop mirrored (entry from the right).
* Connectors, row 3, to carry a loop's floor (deck top at y 96 of its lower chunk, the same height as the flat-low sand) into piers:
  52 low pier middle with rails; 53 deck full width, rail starts at x 16; 54 mirrored (rail ends at x 111); 55/56 pier ramp up/down from the floor (y 96) to the pier deck (y 48), with rails; 57 plain floor on posts (the loops' own floor); 58 sand to floor; 59 floor to sand; 60 posts only, to carry a deck down through chunks below.
