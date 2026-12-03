# Vexel rigging extension — initial foundation

This branch adds a native GameMaker script resource, `vexel_rigging`, for rig metadata independent of Modelbench's editable model geometry.

## Current scope

- Create a rig-map document.
- Add and delete joints (optionally deleting descendants or reparenting them).
- Change a joint's parent with cycle prevention.
- Store pivot coordinates, three bend-axis flags, and a Mixamo bone name.
- Serialize and validate version-1 rig-map JSON.

## Rig-map JSON

```json
{ "format": "vexel-rig-map", "version": 1, "joints": [{ "id": "root", "name": "Hips", "parent_id": "", "pivot": [0,0,0], "bend_axes": [true,false,false], "mixamo_bone": "Hips" }] }
```

Pivot coordinates are model-local coordinates. Bend-axis flags are X/Y/Z in that same local coordinate convention. The Mixamo field is a mapping label, not an automatic retargeting implementation.

## Current limitations

This is the data/model layer only. It does **not** yet add viewport joint handles, drag interaction, hierarchy UI, `.mimodel` rig persistence, or Vexel `.miframes` export. The project uses GameMaker event-driven UI and those integrations need to be added against its existing viewport and element-selection lifecycle; claiming those features from this first commit would be misleading.

The script is a native project resource and is not yet called by the existing UI. Next step is to wire it into a dedicated Rigging mode, then implement screen/world coordinate conversion and draggable joint handles in the actual preview viewport.