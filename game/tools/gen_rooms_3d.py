import os

os.makedirs("game/scenes/rooms", exist_ok=True)
rooms = {
    "g01": {"east": "g02", "save": True, "enemies": [], "platforms": []},
    "g02": {"west": "g01", "east": "g03", "shard": "shard_g02", "enemies": ["qovoq"], "platforms": [(3.5, 2.0)]},
    "g03": {"west": "g02", "east": "g04", "enemies": [], "platforms": [(-2.0, 2.0), (4.5, 2.6)]},
    "g04": {"west": "g03", "east": "g05", "save": True, "shrine": "double_jump", "enemies": [], "platforms": []},
    "g05": {"west": "g04", "east": "g06", "shard": "shard_g05", "lore": "lore_1", "enemies": ["qovoq", "ninachi"], "platforms": [(4.0, 3.2)]},
    "g06": {"west": "g05", "east": "g07", "boss": "root_warden", "enemies": [], "platforms": []},
    "g07": {"west": "g06", "east": "c01", "save": True, "enemies": [], "platforms": []},
    "c01": {"west": "g07", "east": "c02", "enemies": ["spor"], "platforms": [(3.0, 2.1)]},
    "c02": {"west": "c01", "east": "c03", "enemies": ["ildiz_tish"], "platforms": [(-2.5, 2.2)]},
    "c03": {"west": "c02", "east": "c04", "save": True, "shrine": "dash", "enemies": [], "platforms": []},
    "c04": {"west": "c03", "east": "c05", "shard": "shard_c04", "internal_gate": "chasm", "enemies": [], "platforms": []},
    "c05": {"west": "c04", "east": "c06", "shard": "shard_c05", "lore": "lore_2", "enemies": ["spor", "ildiz_tish"], "platforms": [(0.0, 2.3)]},
    "c06": {"west": "c05", "east": "c07", "boss": "echo", "enemies": [], "platforms": []},
    "c07": {"west": "c06", "east": "n01", "save": True, "enemies": [], "platforms": []},
    "n01": {"west": "c07", "east": "n02", "enemies": ["shoxchi"], "platforms": [(3.0, 2.2)]},
    "n02": {"west": "n01", "east": "n03", "save": True, "shrine": "wall_climb", "enemies": [], "platforms": []},
    "n03": {"west": "n02", "east": "n04", "shard": "shard_n03", "internal_gate": "shaft", "enemies": ["barg"], "platforms": []},
    "n04": {"west": "n03", "east": "n05", "shard": "shard_n04", "lore": "lore_3", "enemies": ["shoxchi", "barg"], "platforms": [(-3.0, 2.2), (3.5, 2.5)]},
    "n05": {"west": "n04", "east": "n06", "boss": "branch_king", "enemies": [], "platforms": []},
    "n06": {"west": "n05", "east": "h01", "save": True, "enemies": [], "platforms": []},
    "h01": {"west": "n06", "east": "h02", "shard": "shard_h01", "enemies": ["qoriqchi", "aks_soya"], "platforms": [(0.0, 2.4)]},
    "h02": {"west": "h01", "east": "h03", "save": True, "shrine": "special_attack", "enemies": [], "platforms": []},
    "h03": {"west": "h02", "east": "h04", "shard": "shard_h03", "lore": "lore_4", "enemies": ["aks_soya"], "platforms": [(3.5, 2.2)]},
    "h04": {"west": "h03", "east": "h05", "choice_altar": True, "enemies": [], "platforms": []},
    "h05": {"west": "h04", "boss": "forest_heart", "enemies": [], "platforms": []},
}

floor_models = {
    "g": "res://assets/models/environment/floor_dirt_large.gltf.glb",
    "c": "res://assets/models/environment/floor_dirt_large_rocky.gltf.glb",
    "n": "res://assets/models/environment/floor_dirt_large.gltf.glb",
    "h": "res://assets/models/environment/floor_tile_large.gltf.glb",
}

subfloor_colors = {
    "g": "Color(0.09, 0.13, 0.09, 1)",
    "c": "Color(0.06, 0.09, 0.14, 1)",
    "n": "Color(0.14, 0.10, 0.07, 1)",
    "h": "Color(0.11, 0.06, 0.15, 1)",
}

