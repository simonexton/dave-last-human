# Campsite world states · Stage 3.5

[Play guide and captures](PLAYABLE_PROLOGUE.md) · [Temporary art](CAMPSITE_ARTWORK_REQUIREMENTS.md)

## One site across two days

New Game uses Adventure.arrival. FirstMorning builds Holiday in Muddlecombe before resolving the safe spawn. At reception the single van stands at (−46, 3, 61.6). Registration fades into the same site with the van at (−58.64, 4, 75.36) and Dave still near reception facing the pitch. Approaching the door discovers pitch seven. Pitch seven uses a 12.45 × 12.5 m rectangle around the original van, with the van, door, track and oak excluded. The default tent is at (−60.88, 4, 82.45).

| State | What changes |
|---|---|
| check_in / find_pitch | Margaret, Barry and Jean are present. The tap works. The register assigns seven. |
| setting_up_camp | Bags, tent stages and furniture follow saved progress. The optional repair and meetings do not gate sleep. |
| first_evening / ready_for_bed | Tea brings sunset and lanterns. The complete setup unlocks sleep. |
| Night | A controlled tent view, static and a pulse mark 03:17. Morning rebuilds the site without resident meshes, targets or bodies. |
| Day two | Clocks have stopped. Personal effects, camp setup and notice remain. Water has failed. The morning kettle starts empty. The existing morning, water, travelling and complete stages take over. |

Reduced Motion limits idle motion, steam, fabric movement and the pulse. Graphics quality remains independent. Dialogue lives in the holiday camp script and the existing morning interactions.

Gate A opens on completion of Margaret’s conversation. Gate B is available on Day Two from either side. Hedges, a timber fence, the two gate leaves and posts replace the old lane turnback. The film still instantiates its original layout.

## Save contract

Version 5 derives Gate A from signed and village access from day. village_open stores Gate B. Each holiday.gear entry uses the stable tent, chair or table key with relative X, relative Z and Y rotation in radians around (−60, 4, 78). Presence means placed. The tent count and table and chair flags describe assembly independently. Preview transforms stay in the scene. Waking uses the tent entrance plus 2.2 m along local +Z from the tent centre. Saves with invalid footprints are checked against the same clearances as placement and refitted on reserved pads.

Version 4 saves keep their stage and use default pad positions for previously unpacked equipment. Operated pumps retain an open return route. Older Day One positions outside the arrival enclosure before registration return to reception.

Keep the first_morning save family. Version 4 adds holiday with day (1 or 2), signed, pitch, kit, tent (0–5), table, chair, tea (0 untouched, 1 carried, 2 full, 3 brewed), outside and bolt. Events record meetings, sleep and the leaflet. Morning clues and water progress stay separate. Stable milestones coalesce autosaves after about 0.65 seconds. Sleep keeps a recoverable pre-night position and a dawn save. There is no resumable mid-film state.

Older supported versions 1–3 enter Day Two with a prepared campsite and their existing progress. Migration does not invent resident conversations. Direct world runs and Adventure.fresh retain the morning start. Use F5 for the full story. Test adventures use separate storage.

## Stage 3.5 verification

[Survey, gameplay images and test report](../../Art/Environment/Muddlecombe/Review/Stage_3.5/) · [Recovery including the original measured site](../../Art/Environment/Muddlecombe/History/Pre_3.5/). Extract Game.tar into an empty folder. Original asset sources, .git, the import cache and user data remain separate.

## Verification · Stage 3.4 baseline

Windows Godot 4.8 stable, isolated profiles. Rendered main-scene automation used the New Game and Continue callbacks, watched both sequences and passed 40 checks through registration, equipment, all five tent steps, residents, bolt, tap, tea, sitting, sleep, abandoned belongings, both repairs, pump operation, Nigel, water return, second tea, radio, journal and completed reload. Simulated clicks, movement and sprint covered the reception walk and both lane directions. Some camp positions and aim were scripted and confirmations invoked directly. First-person assembly and the developer menu were also exercised. No runtime errors in the final runs.

Save regression 117 checks plus 3 after restart, morning 59 and prologue 39 passed. These include component and scene tests for skipped scenes, a half-built tent reload, changed setup order, skipped neighbours and bolt, declining sleep, pausing, saves either side of night, version 3 completion, early pump repair, empty return, reduced motion, muted playback and test presets. Four shadow settings received smoke checks. This does not establish every collision angle, every optional route permutation, sustained free exploration, release export or physical controller behaviour. Human pacing, legibility and audio balance await play review.

### Medium performance

D3D12 Forward+, RTX 3080 Ti. Each pair is 1920 × 1080 / 3440 × 1440. Current fixed-step samples used 130 warm-up frames and 120 measured frames. Frame pacing around 8.33 ms limits FPS comparisons.

| View | GPU median ms | Draw calls | Static memory MiB | Video memory MiB |
|---|---|---|---|---|
| Earlier 3.3 morning spawn | 3.005 / 3.728 | 544 / 560 | — | — |
| Current morning spawn | 2.315 / 3.049 | 514 / 549 | 201.6 / 202.0 | 1760.5 / 1990.8 |
| Pitch 07 occupied | 2.614 / 2.686 | 177 / 194 | 202.5 / 202.8 | 1766.3 / 2004.3 |
| Pitch 13 deserted | 2.686 / 2.596 | 177 / 196 | 202.5 / 202.9 | 1776.3 / 2002.5 |

07 and 13 are test stops at the same pitch under different lighting. No regression apparent in this sample. A single run cannot establish a speedup.

## Recovery

[Pre_3.4](../../Art/Environment/Muddlecombe/History/Pre_3.4/) contains Game.tar, SHA256.txt, HEAD.txt and status.txt. All 693 original files were byte-compared, including uncommitted work. Extract into a separate empty folder. For an intermediate build overlay the desired lettered archive on a disposable copy, checking for files introduced later. A–G cover transition, residents, equipment, tea, night, morning integration and testing tools. H includes final verification code and documentation. Git metadata, import cache and user saves are outside the archive. Keep the current workspace intact.
