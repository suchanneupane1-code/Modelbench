/// Vexel rig metadata helpers for Modelbench.
/// Rig metadata is separate from model parts and geometry.
/// Schema: {format:"vexel-rig-map", version:1, joints:[{id,name,parent_id,pivot,bend_axes,mixamo_bone}]}
function vexel_rig_map_create()
{
    return { format: "vexel-rig-map", version: 1, joints: [] };
}
function vexel_rig_joint_add(rig, joint_name, parent_id, pivot)
{
    if (!is_struct(rig) || rig.format != "vexel-rig-map" || !is_array(rig.joints)) return undefined;
    if (is_string(parent_id) && parent_id != "")
    {
        var found_parent = false;
        for (var i = 0; i < array_length(rig.joints); i++)
            if (rig.joints[i].id == parent_id) found_parent = true;
        if (!found_parent) return undefined;
    }
    var joint_id = "joint_" + string(get_timer()) + "_" + string(irandom(999999));
    var safe_pivot = is_array(pivot) && array_length(pivot) >= 3 ? [pivot[0], pivot[1], pivot[2]] : [0, 0, 0];
    array_push(rig.joints, {
        id: joint_id, name: string(joint_name),
        parent_id: is_string(parent_id) ? parent_id : "",
        pivot: safe_pivot, bend_axes: [true, false, false], mixamo_bone: ""
    });
    return joint_id;
}
function vexel_rig_joint_delete(rig, joint_id, delete_children)
{
    if (!is_struct(rig) || !is_array(rig.joints)) return false;
    var remove_ids = [joint_id];
    if (delete_children)
    {
        var changed = true;
        while (changed)
        {
            changed = false;
            for (var i = 0; i < array_length(rig.joints); i++)
            {
                var j = rig.joints[i];
                if (array_contains(remove_ids, j.parent_id) && !array_contains(remove_ids, j.id))
                { array_push(remove_ids, j.id); changed = true; }
            }
        }
    }
    else
    {
        var parent_id = "";
        for (var i = 0; i < array_length(rig.joints); i++)
            if (rig.joints[i].id == joint_id) parent_id = rig.joints[i].parent_id;
        for (var i = 0; i < array_length(rig.joints); i++)
            if (rig.joints[i].parent_id == joint_id) rig.joints[i].parent_id = parent_id;
    }
    var kept = [];
    for (var i = 0; i < array_length(rig.joints); i++)
        if (!array_contains(remove_ids, rig.joints[i].id)) array_push(kept, rig.joints[i]);
    rig.joints = kept;
    return true;
}
function vexel_rig_joint_set_parent(rig, joint_id, parent_id)
{
    if (!is_struct(rig) || !is_array(rig.joints) || joint_id == parent_id) return false;
    var joint_index = -1;
    var parent_exists = (parent_id == "");
    for (var i = 0; i < array_length(rig.joints); i++)
    {
        if (rig.joints[i].id == joint_id) joint_index = i;
        if (rig.joints[i].id == parent_id) parent_exists = true;
    }
    if (joint_index < 0 || !parent_exists) return false;
    var cursor = parent_id;
    var guard = 0;
    while (cursor != "" && guard <= array_length(rig.joints))
    {
        if (cursor == joint_id) return false;
        var next_id = "";
        for (var i = 0; i < array_length(rig.joints); i++)
            if (rig.joints[i].id == cursor) next_id = rig.joints[i].parent_id;
        cursor = next_id;
        guard++;
    }
    if (guard > array_length(rig.joints)) return false;
    rig.joints[joint_index].parent_id = parent_id;
    return true;
}
function vexel_rig_joint_configure(rig, joint_id, pivot, bend_axes, mixamo_bone)
{
    if (!is_struct(rig) || !is_array(rig.joints)) return false;
    for (var i = 0; i < array_length(rig.joints); i++)
    {
        if (rig.joints[i].id == joint_id)
        {
            if (is_array(pivot) && array_length(pivot) >= 3)
                rig.joints[i].pivot = [pivot[0], pivot[1], pivot[2]];
            if (is_array(bend_axes) && array_length(bend_axes) >= 3)
                rig.joints[i].bend_axes = [bool(bend_axes[0]), bool(bend_axes[1]), bool(bend_axes[2])];
            if (is_string(mixamo_bone)) rig.joints[i].mixamo_bone = mixamo_bone;
            return true;
        }
    }
    return false;
}
function vexel_rig_map_export_json(rig)
{
    if (!is_struct(rig) || rig.format != "vexel-rig-map" || !is_array(rig.joints)) return "";
    return json_stringify(rig);
}
function vexel_rig_map_import_json(json_text)
{
    var parsed = json_parse(json_text);
    if (!is_struct(parsed) || !variable_struct_exists(parsed, "format")
        || parsed.format != "vexel-rig-map" || parsed.version != 1 || !is_array(parsed.joints))
        return undefined;
    var ids = [];
    for (var i = 0; i < array_length(parsed.joints); i++)
    {
        var j = parsed.joints[i];
        if (!is_struct(j) || !is_string(j.id) || j.id == "" || array_contains(ids, j.id)
            || !is_string(j.name) || !is_array(j.pivot) || array_length(j.pivot) < 3
            || !is_string(j.parent_id) || !is_array(j.bend_axes) || array_length(j.bend_axes) < 3)
            return undefined;
        array_push(ids, j.id);
    }
    for (var i = 0; i < array_length(parsed.joints); i++)
        if (parsed.joints[i].parent_id != "" && !array_contains(ids, parsed.joints[i].parent_id))
            return undefined;
    for (var i = 0; i < array_length(parsed.joints); i++)
    {
        var cursor = parsed.joints[i].parent_id;
        var guard = 0;
        while (cursor != "" && guard <= array_length(parsed.joints))
        {
            if (cursor == parsed.joints[i].id) return undefined;
            var next_id = "";
            for (var k = 0; k < array_length(parsed.joints); k++)
                if (parsed.joints[k].id == cursor) next_id = parsed.joints[k].parent_id;
            cursor = next_id;
            guard++;
        }
        if (guard > array_length(parsed.joints)) return undefined;
    }
    return parsed;
}