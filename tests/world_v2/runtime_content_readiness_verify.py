from pathlib import Path
import runpy

inventory = runpy.run_path(str(Path(__file__).resolve().parent / 'endgame_activity_dependencies_inventory.py'))
BASE = '23cd0eaa4bca42304a3742f02b4c8bdf799d2ee9'
value = inventory['build'](BASE, {'consumer':['scripts/world_v2/runtime_content_readiness.gd']})
inventory['check']('runtime_content_readiness',value)