biome_props = {
    "g": {
        "bg1": "res://assets/models/nature/trees_A_large.gltf",
        "bg2": "res://assets/models/nature/hills_A_trees.gltf",
        "bg3": "res://assets/models/nature/rock_single_A.gltf",
        "prop1": "res://assets/models/props/crates_stacked.gltf.glb",
        "prop2": "res://assets/models/props/banner_green.gltf.glb",
    },
    "c": {
        "bg1": "res://assets/models/environment/wall_arched.gltf.glb",
        "bg2": "res://assets/models/props/wall_cracked.gltf.glb",
        "bg3": "res://assets/models/props/rubble_large.gltf.glb",
        "prop1": "res://assets/models/nature/rock_single_C.gltf",
        "prop2": "res://assets/models/props/banner_blue.gltf.glb",
    },
    "n": {
        "bg1": "res://assets/models/nature/trees_A_large.gltf",
        "bg2": "res://assets/models/nature/hills_B_trees.gltf",
        "bg3": "res://assets/models/nature/trees_A_cut.gltf",
        "prop1": "res://assets/models/props/barrel_large_decorated.gltf.glb",
        "prop2": "res://assets/models/props/banner_brown.gltf.glb",
    },
    "h": {
        "bg1": "res://assets/models/environment/wall_arched.gltf.glb",
        "bg2": "res://assets/models/environment/pillar_decorated.gltf.glb",
        "bg3": "res://assets/models/props/rubble_half.gltf.glb",
        "prop1": "res://assets/models/props/table_small_decorated_B.gltf.glb",
        "prop2": "res://assets/models/props/banner_blue.gltf.glb",
    },
}

