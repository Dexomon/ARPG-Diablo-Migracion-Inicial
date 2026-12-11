extends RefCounted
const DATA := {
  "version": "edran-world-v2-import-manifest-1",
  "sourceCommit": "70214a9546385a25a2c7fd6e214b9cdae64e310d",
  "sourceTree": "ac70405223d175edf86ba1c40a75ecefaa0d8422",
  "targetCommit": "2c1f0beb8444aad11ff9252b1545dfb2d7eb0cf2",
  "targetTree": "aba8f07470eb74ddbb03ae6ef035f93f3fb7f9c8",
  "roots": [
    "godot-prototype/scripts/world_v2/integration_fixtures/world_fixture.gd",
    "godot-prototype/scripts/world_v2/terrain_variation/terrain_variation.gd",
    "godot-prototype/scripts/encounter_ecology_v2/behavior_profiles/behavior_profiles.gd",
    "godot-prototype/scripts/world_v2/dungeon_variants/dungeon_variants.gd",
    "godot-prototype/scripts/quest_content_v2/continuity_checks/continuity.gd",
    "godot-prototype/scripts/world_v2/activity_mutators/mutators.gd",
    "godot-prototype/scripts/world_v2/regional_event_variants/event_variants.gd",
    "godot-prototype/scripts/world_v2/secret_candidates/secret_routes.gd"
  ],
  "entries": [
    {
      "path": "godot-prototype/scripts/activities/activity_catalog.gd",
      "sha": "ae5805c83ea163e8003e57117a46882035da9c85",
      "aSha": "ae5805c83ea163e8003e57117a46882035da9c85",
      "status": "identical",
      "deps": [
        "godot-prototype/scripts/activities/activity_catalog.gd.uid",
        "godot-prototype/scripts/activities/activity_rules.gd"
      ]
    },
    {
      "path": "godot-prototype/scripts/activities/activity_catalog.gd.uid",
      "sha": "3f018bcf6dd3f293f23b2bb34d2e1dad0d4d572d",
      "aSha": "3f018bcf6dd3f293f23b2bb34d2e1dad0d4d572d",
      "status": "identical",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/activities/activity_rules.gd",
      "sha": "d4f9bef98c4b94330c59e7374b1329f0a52e179c",
      "aSha": "d4f9bef98c4b94330c59e7374b1329f0a52e179c",
      "status": "identical",
      "deps": [
        "godot-prototype/scripts/activities/activity_rules.gd.uid"
      ]
    },
    {
      "path": "godot-prototype/scripts/activities/activity_rules.gd.uid",
      "sha": "cbf1a52a9a52773494f9c3c95852bad255a18db8",
      "aSha": "cbf1a52a9a52773494f9c3c95852bad255a18db8",
      "status": "identical",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/campaign_core/campaign_catalog.gd",
      "sha": "1a5a26fdd416db69aed2a9b4f7d1e176772a6eb0",
      "aSha": "1a5a26fdd416db69aed2a9b4f7d1e176772a6eb0",
      "status": "identical",
      "deps": [
        "godot-prototype/scripts/campaign_core/campaign_catalog.gd.uid",
        "godot-prototype/scripts/encounter_core/creature_catalog.gd",
        "godot-prototype/scripts/world_core/world_catalog.gd"
      ]
    },
    {
      "path": "godot-prototype/scripts/campaign_core/campaign_catalog.gd.uid",
      "sha": "cfff374fc621cc7126a05a1c896c3e811e2307fd",
      "aSha": "cfff374fc621cc7126a05a1c896c3e811e2307fd",
      "status": "identical",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/dungeons/dungeon_catalog.gd",
      "sha": "79d2748583ee3b15a4426e91abc4f69eeda18fbb",
      "aSha": "79d2748583ee3b15a4426e91abc4f69eeda18fbb",
      "status": "identical",
      "deps": [
        "godot-prototype/scripts/dungeons/dungeon_catalog.gd.uid"
      ]
    },
    {
      "path": "godot-prototype/scripts/dungeons/dungeon_catalog.gd.uid",
      "sha": "e1bac7c800e1063dc8a16a044ee2121a816dc9f2",
      "aSha": "e1bac7c800e1063dc8a16a044ee2121a816dc9f2",
      "status": "identical",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/dungeons/dungeon_generator.gd",
      "sha": "4355c817143127c3e651746d72100ecb3c3a560b",
      "aSha": "4355c817143127c3e651746d72100ecb3c3a560b",
      "status": "identical",
      "deps": [
        "godot-prototype/scripts/dungeons/dungeon_catalog.gd",
        "godot-prototype/scripts/dungeons/dungeon_generator.gd.uid"
      ]
    },
    {
      "path": "godot-prototype/scripts/dungeons/dungeon_generator.gd.uid",
      "sha": "94138ffc5d8d4fb844aace843beb56cc3b18299a",
      "aSha": "94138ffc5d8d4fb844aace843beb56cc3b18299a",
      "status": "identical",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/dungeons/dungeon_validator.gd",
      "sha": "e8d5091878f1b49b162640cbe9b5d9e0ab13aa8d",
      "aSha": "e8d5091878f1b49b162640cbe9b5d9e0ab13aa8d",
      "status": "identical",
      "deps": [
        "godot-prototype/scripts/dungeons/dungeon_catalog.gd",
        "godot-prototype/scripts/dungeons/dungeon_generator.gd",
        "godot-prototype/scripts/dungeons/dungeon_validator.gd.uid"
      ]
    },
    {
      "path": "godot-prototype/scripts/dungeons/dungeon_validator.gd.uid",
      "sha": "aa4f4cd9c81bf3d5bfffe5150e976425bdfb332e",
      "aSha": "aa4f4cd9c81bf3d5bfffe5150e976425bdfb332e",
      "status": "identical",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/encounter_core/creature_catalog.gd",
      "sha": "b4ae1b8eb7984d7f4d2fa068b5e6afaf0c2d5091",
      "aSha": "b4ae1b8eb7984d7f4d2fa068b5e6afaf0c2d5091",
      "status": "identical",
      "deps": [
        "godot-prototype/scripts/encounter_core/creature_catalog.gd.uid",
        "godot-prototype/scripts/region_core/region_catalog.gd"
      ]
    },
    {
      "path": "godot-prototype/scripts/encounter_core/creature_catalog.gd.uid",
      "sha": "e18404264f784839cf9e561bd326c7b75d767153",
      "aSha": "e18404264f784839cf9e561bd326c7b75d767153",
      "status": "identical",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/encounter_ecology_v2/behavior_profiles/behavior_data.gd",
      "sha": "526c9631c6771244b9693dc9e9c62acecb3691f5",
      "aSha": "",
      "status": "missing_in_A",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/encounter_ecology_v2/behavior_profiles/behavior_profiles.gd",
      "sha": "300ec75e2fdcf62f5f4f76884acf34910bb80996",
      "aSha": "",
      "status": "missing_in_A",
      "deps": [
        "godot-prototype/scripts/encounter_ecology_v2/behavior_profiles/behavior_data.gd",
        "godot-prototype/scripts/encounter_ecology_v2/ecology.gd",
        "godot-prototype/scripts/encounter_ecology_v2/ecology_data.gd"
      ]
    },
    {
      "path": "godot-prototype/scripts/encounter_ecology_v2/ecology_data.gd",
      "sha": "b74ed701545477c917b4bb1b116a8618733d51ae",
      "aSha": "b74ed701545477c917b4bb1b116a8618733d51ae",
      "status": "identical",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/encounter_ecology_v2/ecology.gd",
      "sha": "fb47a58df5e6536ca13dfd2f2a6524696f330a87",
      "aSha": "fb47a58df5e6536ca13dfd2f2a6524696f330a87",
      "status": "identical",
      "deps": [
        "godot-prototype/scripts/encounter_core/creature_catalog.gd",
        "godot-prototype/scripts/encounter_ecology_v2/ecology_data.gd",
        "godot-prototype/scripts/open_world_content/catalog.gd",
        "godot-prototype/scripts/open_world_content/planner.gd",
        "godot-prototype/scripts/region_core/region_catalog.gd",
        "godot-prototype/scripts/region_core/region_validator.gd",
        "godot-prototype/scripts/waypoint_core/projection.gd"
      ]
    },
    {
      "path": "godot-prototype/scripts/interior_core/service_catalog.gd",
      "sha": "69806f05215f7694924c02f5a3eacae524e8ce9f",
      "aSha": "69806f05215f7694924c02f5a3eacae524e8ce9f",
      "status": "identical",
      "deps": [
        "godot-prototype/scripts/interior_core/service_catalog.gd.uid"
      ]
    },
    {
      "path": "godot-prototype/scripts/interior_core/service_catalog.gd.uid",
      "sha": "ffd1ca8d12751e4daab70187be9b83954544debc",
      "aSha": "ffd1ca8d12751e4daab70187be9b83954544debc",
      "status": "identical",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/landmark_core/catalog.gd",
      "sha": "92ffb46e3f63b3b673ec25bfa6a0b63f901810d1",
      "aSha": "92ffb46e3f63b3b673ec25bfa6a0b63f901810d1",
      "status": "identical",
      "deps": [
        "godot-prototype/scripts/landmark_core/catalog.gd.uid",
        "godot-prototype/scripts/region_core/region_catalog.gd"
      ]
    },
    {
      "path": "godot-prototype/scripts/landmark_core/catalog.gd.uid",
      "sha": "d0d7c482a9f8690eff7bc9953e543bc966e36509",
      "aSha": "d0d7c482a9f8690eff7bc9953e543bc966e36509",
      "status": "identical",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/open_world_content/catalog.gd",
      "sha": "a18e236b92ace366611ba95db7728f798fa9d596",
      "aSha": "a18e236b92ace366611ba95db7728f798fa9d596",
      "status": "identical",
      "deps": [
        "godot-prototype/scripts/open_world_content/catalog.gd.uid",
        "godot-prototype/scripts/region_core/region_catalog.gd",
        "godot-prototype/scripts/world_core/world_catalog.gd"
      ]
    },
    {
      "path": "godot-prototype/scripts/open_world_content/catalog.gd.uid",
      "sha": "a88c1c176d327809d0a7ee5dfc0fd4b20d6ca779",
      "aSha": "a88c1c176d327809d0a7ee5dfc0fd4b20d6ca779",
      "status": "identical",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/open_world_content/planner.gd",
      "sha": "4389aac3eda6d978bb8cc409eb143b4c4c0b269b",
      "aSha": "4389aac3eda6d978bb8cc409eb143b4c4c0b269b",
      "status": "identical",
      "deps": [
        "godot-prototype/scripts/open_world_content/catalog.gd",
        "godot-prototype/scripts/open_world_content/planner.gd.uid",
        "godot-prototype/scripts/region_core/region_validator.gd"
      ]
    },
    {
      "path": "godot-prototype/scripts/open_world_content/planner.gd.uid",
      "sha": "88501055d5a2a9b63fbfd7e986d354c5057eb073",
      "aSha": "88501055d5a2a9b63fbfd7e986d354c5057eb073",
      "status": "identical",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/quest_content_v2/acts_ii_v/act_content_data.gd",
      "sha": "ca6bfe8fcfd995877bb921e3cd5a626dfa8e183a",
      "aSha": "",
      "status": "missing_in_A",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/quest_content_v2/acts_ii_v/act_content.gd",
      "sha": "767c525478e50450d87b18d1495fea6a116fb3bf",
      "aSha": "",
      "status": "missing_in_A",
      "deps": [
        "godot-prototype/scripts/campaign_core/campaign_catalog.gd",
        "godot-prototype/scripts/open_world_content/catalog.gd",
        "godot-prototype/scripts/quest_content_v2/acts_ii_v/act_content_data.gd",
        "godot-prototype/scripts/quest_content_v2/forest_content.gd",
        "godot-prototype/scripts/regional_activity_content/catalog.gd",
        "godot-prototype/scripts/world_v2/world_catalog.gd"
      ]
    },
    {
      "path": "godot-prototype/scripts/quest_content_v2/continuity_checks/continuity.gd",
      "sha": "0fe42fd150fecfc86dd61ef2262f99e800b5a68d",
      "aSha": "",
      "status": "missing_in_A",
      "deps": [
        "godot-prototype/scripts/campaign_core/campaign_catalog.gd",
        "godot-prototype/scripts/encounter_ecology_v2/ecology.gd",
        "godot-prototype/scripts/interior_core/service_catalog.gd",
        "godot-prototype/scripts/open_world_content/catalog.gd",
        "godot-prototype/scripts/quest_content_v2/acts_ii_v/act_content_data.gd",
        "godot-prototype/scripts/quest_content_v2/forest_content_data.gd",
        "godot-prototype/scripts/regional_event_core/event_catalog.gd",
        "godot-prototype/scripts/world_v2/world_catalog.gd"
      ]
    },
    {
      "path": "godot-prototype/scripts/quest_content_v2/forest_content_data.gd",
      "sha": "6b6fb5d4c66a1c88dfc00929925f61b4698663c9",
      "aSha": "6b6fb5d4c66a1c88dfc00929925f61b4698663c9",
      "status": "identical",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/quest_content_v2/forest_content.gd",
      "sha": "79cd824798172b44df277426290364513ba67de3",
      "aSha": "79cd824798172b44df277426290364513ba67de3",
      "status": "identical",
      "deps": [
        "godot-prototype/scripts/campaign_core/campaign_catalog.gd",
        "godot-prototype/scripts/open_world_content/catalog.gd",
        "godot-prototype/scripts/quest_content_v2/forest_content_data.gd",
        "godot-prototype/scripts/regional_activity_content/catalog.gd",
        "godot-prototype/scripts/regional_event_core/event_catalog.gd",
        "godot-prototype/scripts/slice_quest_core/catalog.gd",
        "godot-prototype/scripts/world_v2/layout/forest_layout.gd",
        "godot-prototype/scripts/world_v2/world_catalog.gd"
      ]
    },
    {
      "path": "godot-prototype/scripts/region_core/encounter_director.gd",
      "sha": "b5fc21835cbfd520ce2c16700c621d6aa0d1f270",
      "aSha": "b5fc21835cbfd520ce2c16700c621d6aa0d1f270",
      "status": "identical",
      "deps": [
        "godot-prototype/scripts/region_core/encounter_director.gd.uid",
        "godot-prototype/scripts/region_core/region_catalog.gd"
      ]
    },
    {
      "path": "godot-prototype/scripts/region_core/encounter_director.gd.uid",
      "sha": "50b7db77474eeed337c07177d8f4ca251672d72a",
      "aSha": "50b7db77474eeed337c07177d8f4ca251672d72a",
      "status": "identical",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/region_core/region_catalog.gd",
      "sha": "e2550aff9c40f39ca1fd9e48fe58a6c16048eae0",
      "aSha": "e2550aff9c40f39ca1fd9e48fe58a6c16048eae0",
      "status": "identical",
      "deps": [
        "godot-prototype/scripts/region_core/region_catalog.gd.uid",
        "godot-prototype/scripts/world_core/world_catalog.gd"
      ]
    },
    {
      "path": "godot-prototype/scripts/region_core/region_catalog.gd.uid",
      "sha": "52063f118f771375e0fa8100827a2e939021f378",
      "aSha": "52063f118f771375e0fa8100827a2e939021f378",
      "status": "identical",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/region_core/region_generator.gd",
      "sha": "f5cd1db3a2bbd135e06d35148654030c31050b13",
      "aSha": "f5cd1db3a2bbd135e06d35148654030c31050b13",
      "status": "identical",
      "deps": [
        "godot-prototype/scripts/region_core/encounter_director.gd",
        "godot-prototype/scripts/region_core/region_catalog.gd",
        "godot-prototype/scripts/region_core/region_generator.gd.uid",
        "godot-prototype/scripts/world_core/world_catalog.gd"
      ]
    },
    {
      "path": "godot-prototype/scripts/region_core/region_generator.gd.uid",
      "sha": "61e99d4d6feb0f30776c295679863fe591facdbb",
      "aSha": "61e99d4d6feb0f30776c295679863fe591facdbb",
      "status": "identical",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/region_core/region_validator.gd",
      "sha": "014a6d07f65abb9690ee181b4aefabaf35b8741e",
      "aSha": "014a6d07f65abb9690ee181b4aefabaf35b8741e",
      "status": "identical",
      "deps": [
        "godot-prototype/scripts/region_core/encounter_director.gd",
        "godot-prototype/scripts/region_core/region_catalog.gd",
        "godot-prototype/scripts/region_core/region_generator.gd",
        "godot-prototype/scripts/region_core/region_validator.gd.uid",
        "godot-prototype/scripts/world_core/world_catalog.gd"
      ]
    },
    {
      "path": "godot-prototype/scripts/region_core/region_validator.gd.uid",
      "sha": "a5c210389a4c5a4cef06615cac5e4903a79ce459",
      "aSha": "a5c210389a4c5a4cef06615cac5e4903a79ce459",
      "status": "identical",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/regional_activity_content/catalog.gd",
      "sha": "0af85e568ab0687f5873cc1665b340a19090f318",
      "aSha": "0af85e568ab0687f5873cc1665b340a19090f318",
      "status": "identical",
      "deps": [
        "godot-prototype/scripts/activities/activity_rules.gd",
        "godot-prototype/scripts/encounter_core/creature_catalog.gd",
        "godot-prototype/scripts/open_world_content/catalog.gd",
        "godot-prototype/scripts/region_core/region_catalog.gd",
        "godot-prototype/scripts/regional_activity_content/catalog.gd.uid",
        "godot-prototype/scripts/regional_event_core/event_catalog.gd"
      ]
    },
    {
      "path": "godot-prototype/scripts/regional_activity_content/catalog.gd.uid",
      "sha": "464937161ec4290b01d5c925d94a625bc88c1f34",
      "aSha": "464937161ec4290b01d5c925d94a625bc88c1f34",
      "status": "identical",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/regional_event_core/event_catalog.gd",
      "sha": "76f87c0b87454f3c733bdbc3a82bfeb5ec26d960",
      "aSha": "76f87c0b87454f3c733bdbc3a82bfeb5ec26d960",
      "status": "identical",
      "deps": [
        "godot-prototype/scripts/open_world_content/catalog.gd",
        "godot-prototype/scripts/region_core/region_catalog.gd",
        "godot-prototype/scripts/regional_event_core/event_catalog.gd.uid"
      ]
    },
    {
      "path": "godot-prototype/scripts/regional_event_core/event_catalog.gd.uid",
      "sha": "43614cf66b099d386b8c3d96f8bc44fc07a68072",
      "aSha": "43614cf66b099d386b8c3d96f8bc44fc07a68072",
      "status": "identical",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/slice_quest_core/catalog.gd",
      "sha": "7c7a940d5b50ad2bb81af1fc9dfba0a12708c7f0",
      "aSha": "7c7a940d5b50ad2bb81af1fc9dfba0a12708c7f0",
      "status": "identical",
      "deps": [
        "godot-prototype/scripts/campaign_core/campaign_catalog.gd",
        "godot-prototype/scripts/interior_core/service_catalog.gd",
        "godot-prototype/scripts/open_world_content/catalog.gd",
        "godot-prototype/scripts/slice_quest_core/catalog.gd.uid",
        "godot-prototype/scripts/world_core/world_catalog.gd"
      ]
    },
    {
      "path": "godot-prototype/scripts/slice_quest_core/catalog.gd.uid",
      "sha": "4218e4d0c5a31f69d390df2b0d6c2406fcc2bf2d",
      "aSha": "4218e4d0c5a31f69d390df2b0d6c2406fcc2bf2d",
      "status": "identical",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/waypoint_core/catalog.gd",
      "sha": "d47fe22b5d83f881cd1a6921404e96b5ccb9e762",
      "aSha": "d47fe22b5d83f881cd1a6921404e96b5ccb9e762",
      "status": "identical",
      "deps": [
        "godot-prototype/scripts/landmark_core/catalog.gd",
        "godot-prototype/scripts/region_core/region_catalog.gd",
        "godot-prototype/scripts/waypoint_core/catalog.gd.uid",
        "godot-prototype/scripts/world_core/world_catalog.gd"
      ]
    },
    {
      "path": "godot-prototype/scripts/waypoint_core/catalog.gd.uid",
      "sha": "b59329c33ebb1e953273fc05cd16ffcc2a599825",
      "aSha": "b59329c33ebb1e953273fc05cd16ffcc2a599825",
      "status": "identical",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/waypoint_core/projection.gd",
      "sha": "4b99f7148f71c0e52c2dfa58e7c43849df5fea2b",
      "aSha": "4b99f7148f71c0e52c2dfa58e7c43849df5fea2b",
      "status": "identical",
      "deps": [
        "godot-prototype/scripts/open_world_content/catalog.gd",
        "godot-prototype/scripts/open_world_content/planner.gd",
        "godot-prototype/scripts/region_core/region_validator.gd",
        "godot-prototype/scripts/waypoint_core/catalog.gd",
        "godot-prototype/scripts/waypoint_core/projection.gd.uid"
      ]
    },
    {
      "path": "godot-prototype/scripts/waypoint_core/projection.gd.uid",
      "sha": "813689dd5a0f4eddcb834ed018ffc51f04651ff9",
      "aSha": "813689dd5a0f4eddcb834ed018ffc51f04651ff9",
      "status": "identical",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/world_core/world_catalog.gd",
      "sha": "b29b5e72b7bc909f5d8be0a60e7b48778e618e0b",
      "aSha": "b29b5e72b7bc909f5d8be0a60e7b48778e618e0b",
      "status": "identical",
      "deps": [
        "godot-prototype/scripts/world_core/world_catalog.gd.uid"
      ]
    },
    {
      "path": "godot-prototype/scripts/world_core/world_catalog.gd.uid",
      "sha": "a768c6912943858cbf7500f6d326b4ccb32330ba",
      "aSha": "a768c6912943858cbf7500f6d326b4ccb32330ba",
      "status": "identical",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/world_v2/activity_mutators/mutator_data.gd",
      "sha": "9ecfa19f366bd2cab2b1e99e2b435b0083d3fb04",
      "aSha": "",
      "status": "missing_in_A",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/world_v2/activity_mutators/mutators.gd",
      "sha": "0ff67eabada7989fef88ab578fe087d103fbe8e3",
      "aSha": "",
      "status": "missing_in_A",
      "deps": [
        "godot-prototype/scripts/activities/activity_catalog.gd",
        "godot-prototype/scripts/activities/activity_rules.gd",
        "godot-prototype/scripts/world_v2/activity_mutators/mutator_data.gd",
        "godot-prototype/scripts/world_v2/expedition_content/expedition_catalog.gd"
      ]
    },
    {
      "path": "godot-prototype/scripts/world_v2/dungeon_variants/dungeon_variants.gd",
      "sha": "3524f31ce8508b1bb7585b6079760cd41968634e",
      "aSha": "",
      "status": "missing_in_A",
      "deps": [
        "godot-prototype/scripts/dungeons/dungeon_catalog.gd",
        "godot-prototype/scripts/dungeons/dungeon_generator.gd",
        "godot-prototype/scripts/dungeons/dungeon_validator.gd",
        "godot-prototype/scripts/world_v2/dungeon_variants/variant_data.gd",
        "godot-prototype/scripts/world_v2/world_catalog.gd"
      ]
    },
    {
      "path": "godot-prototype/scripts/world_v2/dungeon_variants/variant_data.gd",
      "sha": "e3c4f2785144d8f7c049003ecf492dece44e045b",
      "aSha": "",
      "status": "missing_in_A",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/world_v2/expedition_content/expedition_catalog.gd",
      "sha": "263ad4a66d12f18b1557d249cd1660ce6334cb7f",
      "aSha": "",
      "status": "missing_in_A",
      "deps": [
        "godot-prototype/scripts/activities/activity_catalog.gd",
        "godot-prototype/scripts/campaign_core/campaign_catalog.gd",
        "godot-prototype/scripts/dungeons/dungeon_catalog.gd",
        "godot-prototype/scripts/encounter_ecology_v2/ecology.gd",
        "godot-prototype/scripts/open_world_content/catalog.gd",
        "godot-prototype/scripts/regional_activity_content/catalog.gd",
        "godot-prototype/scripts/world_v2/expedition_content/expedition_data.gd",
        "godot-prototype/scripts/world_v2/world_catalog.gd"
      ]
    },
    {
      "path": "godot-prototype/scripts/world_v2/expedition_content/expedition_data.gd",
      "sha": "d22209dcb80a2b3424356e1f6ff9231099ccfa6f",
      "aSha": "",
      "status": "missing_in_A",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/world_v2/integration_fixtures/world_fixture.gd",
      "sha": "0c87c2ac756778913bf52bd55eacc963daf54fd0",
      "aSha": "",
      "status": "missing_in_A",
      "deps": [
        "godot-prototype/scripts/campaign_core/campaign_catalog.gd",
        "godot-prototype/scripts/encounter_ecology_v2/ecology.gd",
        "godot-prototype/scripts/open_world_content/catalog.gd",
        "godot-prototype/scripts/quest_content_v2/acts_ii_v/act_content.gd",
        "godot-prototype/scripts/quest_content_v2/forest_content_data.gd",
        "godot-prototype/scripts/world_v2/layout/acts_ii_v/act_ii_layout.gd",
        "godot-prototype/scripts/world_v2/layout/acts_ii_v/act_iii_layout.gd",
        "godot-prototype/scripts/world_v2/layout/acts_ii_v/act_iv_layout.gd",
        "godot-prototype/scripts/world_v2/layout/acts_ii_v/act_v_layout.gd",
        "godot-prototype/scripts/world_v2/layout/forest_layout.gd",
        "godot-prototype/scripts/world_v2/layout/hub_links/boundary.gd",
        "godot-prototype/scripts/world_v2/layout/hub_links/hub_layout.gd",
        "godot-prototype/scripts/world_v2/world_catalog.gd"
      ]
    },
    {
      "path": "godot-prototype/scripts/world_v2/layout/acts_ii_v/act_ii_data.gd",
      "sha": "e1c2b189ced29ac315eb0d895626ad5d38354b30",
      "aSha": "",
      "status": "missing_in_A",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/world_v2/layout/acts_ii_v/act_ii_layout.gd",
      "sha": "5d3b7e2dcab8ec8c6959d0fd5a5647756d07668f",
      "aSha": "",
      "status": "missing_in_A",
      "deps": [
        "godot-prototype/scripts/world_v2/layout/acts_ii_v/act_ii_data.gd",
        "godot-prototype/scripts/world_v2/layout/forest_layout.gd"
      ]
    },
    {
      "path": "godot-prototype/scripts/world_v2/layout/acts_ii_v/act_iii_data.gd",
      "sha": "2b60dc6cfec9448434d2b8a2c01a41ff08d2f6c3",
      "aSha": "",
      "status": "missing_in_A",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/world_v2/layout/acts_ii_v/act_iii_layout.gd",
      "sha": "937f40db0970cfdcc8b4bb0f22432a54cea5a646",
      "aSha": "",
      "status": "missing_in_A",
      "deps": [
        "godot-prototype/scripts/world_v2/layout/acts_ii_v/act_ii_layout.gd",
        "godot-prototype/scripts/world_v2/layout/acts_ii_v/act_iii_data.gd"
      ]
    },
    {
      "path": "godot-prototype/scripts/world_v2/layout/acts_ii_v/act_iv_data.gd",
      "sha": "390128773da6aa3ed6dc4bd0bbc4f1c968fc8be3",
      "aSha": "",
      "status": "missing_in_A",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/world_v2/layout/acts_ii_v/act_iv_layout.gd",
      "sha": "fbbeeb830e78558cd56dd75bde8fd37c49fda0a6",
      "aSha": "",
      "status": "missing_in_A",
      "deps": [
        "godot-prototype/scripts/world_v2/layout/acts_ii_v/act_ii_layout.gd",
        "godot-prototype/scripts/world_v2/layout/acts_ii_v/act_iv_data.gd"
      ]
    },
    {
      "path": "godot-prototype/scripts/world_v2/layout/acts_ii_v/act_v_data.gd",
      "sha": "47918650adac78a84ba9dd9fcd3dbbf1991f5b8c",
      "aSha": "",
      "status": "missing_in_A",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/world_v2/layout/acts_ii_v/act_v_layout.gd",
      "sha": "8ea4533926b164746b80e8a1cb06e9f4e60a8da8",
      "aSha": "",
      "status": "missing_in_A",
      "deps": [
        "godot-prototype/scripts/world_v2/layout/acts_ii_v/act_ii_layout.gd",
        "godot-prototype/scripts/world_v2/layout/acts_ii_v/act_v_data.gd"
      ]
    },
    {
      "path": "godot-prototype/scripts/world_v2/layout/forest_data.gd",
      "sha": "e2129c859788e8ef78876ee90d076c41a164774c",
      "aSha": "e2129c859788e8ef78876ee90d076c41a164774c",
      "status": "identical",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/world_v2/layout/forest_layout.gd",
      "sha": "35ea92106ad2a11da9caf13e4da64ceb3df71d64",
      "aSha": "35ea92106ad2a11da9caf13e4da64ceb3df71d64",
      "status": "identical",
      "deps": [
        "godot-prototype/scripts/encounter_ecology_v2/ecology.gd",
        "godot-prototype/scripts/open_world_content/catalog.gd",
        "godot-prototype/scripts/world_v2/layout/forest_data.gd",
        "godot-prototype/scripts/world_v2/world_catalog.gd"
      ]
    },
    {
      "path": "godot-prototype/scripts/world_v2/layout/hub_links/boundary.gd",
      "sha": "84578e67fc2f724380feb9340b229659341455a5",
      "aSha": "",
      "status": "missing_in_A",
      "deps": [
        "godot-prototype/scripts/world_v2/layout/acts_ii_v/act_ii_layout.gd",
        "godot-prototype/scripts/world_v2/layout/forest_layout.gd",
        "godot-prototype/scripts/world_v2/world_catalog.gd"
      ]
    },
    {
      "path": "godot-prototype/scripts/world_v2/layout/hub_links/hub_layout.gd",
      "sha": "c04b29cf3eb5e22cf5b26d70fdcf4b9a89aaa15a",
      "aSha": "",
      "status": "missing_in_A",
      "deps": [
        "godot-prototype/scripts/world_v2/layout/forest_layout.gd"
      ]
    },
    {
      "path": "godot-prototype/scripts/world_v2/regional_event_variants/event_data.gd",
      "sha": "0f5abc2e1ab2d7f04f458bbf141f3ce68550c13d",
      "aSha": "",
      "status": "missing_in_A",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/world_v2/regional_event_variants/event_variants.gd",
      "sha": "0de6fe01a0b874879812335005af6219058e739c",
      "aSha": "",
      "status": "missing_in_A",
      "deps": [
        "godot-prototype/scripts/activities/activity_rules.gd",
        "godot-prototype/scripts/open_world_content/catalog.gd",
        "godot-prototype/scripts/regional_activity_content/catalog.gd",
        "godot-prototype/scripts/world_v2/regional_event_variants/event_data.gd",
        "godot-prototype/scripts/world_v2/world_catalog.gd"
      ]
    },
    {
      "path": "godot-prototype/scripts/world_v2/secret_candidates/secret_data.gd",
      "sha": "f16d1cd8dde78ccbf0eca306e62d6d0b9746119b",
      "aSha": "",
      "status": "missing_in_A",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/world_v2/secret_candidates/secret_routes.gd",
      "sha": "fd17e327a2f8e174a440ca03b21d2474304ef0e5",
      "aSha": "",
      "status": "missing_in_A",
      "deps": [
        "godot-prototype/scripts/activities/activity_rules.gd",
        "godot-prototype/scripts/open_world_content/catalog.gd",
        "godot-prototype/scripts/world_v2/secret_candidates/secret_data.gd",
        "godot-prototype/scripts/world_v2/world_catalog.gd"
      ]
    },
    {
      "path": "godot-prototype/scripts/world_v2/terrain_variation/terrain_data.gd",
      "sha": "93da8bf18a7382af15958b9f21940328e484180b",
      "aSha": "",
      "status": "missing_in_A",
      "deps": []
    },
    {
      "path": "godot-prototype/scripts/world_v2/terrain_variation/terrain_variation.gd",
      "sha": "247a78b54d1d6afacc62e678a29ad7acbc0c7571",
      "aSha": "",
      "status": "missing_in_A",
      "deps": [
        "godot-prototype/scripts/world_v2/integration_fixtures/world_fixture.gd",
        "godot-prototype/scripts/world_v2/terrain_variation/terrain_data.gd"
      ]
    },
    {
      "path": "godot-prototype/scripts/world_v2/world_catalog.gd",
      "sha": "c6e1af967d4ad73575507a7ea55923602e1e2962",
      "aSha": "c6e1af967d4ad73575507a7ea55923602e1e2962",
      "status": "identical",
      "deps": [
        "godot-prototype/scripts/world_core/world_catalog.gd",
        "godot-prototype/scripts/world_v2/world_data.gd"
      ]
    },
    {
      "path": "godot-prototype/scripts/world_v2/world_data.gd",
      "sha": "165a8d11dfcceabb6b53b7453da657a33d735242",
      "aSha": "165a8d11dfcceabb6b53b7453da657a33d735242",
      "status": "identical",
      "deps": []
    }
  ],
  "counts": {
    "identical": 50,
    "conflict": 0,
    "missing_in_A": 28
  },
  "unresolved": [],
  "excluded": [
    "godot-prototype/scripts/integration/",
    "godot-prototype/scripts/world/",
    "godot-prototype/project.godot",
    "godot-prototype/scenes/"
  ],
  "automaticImportAllowed": false
}
