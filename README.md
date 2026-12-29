# House Explorer

A first-person 3D exploration game built in Godot 4 with GDScript. Start in the front garden and discover five rooms across two floors. Take the stairs from the rear hall to the study and guest bedroom, or open the back door to step into the yard. The HUD tracks the rooms you discover.

## Play

1. Download the standard [Godot 4 editor for macOS](https://godotengine.org/download/macos/) and open the extracted app.
2. In the Godot Project Manager, choose **Import** and select this folder's `project.godot`.
3. Open the project and press **F5** or use **Run Project** in the top-right toolbar.

| Input | Action |
| --- | --- |
| Click or Enter | Begin or resume |
| WASD or arrow keys | Walk |
| Mouse | Look |
| E | Open or close the door you are looking at |
| Shift | Walk faster |
| Esc | Pause and release the mouse |

## Edit the house

Open `house.tscn` in Godot and switch to the **3D** workspace. The scene tree groups the ground-floor rooms, staircase, **Upper floor**, and **Garden** separately. Select a node and press **F** in the 3D viewport to frame it.

Use the eye icon next to **Upper floor → Roof and ceiling** to look into the upstairs rooms, or hide **Upper floor** to inspect the ground floor from above. Restore visibility before saving if you want those parts to appear in-game. When resizing a solid object's mesh, update its collision shape to match.

The project uses Godot's Compatibility renderer. The brick, wood, plaster, and other surface textures are included in `textures/`.
