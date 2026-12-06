# Design

## Target

The main creature of this game is a **sea serpent**, who lives in the **deep blue ocean** and preys upon **boats** that happen to cross its path. Playing should feel like you're snatching up boats one by one, ruling the seas as its king.

## Menu choices

Two items from two different groups (see the D4 guide's "The menu" tab).

| Item | Group | Done when (in your words) | Done when (in guide's words) 
| --- | --- | --- | --- |
| Levels in Text Files | Language | A new level can be added simply by adding a new .txt file to levels, nothing else required. | a parser test loads every level, and a test checks something that makes a level playable |
| Powerups | Systems | A new powerup doesn't require any rules changes other than what it modifies (ex. speed buff modifies speed), and the powerups each demonstrate their expected results when tested. | adding a fourth needs no change to the rules beyond registering it (the open/closed principle), and each has a test

## Words we use

Each word the project uses, what it means, and where it lives in code.

| Word | Meaning | In code |
| --- | --- | --- |
| qued_growth | used to represent dragon length that has not been displayed yet | `int` |
| cell | one square of the grid | `Vector2i` |
| session | one run at the game, from the first tick until it ends; owns the board and the dragon | `Session` in `core/session.gd` |
| tick | one step of the rules; the dragon moves one cell | `Session.tick()`, `Dragon.tick()` |
| tile kind | what a cell is made of, such as `floor` or `wall` | `Board.TILES`, `TILES` in `tools/build_art.py` |
| piece | one model in the kit: head, straight, turn, tail | `Kit.Piece`, `PIECES` in `tools/build_art.py` |
| powerup | used to represent a specific modifier to player/game behavior | `session.gd`, `powerupManager.gd`, `powerup.gd` and its related files in `core/powerups`. |
| pbr_material | used to represent a texture and color for the voxel engine | `build_art.py`
| level | a text file representing the layout and tiles of a single level within the game | `level.gd` and `core/levels`

## Where things live

Drawing happens in build_art.py. It uses a voxel engine to take text and turn it into voxel models, which are then passed off to blender and godot as gtlf and blend files. Events can move through the project with the session and ticks. Inside of session.gd, the game ticks at a certain speed. Each tick updates information and spawns new events if their conditions are met. (For example, if the serpent's head is on the boat, they eat it and spawn a new boat) Then, on top of session is main.gd, which is what actually runs and creates a game each time you play.

## Adding a tile kind

In order to add a tile kind, you'd first want to build it in `build_art.py`. You'd start by creating a `build_...` function, then add it to the kit as an entry in `TILES`. Then, you'd want to update the `.txt` files of whatever levels you want to add the tiles in, inside of `./core/levels`. In the legend of the files, you'd add the tile type and a reference character, and then in the level text itself, you could adjust the placement of tiles. You should then add a line to the `TILES` in `board.gd` describing what the tile actually means to the rules. The most important part is to ensure that the name of the tile in the level txt file matches that of the one given inside of `TILES`. So if you write `"spikes"` in `TILES`, the legend in the level should say `spikes`.

## Patterns, and what they bought us

| Solid Principle | Location | What It Did
| --- | --- | ---
| Open Closed Principle | `powerupManager.gd` | Makes it easy to add new powerups to the system. Modifications remain personal to each powerup, meaning each one gets added and handled by the overall system with one simple addition, so the developer can focus more on the powerup's functionality rather than form.
| Dependency Inversion Principle | `powerupManager.gd` | Defines the Powerup base with activate(). Thus, powerupManager depends on the abstract activate(), which powerups can then choose to use or define if needed.
| Single Responsibility Principle | `level.gd` | `Level.gd` is almost solely responsible for parsing a level from text and turning it into a board. This makes it very easy to understand, and also clear when it needs to be updated or is causing a problem. Its single responsibility makes testing and adjustments easier.

## One idea we carried over

### Boundary Gate

- **The Problem:** Without a boundary gate, dependencies become mixed and code gets messier. Spaghetti code becomes easy to create, and writing new functions and classes becomes a confusing mess of finding what requires what.
- **The Practice:** To prevent this, we write boundary tests across our core and other parts of our code to ensure dependencies stay where they should. We also utilized mod.ts to handle all of our importing from the core of the project so that import statements come from one place, rather than all over.
- **The Mechanism:** Normally, TypeScript made it easy to create explicit modules and exports with things like `core` and `mod.ts`. However, Godot uses scripts and class_name declarations. Thus, boundary violations have to be caught by the Deno gate exclusively, rather than through imports. This is easier to test, but harder because GDScript imports work differently than TypeScript, so tests can become confusing quickly.

## Sources we relied on

Claims about how Godot or Blender behaves, checked against the documentation for the
versions we run (Godot 4.7, Blender 5.2). Add a row when a decision depends on one.

| Claim | Source (link) | How we checked it |
| --- | --- | --- |
| Metallic Material Property Successfully Imports | [The importer supports Metal/Rough PBR (core glTF), Spec/Gloss PBR (KHR_materials_pbrSpecularGlossiness) and some extension materials.](https://docs.blender.org/manual/en/5.2/addons/scene_gltf2.html) | We built the material with and without the property and noted that the metallic effect was added when added to the code.
