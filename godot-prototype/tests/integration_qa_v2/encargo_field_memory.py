"""Offline boundaries only. Runtime trip and reward checks live in the .gd sibling."""
from pathlib import Path
import re
import json

root=Path(__file__).resolve().parents[2]/'scripts'
arena=(root/'arena.gd').read_text()
world=(root/'world_core/world_catalog.gd').read_text()
bridge=(root/'integration/region_scene_bridge.gd').read_text()
memory=(root/'integration_c/encargo_field_memory.gd').read_text()
profile=(root/'character/character_profile.gd').read_text()

def body(source,name):
    return source.split('func '+name+'(',1)[1].split('\nfunc ',1)[0]

def order(source,*steps):
    cursor=0
    for step in steps:
        cursor=source.index(step,cursor)+len(step)

zones=json.JSONDecoder().raw_decode(world.split('const DISPLAY_NAMES := ')[1])[0]
expected={prefix+str(act) for prefix in 'fchlrms' for act in range(5)}
assert expected <= set(zones)
assert all('"%s"'%zone in body(arena,'_start_region') for zone in expected if zone.startswith('f'))
assert not any(token in memory for token in ('FileAccess','user://','static var','add_to_group','issue_enemy','grant('))
assert not any(key in profile for key in ('_world_session','_field_memory','_survivors','_ground','_explored','_prepared'))
assert 'waypointZones' in profile
order(body(arena,'_save_character_impl'),'Profile.capture','FieldMemory.journal_only','Profile.reconstruct','profile_store.save')
order(body(arena,'_start_region'),'journey := _world_session','if journey==null','RegionBridge.new()','journey.prepare','journey.commit','_world_session = journey','_enter_region')
order(body(arena,'_dispose_world'),'_field_memory.leave(region_layout.zoneId','remove_child(_zone)')
order(body(arena,'_build_refuge'),'park_at_refuge','region_journey = null')
entry=body(arena,'_enter_region')
order(entry,'_dispose_world','region_layout = preparation.layout','via_waypoint and','player.reset_expedition(arrival)','_field_memory.restore_ground','region_journey.defeated','_field_memory.position_for','region_journey.reveal')
assert '_travelers.clear' not in entry
for name in ('_tick_field_return','_leave_regions_after_defeat','_travel_region'):
    order(body(arena,name),'_dispose_world()','_build_refuge()')
order(body(arena,'_spawn'),'_zone.add_child(enemy)','_field_memory.restore_actor')
order(body(memory,'restore_ground'),'_ground.erase','view.add_child')
order(body(bridge,'commit'),'expected := prepare','preparation != expected','travel.commit_travel','_prepared[destination] =')
assert 'defeated(spawn.id)' in body(bridge,'_unavailable')
assert 'data = data.duplicate(true)' in body(bridge,'prepare')
print('35 catalog regions, five field entrances and session/serialization boundaries inspected')
