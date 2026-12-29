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

The main scene builds the house, furnishings, lighting, and player at runtime. It uses Godot's Compatibility renderer and has no external asset dependencies.
