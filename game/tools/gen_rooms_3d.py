import os

os.makedirs("game/scenes/rooms", exist_ok=True)
rooms = {
    "g01": {"east": "g02", "save": True, "enemies": []},
    "g02": {"west": "g01", "east": "g03", "shard": "shard_g02", "enemies": ["qovoq"]},
    "g03": {"west": "g02", "east": "g04", "enemies": []},
    "g04": {"west": "g03", "east": "g05", "save": True, "shrine": "double_jump", "enemies": []},
    "g05": {"west": "g04", "east": "g06", "shard": "shard_g05", "lore": "lore_1", "enemies": ["qovoq", "ninachi"]},
    "g06": {"west": "g05", "east": "g07", "boss": "root_warden", "enemies": []},
    "g07": {"west": "g06", "east": "c01", "save": True, "enemies": []},
    "c01": {"west": "g07", "east": "c02", "enemies": ["spor"]},
    "c02": {"west": "c01", "east": "c03", "enemies": ["ildiz_tish"]},
    "c03": {"west": "c02", "east": "c04", "save": True, "shrine": "dash", "enemies": []},
    "c04": {"west": "c03", "east": "c05", "shard": "shard_c04", "internal_gate": "chasm", "enemies": []},
    "c05": {"west": "c04", "east": "c06", "shard": "shard_c05", "lore": "lore_2", "enemies": ["spor", "ildiz_tish"]},
    "c06": {"west": "c05", "east": "c07", "boss": "echo", "enemies": []},
    "c07": {"west": "c06", "east": "n01", "save": True, "enemies": []},
    "n01": {"west": "c07", "east": "n02", "enemies": ["shoxchi"]},
    "n02": {"west": "n01", "east": "n03", "save": True, "shrine": "wall_climb", "enemies": []},
    "n03": {"west": "n02", "east": "n04", "shard": "shard_n03", "internal_gate": "shaft", "enemies": ["barg"]},
    "n04": {"west": "n03", "east": "n05", "shard": "shard_n04", "lore": "lore_3", "enemies": ["shoxchi", "barg"]},
    "n05": {"west": "n04", "east": "n06", "boss": "branch_king", "enemies": []},
    "n06": {"west": "n05", "east": "h01", "save": True, "enemies": []},
    "h01": {"west": "n06", "east": "h02", "shard": "shard_h01", "enemies": ["qoriqchi", "aks_soya"]},
    "h02": {"west": "h01", "east": "h03", "save": True, "shrine": "special_attack", "enemies": []},
    "h03": {"west": "h02", "east": "h04", "shard": "shard_h03", "lore": "lore_4", "enemies": ["aks_soya"]},
    "h04": {"west": "h03", "east": "h05", "choice_altar": True, "enemies": []},
    "h05": {"west": "h04", "boss": "forest_heart", "enemies": []},
}

floor_models = {
    "g": "res://assets/models/environment/floor_dirt_large.gltf.glb",
    "c": "res://assets/models/environment/floor_dirt_large_rocky.gltf.glb",
    "n": "res://assets/models/environment/floor_dirt_large.gltf.glb",
    "h": "res://assets/models/environment/floor_tile_large.gltf.glb",
}

for rid, cfg in rooms.items():
    ext = [
        '[ext_resource type="Script" path="res://scripts/gameplay/room_controller.gd" id="1"]',
        '[ext_resource type="Script" path="res://scripts/gameplay/camera_rig_3d.gd" id="2"]',
        '[ext_resource type="PackedScene" path="res://scenes/objects/door.tscn" id="3"]',
        f'[ext_resource type="PackedScene" path="{floor_models[rid[0]]}" id="4"]',
        '[ext_resource type="PackedScene" path="res://assets/models/environment/pillar.gltf.glb" id="5"]',
        '[ext_resource type="PackedScene" path="res://assets/models/environment/wall_arched.gltf.glb" id="6"]',
    ]
    next_id = 7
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
        [f"[gd_scene load_steps={next_id + 5} format=3]", ""]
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
            '[sub_resource type="BoxShape3D" id="gate"]',
            "size = Vector3(4, 3, 3)",
            "",
            '[sub_resource type="BoxShape3D" id="shaft_wall"]',
            "size = Vector3(1.5, 5, 4)",
            "",
            f'[node name="{rid}" type="Node3D"]',
            'script = ExtResource("1")',
            f'room_id = "{rid}"',
            "",
            '[node name="Sun" type="DirectionalLight3D" parent="."]',
            "transform = Transform3D(0.866025, -0.321394, 0.383022, 0, 0.766044, 0.642788, -0.5, -0.55667, 0.663414, 0, 12, 8)",
            "light_energy = 1.35",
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

    # 3D Background Diorama Props (pillars & arched walls along Z = -2.8)
    for idx, px in enumerate([-10.0, -5.0, 0.0, 5.0, 10.0]):
        lines += [
            f'[node name="BgWall{idx}" parent="." instance=ExtResource("6")]',
            f"transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, {px}, 0, -3.2)",
            "",
            f'[node name="BgPillar{idx}" parent="." instance=ExtResource("5")]',
            f"transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, {px + 2.0}, 0, -2.2)",
            "",
        ]

    # 3D Floor Tiles visually tiled across X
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
            '[node name="FloorRight" type="StaticBody3D" parent="."]',
            "transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 9.5, -0.5, 0)",
            "",
            '[node name="CollisionShape3D" type="CollisionShape3D" parent="FloorRight"]',
            'shape = SubResource("ledge")',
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
            "",
        ]

    if rid == "g05":
        lines += [
            '[node name="UpperPlatform" type="StaticBody3D" parent="."]',
            "transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 4.0, 3.2, 0)",
            "",
            '[node name="CollisionShape3D" type="CollisionShape3D" parent="UpperPlatform"]',
            'shape = SubResource("ledge")',
            "",
            '[node name="PlatMesh" parent="UpperPlatform" instance=ExtResource("4")]',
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
        y = 4.2 if cfg["shard"] == "shard_g05" else 0.2
        lines += [
            f'[node name="Shard" parent="." instance=ExtResource("{pickup_id}")]',
            f"transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 4.0, {y}, 0)",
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

print("Generated 25 3D rooms")
