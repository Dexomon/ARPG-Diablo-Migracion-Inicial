# 080D
Layout.plan(viewport:Vector2,target_height,objective_height,identity_height,streak_height)->Dictionary {compact,target:Rect2,streak:Rect2,overflow}. Heights must be measured by consumer; source widths fixed to 087A nominal, not runtime minimum sizes. Overflow indicates no safe fit; do not hide warnings. No HUD mutation or input. A owns layout and actual integration.
