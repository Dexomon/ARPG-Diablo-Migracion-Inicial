import {verifyAct,read} from '../act2_adapter/oracle.mjs';
console.log(verifyAct(read('world_v2/world_data.gd'),read('world_v2/layout/acts_ii_v/act_iii_data.gd'),read('encounter_ecology_v2/ecology_data.gd'),2));