for rid, cfg in rooms.items():
    reg = rid[0]
    bp = biome_props[reg]
    ext = [
        '[ext_resource type="Script" path="res://scripts/gameplay/room_controller.gd" id="1"]',
        '[ext_resource type="Script" path="res://scripts/gameplay/camera_rig_3d.gd" id="2"]',
        '[ext_resource type="PackedScene" path="res://scenes/objects/door.tscn" id="3"]',
        f'[ext_resource type="PackedScene" path="{floor_models[reg]}" id="4"]',
        '[ext_resource type="PackedScene" path="res://assets/models/environment/pillar.gltf.glb" id="5"]',
        f'[ext_resource type="PackedScene" path="{bp["bg1"]}" id="6"]',
        f'[ext_resource type="PackedScene" path="{bp["bg2"]}" id="7"]',
        f'[ext_resource type="PackedScene" path="{bp["bg3"]}" id="8"]',
        f'[ext_resource type="PackedScene" path="{bp["prop1"]}" id="9"]',
        f'[ext_resource type="PackedScene" path="{bp["prop2"]}" id="10"]',
        '[ext_resource type="PackedScene" path="res://assets/models/nature/mountain_A_grass_trees.gltf" id="11"]',
    ]
    next_id = 12
    save_id = shrine_id = pickup_id = 0
    if cfg.get("save"):
        ext.append(f'[ext_resource type="PackedScene" path="res://scenes/objects/save_point.tscn" id="{next_id}"]')
        save_id = next_id
        next_id += 1
    if cfg.get("shrine"):
        ext.append(f'[ext_resource type="PackedScene" path="res://scenes/objects/shrine.tscn" id="{next_id}"]')
        shrine_id = next_id
        next_id += 1
    if cfg.get("shard") or cfg.get("lore"):
        ext.append(f'[ext_resource type="PackedScene" path="res://scenes/objects/pickup.tscn" id="{next_id}"]')
        pickup_id = next_id
        next_id += 1

    lines = (
        [f"[gd_scene load_steps={next_id + 7} format=3]", ""]
        + ext
        + [
            "",
            '[sub_resource type="BoxShape3D" id="floor_full"]',
            "size = Vector3(28, 1, 4)",
            "",
            '[sub_resource type="BoxShape3D" id="wall"]',
            "size = Vector3(1, 14, 4)",
            "",
            '[sub_resource type="BoxShape3D" id="ledge"]',
            "size = Vector3(9, 1, 4)",
            "",
            '[sub_resource type="BoxShape3D" id="plat_shape"]',
            "size = Vector3(4.2, 0.6, 3.0)",
            "",
            '[sub_resource type="BoxShape3D" id="gate"]',
            "size = Vector3(4, 3, 3)",
            "",
            '[sub_resource type="BoxShape3D" id="shaft_wall"]',
            "size = Vector3(1.5, 5, 4)",
            "",
            '[sub_resource type="StandardMaterial3D" id="subfloor_mat"]',
            f"albedo_color = {subfloor_colors[reg]}",
            "roughness = 0.92",
            "",
            f'[node name="{rid}" type="Node3D"]',
            'script = ExtResource("1")',
            f'room_id = "{rid}"',
            "",
            '[node name="Sun" type="DirectionalLight3D" parent="."]',
            "transform = Transform3D(0.866025, -0.321394, 0.383022, 0, 0.766044, 0.642788, -0.5, -0.55667, 0.663414, 0, 12, 8)",
            "light_energy = 1.4",
            "shadow_enabled = true",
            "",
            '[node name="Camera3D" type="Camera3D" parent="."]',
            "transform = Transform3D(1, 0, 0, 0, 0.987688, 0.156434, 0, -0.156434, 0.987688, 0, 3.2, 13.5)",
            'script = ExtResource("2")',
            "",
            '[node name="LeftWall" type="StaticBody3D" parent="."]',
            "transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, -14.5, 6, 0)",
            "",
            '[node name="CollisionShape3D" type="CollisionShape3D" parent="LeftWall"]',
            'shape = SubResource("wall")',
            "",
            '[node name="RightWall" type="StaticBody3D" parent="."]',
            "transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 14.5, 6, 0)",
            "",
            '[node name="CollisionShape3D" type="CollisionShape3D" parent="RightWall"]',
            'shape = SubResource("wall")',
            "",
        ]
    )

    # Rich 3D Biome Scenery (layered depth: Z = -2.2, Z = -3.4, Z = -7.0)
    if reg in ["g", "n"]:
        for idx, px in enumerate([-11.0, -5.5, 0.5, 6.0, 11.5]):
            lines += [
                f'[node name="TreeCluster{idx}" parent="." instance=ExtResource("6")]',
                f"transform = Transform3D(2.6, 0, 0, 0, 2.8, 0, 0, 0, 2.6, {px}, 0, -3.2)",
                "",
                f'[node name="RockProp{idx}" parent="." instance=ExtResource("8")]',
                f"transform = Transform3D(1.5, 0, 0, 0, 1.5, 0, 0, 0, 1.5, {px - 1.8}, 0, -1.7)",
                "",
            ]
        for idx, mx in enumerate([-10.0, 0.0, 10.0]):
            lines += [
                f'[node name="DistantHill{idx}" parent="." instance=ExtResource("7")]',
                f"transform = Transform3D(4.2, 0, 0, 0, 4.2, 0, 0, 0, 4.2, {mx}, -0.3, -7.5)",
                "",
            ]
        lines += [
            '[node name="BgMountain" parent="." instance=ExtResource("11")]',
            "transform = Transform3D(6.0, 0, 0, 0, 6.0, 0, 0, 0, 6.0, -4.0, -0.5, -12.0)",
            "",
        ]
    else:
        for idx, px in enumerate([-10.0, -5.0, 0.0, 5.0, 10.0]):
            lines += [
                f'[node name="BgWall{idx}" parent="." instance=ExtResource("6")]',
                f"transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, {px}, 0, -3.2)",
                "",
                f'[node name="BgAccent{idx}" parent="." instance=ExtResource("7")]',
                f"transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, {px + 2.0}, 0, -2.2)",
                "",
            ]

    # Props along edges so critical path stays clear
    lines += [
        '[node name="DecorPropL" parent="." instance=ExtResource("9")]',
        "transform = Transform3D(0.9, 0, 0, 0, 0.9, 0, 0, 0, 0.9, -8.0, 0, -1.5)",
        "",
        '[node name="BannerR" parent="." instance=ExtResource("10")]',
        "transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 8.2, 0, -1.8)",
        "",
    ]

    # Floor & SubFloor
    if cfg.get("internal_gate") == "chasm":
        for idx, fx in enumerate([-10.0, -6.0, 6.0, 10.0]):
            lines += [
                f'[node name="FloorMesh{idx}" parent="." instance=ExtResource("4")]',
                f"transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, {fx}, 0, 0)",
                "",
            ]
        lines += [
            '[node name="FloorLeft" type="StaticBody3D" parent="."]',
            "transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, -9.5, -0.5, 0)",
            "",
            '[node name="CollisionShape3D" type="CollisionShape3D" parent="FloorLeft"]',
            'shape = SubResource("ledge")',
            "",
            '[node name="SubFloorL" type="CSGBox3D" parent="."]',
            "transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, -10.5, -4.0, 0)",
            "size = Vector3(11, 7.2, 5.5)",
            'material = SubResource("subfloor_mat")',
            "",
            '[node name="FloorRight" type="StaticBody3D" parent="."]',
            "transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 9.5, -0.5, 0)",
            "",
            '[node name="CollisionShape3D" type="CollisionShape3D" parent="FloorRight"]',
            'shape = SubResource("ledge")',
            "",
            '[node name="SubFloorR" type="CSGBox3D" parent="."]',
            "transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 10.5, -4.0, 0)",
            "size = Vector3(11, 7.2, 5.5)",
            'material = SubResource("subfloor_mat")',
            "",
            '[node name="InternalGate" type="Area3D" parent="."]',
            "transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.5, 0)",
            "",
            '[node name="CollisionShape3D" type="CollisionShape3D" parent="InternalGate"]',
            'shape = SubResource("gate")',
            "",
            '[node name="Pit" type="Area3D" parent="."]',
            "transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, -3.0, 0)",
            "",
            '[node name="CollisionShape3D" type="CollisionShape3D" parent="Pit"]',
            'shape = SubResource("ledge")',
            "",
        ]
    elif cfg.get("internal_gate") == "shaft":
        for idx, fx in enumerate([-12.0, -8.0, -4.0, 0.0, 4.0, 8.0, 12.0]):
            lines += [
                f'[node name="FloorMesh{idx}" parent="." instance=ExtResource("4")]',
                f"transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, {fx}, 0, 0)",
                "",
            ]
        lines += [
            '[node name="Floor" type="StaticBody3D" parent="."]',
            "transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, -0.5, 0)",
            "",
            '[node name="CollisionShape3D" type="CollisionShape3D" parent="Floor"]',
            'shape = SubResource("floor_full")',
            "",
            '[node name="SubFloor" type="CSGBox3D" parent="."]',
            "transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, -4.0, 0)",
            "size = Vector3(32, 7.2, 6)",
            'material = SubResource("subfloor_mat")',
            "",
            '[node name="ShaftWall" type="StaticBody3D" parent="."]',
            "transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 2.5, 0)",
            "",
            '[node name="CollisionShape3D" type="CollisionShape3D" parent="ShaftWall"]',
            'shape = SubResource("shaft_wall")',
            "",
            '[node name="ShaftPillar" parent="ShaftWall" instance=ExtResource("5")]',
            "transform = Transform3D(1.2, 0, 0, 0, 1.4, 0, 0, 0, 1.2, 0, -2.5, 0)",
            "",
            '[node name="InternalGate" type="Area3D" parent="."]',
            "transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 5.2, 0)",
            "",
            '[node name="CollisionShape3D" type="CollisionShape3D" parent="InternalGate"]',
            'shape = SubResource("gate")',
            "",
            '[node name="Pit" type="Area3D" parent="."]',
            "transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, -3.0, 0)",
            "",
            '[node name="CollisionShape3D" type="CollisionShape3D" parent="Pit"]',
            'shape = SubResource("ledge")',
            "",
        ]
    else:
        for idx, fx in enumerate([-12.0, -8.0, -4.0, 0.0, 4.0, 8.0, 12.0]):
            lines += [
                f'[node name="FloorMesh{idx}" parent="." instance=ExtResource("4")]',
                f"transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, {fx}, 0, 0)",
                "",
            ]
        lines += [
            '[node name="Floor" type="StaticBody3D" parent="."]',
            "transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, -0.5, 0)",
            "",
            '[node name="CollisionShape3D" type="CollisionShape3D" parent="Floor"]',
            'shape = SubResource("floor_full")',
            "",
            '[node name="SubFloor" type="CSGBox3D" parent="."]',
            "transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, -4.0, 0)",
            "size = Vector3(32, 7.2, 6)",
            'material = SubResource("subfloor_mat")',
            "",
        ]

    # Multi-tier 3D platforms for verticality
    for pidx, (px, py) in enumerate(cfg.get("platforms", [])):
        lines += [
            f'[node name="Platform{pidx}" type="StaticBody3D" parent="."]',
            f"transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, {px}, {py}, 0)",
            "",
            f'[node name="CollisionShape3D" type="CollisionShape3D" parent="Platform{pidx}"]',
            'shape = SubResource("plat_shape")',
            "",
            f'[node name="PlatMesh" parent="Platform{pidx}" instance=ExtResource("4")]',
            "transform = Transform3D(1, 0, 0, 0, 0.5, 0, 0, 0, 0.7, 0, 0, 0)",
            "",
        ]

    if cfg.get("choice_altar"):
        lines += [
            '[node name="ChoiceAltar" parent="." instance=ExtResource("5")]',
            "transform = Transform3D(1.1, 0, 0, 0, 1.1, 0, 0, 0, 1.1, 0, 0, 0)",
            "",
            '[node name="ChoicePrompt" type="Label3D" parent="ChoiceAltar"]',
            "transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 2.8, 0)",
            "billboard = 1",
            'text = "E — Tanlov"',
            "font_size = 28",
            "outline_size = 6",
            "",
        ]

    lines += [
        '[node name="Spawn" type="Marker3D" parent="."]',
        "transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, -9.5, 0.2, 0)",
        "",
    ]

    if cfg.get("west"):
        lines += [
            '[node name="WestDoor" parent="." instance=ExtResource("3")]',
            "transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, -12.5, 0, 0)",
            'direction = "west"',
            "",
        ]
    if cfg.get("east"):
        lines += [
            '[node name="EastDoor" parent="." instance=ExtResource("3")]',
            "transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 12.5, 0, 0)",
            'direction = "east"',
            "",
        ]
    if cfg.get("save"):
        lines += [
            f'[node name="SavePoint" parent="." instance=ExtResource("{save_id}")]',
            "transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, -6.5, 0, 0)",
            f'room_id = "{rid}"',
            "",
        ]
    if cfg.get("shrine"):
        lines += [
            f'[node name="Shrine" parent="." instance=ExtResource("{shrine_id}")]',
            "transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0)",
            f'ability = "{cfg["shrine"]}"',
            "",
        ]
    if cfg.get("shard"):
        y = 4.0 if cfg["shard"] == "shard_g05" else (2.8 if cfg.get("platforms") else 0.2)
        x = cfg["platforms"][0][0] if (cfg.get("platforms") and cfg["shard"] != "shard_g05") else 4.0
        lines += [
            f'[node name="Shard" parent="." instance=ExtResource("{pickup_id}")]',
            f"transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, {x}, {y}, 0)",
            'kind = "shard"',
            f'pickup_id = "{cfg["shard"]}"',
            "",
        ]
    if cfg.get("lore"):
        lines += [
            f'[node name="Lore" parent="." instance=ExtResource("{pickup_id}")]',
            "transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, -3.0, 0.2, 0)",
            'kind = "lore"',
            f'pickup_id = "{cfg["lore"]}"',
            "",
        ]
    for idx, ek in enumerate(cfg.get("enemies", [])):
        lines += [
            f'[node name="EnemySpawn{idx + 1}" type="Marker3D" parent="."]',
            f"transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, {2.0 + idx * 4.5}, 0.2, 0)",
            f'metadata/kind = "{ek}"',
            "",
        ]
    if cfg.get("boss"):
        lines += [
            '[node name="BossSpawn" type="Marker3D" parent="."]',
            "transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 5.5, 0.2, 0)",
            f'metadata/kind = "{cfg["boss"]}"',
            "",
        ]

    with open(f"game/scenes/rooms/{rid}.tscn", "w", encoding="utf-8") as f:
        f.write("\n".join(lines))

print("Generated 25 rich 3D biome rooms")
