# Asset sourcing and licenses

Known asset sources and licenses are recorded below. The project-owner-supplied `Lantern.fbx` has no source or license embedded in the file, so its original usage rights have not been verified; do not redistribute that file until its license is confirmed.

## Regional train coach

- Asset: Regional train coach, original model by Innerscene.
- Source: [Innerscene model page](https://www.innerscene.com/tools/library/3d-parts/regional-train-coach-4ceef1bc).
- License: [CC0 1.0 public domain dedication](https://creativecommons.org/publicdomain/zero/1.0/).
- Local file: `godot/assets/models/regional_train_coach.glb`; Godot also imports the model's embedded texture maps alongside it.
- Use in this project: retained in the asset folder, but no longer used by the active train scene after the interior model replacement.
- The model page identifies the model as an original Innerscene asset and states CC0; attribution is not required, but this record preserves provenance.

## Bunk bed

- Asset: STACK 90 - Bunk Bed, original model by Innerscene.
- Source: [Innerscene model page](https://www.innerscene.com/tools/library/3d-parts/stack-90-bunk-bed-0e2e141c).
- License: [CC0 1.0 public domain dedication](https://creativecommons.org/publicdomain/zero/1.0/).
- Local file: `godot/assets/models/innerscene_bunk_bed.glb`.
- Use in this project: retained in the asset folder, but no longer used by the active train scene after the interior model replacement.
- The model page identifies it as an original Innerscene asset and states CC0; attribution is not required, but this record preserves provenance.

## Indian train interior and exterior

- Asset: Indian Train – Interior & Exterior, original model by nayan pachori (`@nayanpachori19`).
- Source: [Sketchfab model page](https://sketchfab.com/3d-models/indian-train-interior-exterior-851bcf9b30bc4727acb888ba37fef8fb).
- License: Free Standard, as shown on the model page. Sketchfab's [license guidance](https://help.sketchfab.com/en/articles/16152217-downloading-3d-models) says Standard-licensed assets may be used worldwide in all media and derivative works, commercially or non-commercially; its [credit guidance](https://help.sketchfab.com/en/articles/16152215-crediting-users-for-3d-model-downloads) says credit is not required for Standard-licensed downloads.
- License note: Free Standard is not a Creative Commons or CC0/open-source license. This model was supplied by the project owner and explicitly selected for use in the game.
- Local file: `godot/assets/models/indian_train_coach/Train_Prefab (1) Variant.fbx` and its bundled textures.
- Use in this project: reused for the Act 1 carriage and all four connected mission coaches. The FBX's texture paths did not match the bundled filenames, so compatible PNG copies are kept under `godot/assets/models/indian_train_coach/hiding/moels/Texturesd/` for Godot import.

## Lantern model supplied by the project owner

- Asset: `Lantern.fbx`, supplied directly by the project owner.
- Local file: `godot/assets/models/lantern/Lantern.fbx`.
- Source/license: the FBX contains no source URL or license statement, and the original listing has not been identified. Do not redistribute this model or describe it as open-source/CC0 until its source license is confirmed.
- Use in this project: used for the pocket-lantern pickup and the thrown lantern orb; project-authored brass and warm-glow materials are applied at runtime.

## Vintage lunchbox

- Asset: Vintage 1954 Superman Lunchbox – Joseph Morris, by `jamorris5`.
- Source: [Sketchfab model page](https://sketchfab.com/3d-models/vintage-1954-superman-lunchbox-joseph-morris-5693d2fde1244ccf84fc19b22fc4dff0).
- License: [CC Attribution (CC BY)](https://creativecommons.org/licenses/by/4.0/), as shown on the model page. Attribute the model to `jamorris5` and link to the model page when distributing the game or asset.
- Local files: `godot/assets/models/vintage_superman_lunchbox/source/LunchboxMorris.fbx` and the accompanying files in `godot/assets/models/vintage_superman_lunchbox/textures/`.
- Use and changes in this project: Act 1 tiffin keepsake visual. Original model geometry is retained; its placement is adjusted for the carriage table, and its FBX material slots are connected to the bundled base-color, normal, metallic, and roughness maps in `godot/scripts/lunchbox_visual.gd`.
- Rights note: the artist's CC BY license covers the model as offered by the artist; it does not independently establish rights to Superman character artwork, logos, or trademarks depicted on the modeled lunchbox. Those separate rights have not been verified.

## Project-created assets

- Other scene geometry uses Godot primitive meshes and shapes, with transforms and materials authored in this project.
- `locked_chime.wav` and `signal_bell.wav` are generated for this project; they contain no sampled third-party audio.
- Act 3's steps, summit, logbook, and mirror are assembled from project-authored primitive geometry.

## Train running ambience supplied by the project owner

- Asset: `imgmidi-railway-train-339502.mp3`, supplied directly by the project owner.
- Local file: `godot/assets/audio/train_running_ambience.mp3`.
- Source/license: no source URL or license statement is embedded in the MP3; usage rights have not been verified.
- Use in this project: low-volume, looping global ambience managed by `godot/scripts/train_ambience.gd`, which persists across scene changes.

## Spiral notebook supplied by the project owner

- Asset: `Notebook.glb` and the notebook texture files supplied in `spiral-notebook-3d-product-visualization.zip`.
- Local files: `godot/assets/models/spiral_notebook/source/Notebook.glb` and `godot/assets/models/spiral_notebook/textures/`.
- Source/license: the archive and GLB contain no source URL or license statement; usage rights have not been verified.
- Use in this project: Act 1 notebook keepsake visual, rotated flat and scaled to fit the existing table. The GLB contains its PBR materials and textures.

## Industrial lever supplied by the project owner

- Asset: `Lever.glb`, titled “Metasiberia — Industrial Lever (Animated)” in the supplied archive.
- Local files: `godot/assets/models/industrial_lever/source/Lever.glb` and the accompanying files in `godot/assets/models/industrial_lever/textures/`.
- Source/license: the archive contains no source URL or license statement. The model appears in Sketchfab's [mechanism model listing](https://sketchfab.com/tags/mechanism), but its individual page and license were not verified.
- Use in this project: visual and pull animation for all three Act 3 brake-sequence levers. The supplied GLB embeds textured materials; `coach_task_interactable.gd` plays its animation on `E` while retaining the existing sequence logic.
