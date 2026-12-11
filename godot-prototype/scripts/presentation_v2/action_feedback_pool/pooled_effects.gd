extends "res://scripts/combat_feedback_view/feedback_view.gd"
## 003D already prewarms meshes, materials and labels. Reuse its implementation.
## All expiry is synchronous in advance(); no tween callback can release a reused slot.
