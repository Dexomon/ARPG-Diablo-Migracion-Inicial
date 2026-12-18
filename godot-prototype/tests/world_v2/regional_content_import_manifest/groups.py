"""Regenerate a read-only comparison with the published 135A.1 sources."""
import runpy
from pathlib import Path

PREVIOUS = Path(__file__).resolve().parents[1] / "endgame_activity_dependencies/inventory.py"
inventory = runpy.run_path(str(PREVIOUS))
BASE = '8c7e17dc982abeb20efc4661fcfd436f69680ede'
GROUPS = {
    'travel': ['regional_transition_fixtures/transition.gd','region_population_preservation/population.gd'],
    'orders': ['campaign_choice_continuity/branches.gd','adventure_contract_pool/pool.gd'],
    'events': ['regional_event_rotation/rotation.gd'],
    'secrets': ['treasure_secret_routes/treasures.gd','goblin_realm_candidate/market.gd','island_expansion_routes/voyages.gd'],
    'rifts': ['rift_guardian_pool/guardians.gd','endgame_route_modifiers/modifiers.gd'],
    'qa': ['world_content_density_audit/density.gd','region_revisit_stress_fixtures/revisit.gd',
           'rebirth_reference_compatibility/reference.gd','world_difficulty_coverage/coverage.gd',
           'season_objective_compatibility/crosswalk.gd','season_objective_compatibility/browser.json',
           'endgame_activity_dependencies/inventory.gd','endgame_activity_dependencies/inventory.json']
}
if __name__ == '__main__':
    value = inventory['build'](BASE, {k:['scripts/world_v2/'+v for v in group] for k,group in GROUPS.items()})
    inventory['check']('regional_content_import_manifest', value)
