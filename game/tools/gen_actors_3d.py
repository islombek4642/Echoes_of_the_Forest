import os

os.makedirs("game/scenes/enemies", exist_ok=True)
enemies = ["qovoq", "ninachi", "ildiz_tish", "spor", "shoxchi", "barg", "qoriqchi", "aks_soya"]
bosses = ["root_warden", "echo", "branch_king", "forest_heart"]

for eid in enemies:
    txt = f"""[gd_scene load_steps=4 format=3]

[ext_resource type="Script" path="res://scripts/ai/enemy.gd" id="1"]

[sub_resource type="CapsuleShape3D" id="1"]
radius = 0.35
height = 1.4

[sub_resource type="BoxShape3D" id="2"]
size = Vector3(1.0, 1.5, 1.0)

[node name="{eid}" type="CharacterBody3D" groups=["hurtbox"]]
axis_lock_linear_z = true
script = ExtResource("1")
enemy_id = "{eid}"

[node name="CollisionShape3D" type="CollisionShape3D" parent="."]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.75, 0)
shape = SubResource("1")

[node name="VisualPivot" type="Node3D" parent="."]

[node name="ContactArea" type="Area3D" parent="."]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.75, 0)

[node name="CollisionShape3D" type="CollisionShape3D" parent="ContactArea"]
shape = SubResource("2")
"""
    with open(f"game/scenes/enemies/{eid}.tscn", "w", encoding="utf-8") as f:
        f.write(txt)

for bid in bosses:
    txt = f"""[gd_scene load_steps=4 format=3]

[ext_resource type="Script" path="res://scripts/ai/boss.gd" id="1"]

[sub_resource type="CapsuleShape3D" id="1"]
radius = 0.6
height = 2.4

[sub_resource type="BoxShape3D" id="2"]
size = Vector3(1.6, 2.5, 1.6)

[node name="{bid}" type="CharacterBody3D" groups=["boss", "hurtbox"]]
axis_lock_linear_z = true
script = ExtResource("1")
boss_id = "{bid}"

[node name="CollisionShape3D" type="CollisionShape3D" parent="."]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 1.2, 0)
shape = SubResource("1")

[node name="VisualPivot" type="Node3D" parent="."]
transform = Transform3D(1.65, 0, 0, 0, 1.65, 0, 0, 0, 1.65, 0, 0, 0)

[node name="AuraLight" type="OmniLight3D" parent="."]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 1.6, 0.8)
light_color = Color(0.95, 0.4, 0.45, 1)
light_energy = 2.2
omni_range = 7.0

[node name="ContactArea" type="Area3D" parent="."]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 1.2, 0)

[node name="CollisionShape3D" type="CollisionShape3D" parent="ContactArea"]
shape = SubResource("2")
"""
    with open(f"game/scenes/enemies/{bid}.tscn", "w", encoding="utf-8") as f:
        f.write(txt)

print("Generated 12 3D actors")
