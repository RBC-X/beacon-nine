# Beacon Nine build scripts (chapter 1)

These files are the generators for every model, animation and sound in `assets/`.
They are plain text. Files that were longer than about 6,000 characters are
split into numbered parts.

## 1. Join the parts

Each part file ends where the next one starts. Join them in number order.
Do not add or remove blank lines.

```bash
cd tools/export
cat build_rbxm.py                    >  ../../tools/build_rbxm.py
cat rbxlib.py.part1.txt rbxlib.py.part2.txt rbxlib.py.part3.txt rbxlib.py.part4.txt \
                                     >  ../../tools/rbxlib.py
cat model_radio.py.part1.txt model_radio.py.part2.txt \
                                     >  ../../tools/model_radio.py
cat model_generator.py.part1.txt model_generator.py.part2.txt model_generator.py.part3.txt \
                                     >  ../../tools/model_generator.py
cat model_pump.py.part1.txt model_pump.py.part2.txt \
                                     >  ../../tools/model_pump.py
cat model_winch.py.part1.txt model_winch.py.part2.txt model_winch.py.part3.txt model_winch.py.part4.txt \
                                     >  ../../tools/model_winch.py
cat model_fresnel.py.part1.txt model_fresnel.py.part2.txt model_fresnel.py.part3.txt \
                                     >  ../../tools/model_fresnel.py
cat model_props.py.part1.txt model_props.py.part2.txt model_props.py.part3.txt model_props.py.part4.txt \
                                     >  ../../tools/model_props.py
cat make_anims.py.part1.txt make_anims.py.part2.txt \
                                     >  ../../tools/make_anims.py
cat make_audio.py.part1.txt make_audio.py.part2.txt make_audio.py.part3.txt \
    make_audio.py.part4.txt make_audio.py.part5.txt make_audio.py.part6.txt \
    make_audio.py.part7.txt          >  ../../tools/make_audio.py
```

Write the joined scripts to `tools/`, not to `tools/export/`. They find each
other and the `assets/` folders by their position in the tree.

## 2. What each script does

| File | Makes | Writes |
| --- | --- | --- |
| `rbxlib.py` | the shared helper. Builds CFrame maths, Part/Model XML, KeyframeSequence XML | nothing on its own |
| `model_props.py` | wooden crate, oil drum, coiled rope, coal bucket, storm lantern | `tools/src/*.rbxmx` |
| `model_radio.py` | maritime radio receiver | `tools/src/maritime_radio_receiver.rbxmx` |
| `model_generator.py` | diesel generator on its skid | `tools/src/diesel_generator.rbxmx` |
| `model_pump.py` | hand lever water pump | `tools/src/water_pump.rbxmx` |
| `model_winch.py` | dock winch with jib, drum and hand crank | `tools/src/dock_winch.rbxmx` |
| `model_fresnel.py` | Fresnel lens assembly | `tools/src/fresnel_lens.rbxmx` |
| `build_rbxm.py` | converts every `tools/src/*.rbxmx` to binary `.rbxm` | `assets/models/*.rbxm` |
| `make_anims.py` | KeeperWalk and KeeperIdle keyframe sequences | `assets/anims/*.rbxmx` |
| `make_audio.py` | the 11 sounds, synthesised with numpy | `assets/audio/*.ogg` |

## 3. Rebuild commands

Run these from the repository root. Python 3.11 with numpy and soundfile.

```bash
python tools/model_props.py
python tools/model_radio.py
python tools/model_generator.py
python tools/model_pump.py
python tools/model_winch.py
python tools/model_fresnel.py

python tools/build_rbxm.py      # needs Rojo: set ROJO at the top of the file
python tools/make_anims.py
python tools/make_audio.py
```

`build_rbxm.py` has `ROJO = "/tmp/rojo/rojo"` on line 11. Change that to the
Rojo binary on the build machine, or put `rojo` on the PATH and set `ROJO = "rojo"`.

## 4. The source XML

`tools/src/*.rbxmx` is not copied here. The model scripts above write those
files, so the XML is output, not input. Run the model scripts first, then
`build_rbxm.py`. The XML files are large (30 KB to 200 KB each); the scripts
that make them are small and are the better thing to keep.

## 5. The five GUI pictures

`assets/gui/` was **not** made by a script. The five PNG files came from an
image-generation tool, one prompt per picture, then a colour reduce step. There
is no generator to run, so there is no script to add here. Those five files
must be copied as binary files: use a token or a clone, or open
`assets/gui/` in the Freebuff workspace and download each PNG.
