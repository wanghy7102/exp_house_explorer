# House Explorer

A first-person 3D exploration game built in Godot 4 with GDScript. Start in the front garden, open the front door, and explore the living room, kitchen, bedroom, and study. The HUD tracks the rooms you discover. You can keep exploring after finding all four.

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

Open `house.tscn` in Godot and switch to the **3D** workspace. The scene tree groups furnishings by room and keeps the walls and floors under **Architecture**. Select a node and press **F** in the 3D viewport to frame it.

Use the eye icon next to **Architecture → Roof and ceiling** to uncover the rooms from above. Turn it back on before saving if you want the roof visible in-game. When resizing a solid object's mesh, update its collision shape to match.

The project uses Godot's Compatibility renderer and has no external asset dependencies.
