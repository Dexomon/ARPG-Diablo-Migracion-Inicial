from pathlib import Path
import runpy

inventory = runpy.run_path(str(Path(__file__).resolve().parents[1] / 'endgame_activity_dependencies/inventory.py'))
BASE = '2dd8ebf98102ac1e3c7ec9fb022608b3c1ee4528'
value = inventory['build'](BASE, {'consumer':['scripts/world_v2/runtime_content_readiness/consumer.gd']})
inventory['check']('runtime_content_readiness',value)
