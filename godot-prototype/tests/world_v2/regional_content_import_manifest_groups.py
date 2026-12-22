"""Regenerate a read-only comparison with the published 135A.1 sources."""
import runpy
from pathlib import Path

PREVIOUS = Path(__file__).resolve().parent / "endgame_activity_dependencies_inventory.py"
inventory = runpy.run_path(str(PREVIOUS))
BASE = '23cd0eaa4bca42304a3742f02b4c8bdf799d2ee9'
GROUPS = {
    'travel': ['regional_transition_fixtures.gd','region_population_preservation.gd'],
    'orders': ['campaign_choice_continuity.gd','adventure_contract_pool.gd'],
    'events': ['regional_event_rotation.gd'],
    'secrets': ['treasure_secret_routes.gd','goblin_realm_candidate.gd','island_expansion_routes.gd'],
    'rifts': ['rift_guardian_pool.gd','endgame_route_modifiers.gd'],
    'qa': ['world_content_density_audit.gd','region_revisit_stress_fixtures.gd',
           'rebirth_reference_compatibility.gd','world_difficulty_coverage.gd',
           'season_objective_compatibility.gd','season_objective_compatibility_browser.json',
           'endgame_activity_dependencies.gd','endgame_activity_dependencies_inventory.json']
}
if __name__ == '__main__':
    value = inventory['build'](BASE, {k:['scripts/world_v2/'+v for v in group] for k,group in GROUPS.items()})
    inventory['check']('regional_content_import_manifest', value)
