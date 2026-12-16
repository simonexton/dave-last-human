# Dave Last Human | Stage 2.5.7a — Nigel’s first Godot screen test

Execute this brief locally on Windows. Export the finished Blender character, import it into the existing Godot project and build a standalone F6 review scene. The player should see Nigel beside Dave at gameplay scale, exercise each clip and watch him take a drink. Stop before replacing the live character.

## 1. Locate and protect the project

- Read applicable AGENTS.md, PROGRESS.md, character and art direction references. Inspect the existing Nigel encounter, menu, pump, player camera and asset conventions. Identify the actual Blender and Godot executables and versions. Use the existing project.godot. If ambiguous, ask for the project path before writing project files. Do not create a substitute project.
- Source is C:\Users\info\Downloads\Dave Last Human\Nigel_Gestures_Test_001\Nigel_Gestures_Test.blend. Read the accompanying Review.md and earlier drink and locomotion scripts for contact geometry, frame ranges and movement. Check source hash before and after. Use a fresh numbered staging directory beside the source for export scripts, logs, reports and captures.
- Record existing project changes. Preserve unrelated files. Use new dedicated asset and test paths consistent with the project. Keep the existing Nigel, Dave, main menu, gameplay scenes, project settings, input map, pump, encounter markers, signals and save data unchanged. No gameplay integration in this pass.

## 2. Export and verify all ten clips

Run Blender in a separate background process using a disposable working copy. Export a textured, skinned GLB with Nigel_Mesh and Nigel_Rig. Keep the 550 mm character height, rest pose, feet at ground level, stationary root, skin weights, materials and embedded textures. Exclude cameras, lights, proxies and preview travel. Use the installed exporter’s supported action options. Do not rely on the active timeline range. Preserve each action’s own timing at 24 fps. Inspect actual source ranges, including loop closure keys.

| Clip | Playback | Reference |
| --- | --- | --- |
| waddle_test | Loop | 1 s, 0.064 m/s |
| waddle_walk | Loop | 16/24 s, 0.120 m/s |
| hurry | Loop | 12/24 s, 0.160 m/s |
| idle | Loop | 4 s |
| curious_tilt | Once | 2 s |
| startled_lookup | Once | 1 s |
| judgement_stare | Once | 3.5 s |
| drink | Once | 3 s |
| tail_wiggle | Once | about 0.92 s |
| wing_ruffle | Once | about 1.33 s |

Inspect GLB contents and Godot's imported animations separately. Map any renamed clips explicitly. Report helper tracks or RESET separately. Verify ten distinct usable actions, duration, animated bone tracks, skin bindings, texture links, forward direction and actual rendered scale. Check tiny idle and wing motion survived import optimisation by comparing sampled poses against Blender at meaningful extrema. Correct import/export problems and re-test. Persist loop settings through reimport. Never edit the generated import cache by hand.

## 3. Build a self-contained review scene

- Use a reusable Nigel visual wrapper and separate F6 test scene. Reuse the village lighting setup and a read-only instance of Dave’s visual model without player logic. Show both characters side by side on a level surface with contact shadows and distance marks. Include the usual gameplay framing at approximately 4.5 m, rear three-quarter and close-up views. Keep the full character visible. Do not bind a second player controller or trigger the real encounter.
- Provide simple scene-local controls with visible labels for clip selection, replay, camera and a demonstration sequence. Display actual clip name, time, speed and loop mode. Start paused in neither editor nor menu — play idle immediately. Each reaction plays once then blends back to idle. Interrupting or repeating a clip must cancel outstanding callbacks cleanly.
- For the three locomotion clips, include a travel toggle. Move the wrapper at the reference speed along Nigel’s verified forward axis on a marked test lane. Keep the skeleton root in place. Check feet during several loops, stops and transitions. Include idle → startled_lookup → hurry → settle → idle. No follow behaviour or speed matching to Dave.
- Recreate the tested low trough as a disposable test prop. Recover its exact rim dimensions and horizontal offsets from the drink scripts. Set the water surface 0.300 m above the standing plane. Reset to the correct mark and facing for the drink demo. Play idle → drink → brief pause after the swallow → tail_wiggle → idle. Preserve the visible pause from the Blender preview. Keep both actions independent.
- Check bill contact against the water surface and rim. The Blender reference is local frames 27–37 with 3.64 mm peak immersion. Convert from the actual first key and sample at the imported clip time. Distinguish measured skinned geometry from a marker approximation or visual estimate. Do not claim millimetre accuracy from screenshots. The real pump remains unchanged. A side basin fed by the repaired pump is a future proposal.
- Include a judgement_stare view with Dave in the sightline. Adjust test staging rather than changing the animation. Show wing_ruffle both close up and at gameplay distance.

## 4. Validate and hand back

Reimport, reopen and test the scene. Check all ten clips, several loop boundaries, one-shot returns, rapid switching, camera framing, material appearance, foot grounding and demo resets. Verify F5 still opens the original main menu. Review new warnings or errors separately from pre-existing ones. Confirm the source hash and project diff.

Capture a short silent normal-speed Godot review MP4 if supported, otherwise a labelled set of in-engine screenshots. Include Dave and Nigel together, an everyday walk, the judgement stare, the wing ruffle and the complete drink sequence. Inspect the result. If only headless testing is possible, clearly list unverified visual checks. Do not substitute Blender renders.

Return exact paths to the GLB, wrapper, F6 scene, captures and report. Include controls, clip validation results, limitations and recommended next work. Update progress documentation if project conventions require it. Stop for player review before any live character replacement, permanent trough, companion AI or changes to Dave.
