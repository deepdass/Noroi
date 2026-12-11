# Chapter 01 — hospital floor plan

The active scene is `Maps/Chapter01.tscn`. The player starts in patient room 101 beside a hospital bed.

## Connected areas

- **Patient ward:** rooms 101–108 connected by the long main corridor.
- **Treatment / recovery wing:** recovery rooms, procedure rooms and a resuscitation suite.
- **Service wing:** staff rooms, records, storage and maintenance store.
- **Reception:** public waiting area, reception desk and main entrance vestibule.
- **Diagnostics wing:** examination rooms, consultation room, radiology control and imaging preparation, ending in an imaging suite.

## Construction

Patient and private rooms are instanced from the supplied Imersa Studios glTF prefabs. Corridor floors, ceilings and wall runs use textures from the same kit, with door-sized openings aligned to the room prefab frames. Static collision is generated for walkable floors, walls and major furniture. The map contains no enemy instances; the existing enemy scenes and scripts are left untouched.

## Starting the level

Run the project with F5 and choose **Hospital**, or open `Maps/Chapter01.tscn` and press F6.

## Validation status

The scene and scripts have been updated on the feature branch and source paths were checked against the repository. A Godot editor import and in-engine playtest have not been run in this environment. Check the first import for missing external resources, then test door alignment and collision in-game.
