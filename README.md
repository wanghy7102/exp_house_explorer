# House Explorer

A first-person 3D exploration game built in Godot 4 with GDScript. Explore an open kitchen, dining area and living room, four bedrooms, and an upstairs family lounge. Walk up the L-shaped stairs in the foyer or use the sliding doors to reach the patio and balcony.

## Play

1. Download the standard [Godot 4 editor for macOS](https://godotengine.org/download/macos/) and open the extracted app.
2. In the Godot Project Manager, choose **Import** and select this folder's `project.godot`.
3. Open the project and press **F5** or use **Run Project** in the top-right toolbar.

| Input | Action |
| --- | --- |
| Click or Enter | Begin or resume |
| WASD or arrow keys | Walk |
| Mouse | Look |
| E | Use the door, switch, fixture or appliance under the crosshair |
| Shift | Walk faster |
| Esc | Pause and release the mouse |

## Try the household systems

- Walk through the mudroom into the garage. Toggle a labeled breaker on the panel beside the workbench, then check a matching appliance or outlet. Green indicators show power or activity.
- Use the red water valve near the water heater to cut the supply to taps, toilets, showers and washing appliances. Turning off the heater leaves cold water available.
- Use the thermostat beside the mechanical closet to cycle through heating, cooling, fan and off. The house uses a single simulated temperature. The outdoor fan follows the HVAC controls.
- Try the garage opener beside the door, the kitchen island drawers, the patio slider and the shed. The room counter tracks eight main spaces.

Appliances use simplified on/off states. The house resets when you restart the game.

## Edit the house

Open `house.tscn` in Godot and switch to the **3D** workspace. The scene tree groups the **Ground floor**, **Upper floor**, **Roof and ceilings**, and **Yard** separately. The staircase belongs to the ground floor. Select a node and press **F** in the 3D viewport to frame it.

Use the eye icon next to **Roof and ceilings** to look into the upstairs rooms. Also hide **Upper floor** to inspect the ground floor from above. Restore visibility before saving if you want those parts to appear in-game. When resizing a solid object's mesh, update its collision shape to match.

The project uses Godot's Compatibility renderer. The brick, wood, plaster, and other surface textures are included in `textures/`.
