# Motion Lab 07 · Franka Panda

Explore a Franka Panda workbench in MuJoCo Studio, edit the room in Blender, or replay a contact test that pushes a 75 g cube across the table. This standalone example includes the models, textures, launchers and regression data from [MuJoCo Skills](https://github.com/coolbeevip/mujoco-skills).

![Franka Panda and test cube in MuJoCo Studio](renders/studio.png)

[Lab overview](renders/overview.png) · [Filament preview](renders/hero.png) · [Contact close-up](renders/contact.png)

## Run the simulation

Use Python 3.12. The [pinned dependencies](requirements.txt) include MuJoCo and MuJoCo Studio 4.0.0. Run these commands in a terminal.

```bash
git clone https://github.com/coolbeevip/mujoco-panda-lab.git
cd mujoco-panda-lab
python3.12 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
python tools/mujoco_viewer.py scene.studio.xml --backend studio --key ready --camera hero --paused
```

Click **Run** to start. On macOS, double-click [open_studio.command](open_studio.command) for subsequent launches. The launcher looks for the local virtual environment first and falls back to `python3`. Set `MUJOCO_STUDIO_PYTHON` to override the interpreter.

To inspect and resume the paused session from a second terminal, run these commands from the repository root.

```bash
source .venv/bin/activate
python tools/mujoco_cli.py --scene scene.studio.xml info
python tools/mujoco_cli.py --scene scene.studio.xml resume
```

For the classic viewer, run `python tools/mujoco_viewer.py scene.xml --backend classic --key ready`.

## Choose a scene

The lab is open at the front and overhead. Coordinates are in metres with Z up. The bench is 0.86 m high and the robot base is fixed at (-0.32, 0, 0.86).

| File | Purpose |
| --- | --- |
| [scene.studio.xml](scene.studio.xml) | Interactive Studio scene with Blender details and color, roughness and normal maps. Decorative meshes do not collide. Keep `studio/`, `environment/`, `robot.xml` and `panda/` together. |
| [scene.xml](scene.xml) | Physics baseline for experiments, validation and the classic viewer. Select the `ready` keyframe explicitly in both scenes. |
| [panda_lab.blend](panda_lab.blend) | Editable Blender 5.2.1 project with the robot, cube, six cameras, lighting and packed textures. Use Material Preview. Each link is a separate mesh in the ready pose. Control the joints in MuJoCo. |
| [laboratory.blend](laboratory.blend) | Environment source. Objects tagged with `mj_role` export as static collision or visual geometry. |
| [panda_lab.glb](panda_lab.glb) | Static model with embedded textures. The offline Filament preview uses its own directional and ambient lighting. The screen plots are decorative and the tray parts are fixed. |

## Check collisions

Run the headless checks with Python assertions enabled. Omit the `-O` flag.

```bash
python tools/mujoco_scene_check.py scene.xml --key ready --idle-seconds 5 --audit-collisions
python tools/validate.py
python tools/validate_studio.py
```

| Test | Recorded result with MuJoCo 4.0.0 |
| --- | --- |
| Idle and collision geometry | Both validators check the 13 upstream Panda collision meshes, hold ready controls for one second of settling and five seconds of monitoring, and require uninterrupted sample support after settling. Use a fresh path with `--report` for per-joint measurements. |
| Reset and repeatability | Zero initial contacts. Two 800-step trials with small actuator inputs produced identical states. |
| Drop on bench and floor | A free 50 mm, 75 g cube fell 61 mm in each 500-step trial. Both first contacts occurred at step 57 and the cube settled on each surface. |
| Finger approach | The test stops at first contact with the bench. |
| Push | Over 3,150 steps, joint and gripper commands moved the cube 105.97 mm along X without overwriting its pose. Peak penetration was 0.654 mm. |

The [training contract](training_contract.json) describes the cube's stiffer soft contacts. [Step 1,876](contact.json) produced the [push view](renders/push.png) and [contact detail](renders/contact.png). The checks use behavioral bounds because results can vary across versions. Compare the [current baseline](validation.json) with the [archived 3.7.0 run](validation-3.7.json), which measured 107.72 mm of travel and 0.472 mm of peak penetration.

The room uses oriented boxes for collision geometry and one shared proxy for the tray parts. Panda retains its upstream self-collision settings. Coverage is limited to the tests above. Grasping, transport, exhaustive joint configurations and hardware use remain untested. No trained policy is included.

## Assets and licenses

- Original project code uses the [MIT license](LICENSE). The [Panda model](https://github.com/google-deepmind/mujoco_menagerie/tree/0b8773ab17a2472e819ac366cd9f73d4df352435/franka_emika_panda) is preserved in [panda/](panda/) under [Apache 2.0](panda/LICENSE). The derived [robot.xml](robot.xml) adjusts asset paths, the mount, TCP and fingertip names. The keyframe lives in the scene. The display model uses darker black parts for contrast.
- [Poly Haven Wood Table 001](https://polyhaven.com/a/wood_table_001) and [ambientCG Concrete034](https://ambientcg.com/view?id=Concrete034) provide 1K color, OpenGL normal and roughness maps. See the [wood](materials/wood/source.json) and [concrete](materials/concrete/source.json) manifests for provenance and checksums.
- The wall credits [MuJoCo Skills](https://github.com/coolbeevip/mujoco-skills). [lab.py](tools/lab.py) calls [wall_sign.py](tools/wall_sign.py) to build the lettering and icon as 5 mm thick decorative meshes. The [GitHub Octicon](https://github.com/primer/octicons/blob/main/icons/mark-github-24.svg) includes its [MIT license](tools/OCTICONS-LICENSE).

## Rebuild the models and Filament previews

Work in a disposable copy. Back up `environment/`, both Blender files and all existing outputs first. Use Blender 5.2, Node.js 18+ and Chrome with WebGL 2. Adjust the macOS Blender path as needed. Run `--record` only when deliberately updating the baseline and review the resulting measurements and training contract.

```bash
BLENDER=/Applications/Blender.app/Contents/MacOS/Blender
"$BLENDER" -b --factory-startup --disable-autoexec --python-exit-code 1 --python tools/lab.py
python3 tools/assemble.py build
"$BLENDER" -b --factory-startup --disable-autoexec --python-exit-code 1 laboratory.blend --python tools/finish.py -- build
npm ci --prefix tools/filament --ignore-scripts
node tools/filament/render.cjs build/job.json
python3 tools/validate.py --record
python3 tools/contact_view.py push
"$BLENDER" -b --factory-startup --disable-autoexec --python-exit-code 1 laboratory.blend --python tools/finish.py -- push
node tools/filament/render.cjs push/job.json
```

To keep hand edits to `laboratory.blend`, replace the first Blender invocation above with the following export.

```bash
"$BLENDER" -b --factory-startup --disable-autoexec --python-exit-code 1 laboratory.blend --python tools/blender_to_mjcf.py -- --out-dir environment
```

After changing the physics or room, rebuild the Studio meshes and XML and rerun both validators. The supplied Studio textures are PNG copies of `materials/{wood,concrete}/{color,roughness,normal}.jpg` at the original resolution. If you change a map, convert it to `studio/<folder>_<map>.png` before validating.

```bash
"$BLENDER" -b --factory-startup --disable-autoexec --python-exit-code 1 laboratory.blend --python tools/studio_lab.py
python tools/validate.py
python tools/validate_studio.py
```
