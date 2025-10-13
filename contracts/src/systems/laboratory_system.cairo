use starknet::ContractAddress;
use guild_of_elixer::models::laboratory::{Laboratory, LaboratoryTrait, LabEquipment};
use guild_of_elixer::models::player::{Player, PlayerTrait};

#[starknet::interface]
trait ILaboratorySystem<T> {
    fn upgrade_laboratory(ref self: T);
    fn install_equipment(ref self: T, equipment_id: u32);
    fn get_laboratory_info(self: @T, player_id: ContractAddress) -> Laboratory;
}

#[dojo::contract]
mod laboratory_system {
    use super::{ILaboratorySystem, Laboratory, LaboratoryTrait, LabEquipment, Player, PlayerTrait};
    use starknet::{ContractAddress, get_caller_address};
    use dojo::model::ModelStorage;
    use starknet::event::EventEmitter;
    use guild_of_elixer::models::laboratory::LabEquipmentTrait;

    #[event]
    #[derive(Drop, starknet::Event)]
    pub enum Event {
        LaboratoryUpgraded: LaboratoryUpgraded,
        EquipmentInstalled: EquipmentInstalled,
    }

    #[derive(Drop, starknet::Event)]
    pub struct LaboratoryUpgraded {
        #[key]
        pub player_id: ContractAddress,
        pub new_level: u8,
        pub cost: u64,
    }

    #[derive(Drop, starknet::Event)]
    pub struct EquipmentInstalled {
        #[key]
        pub player_id: ContractAddress,
        pub equipment_id: u32,
        pub cost: u64,
    }

    #[abi(embed_v0)]
    impl LaboratorySystemImpl of ILaboratorySystem<ContractState> {
        fn upgrade_laboratory(ref self: ContractState) {
            let mut world = self.world_default();
            let player_id = get_caller_address();
            
            let mut player: Player = world.read_model(player_id);
            let mut lab: Laboratory = world.read_model(player_id);
            
            assert!(lab.can_upgrade(), "Max lab level reached");
            
            let upgrade_cost = lab.get_upgrade_cost();
            assert!(player.spend_gold(upgrade_cost), "Insufficient gold");
            
            lab.upgrade_level();
            
            world.write_model(@player);
            world.write_model(@lab);
            
            self.emit(Event::LaboratoryUpgraded(
                LaboratoryUpgraded {
                    player_id,
                    new_level: lab.lab_level,
                    cost: upgrade_cost,
                }
            ));
        }

        fn install_equipment(ref self: ContractState, equipment_id: u32) {
            let mut world = self.world_default();
            let player_id = get_caller_address();
            
            let mut player: Player = world.read_model(player_id);
            let mut lab: Laboratory = world.read_model(player_id);
            let equipment: LabEquipment = world.read_model(equipment_id);
            
            assert!(equipment.can_install(lab.lab_level), "Lab level too low");
            assert!(player.spend_gold(equipment.cost), "Insufficient gold");
            
            match equipment.equipment_type {
                guild_of_elixer::models::laboratory::EquipmentType::SafetyGear => {
                    lab.install_safety_equipment();
                },
                guild_of_elixer::models::laboratory::EquipmentType::MagicEnhancer => {
                    lab.install_rare_equipment();
                },
                _ => {
                    lab.install_advanced_tools();
                }
            }
            
            world.write_model(@player);
            world.write_model(@lab);
            
            self.emit(Event::EquipmentInstalled(
                EquipmentInstalled {
                    player_id,
                    equipment_id,
                    cost: equipment.cost,
                }
            ));
        }

        fn get_laboratory_info(
            self: @ContractState,
            player_id: ContractAddress
        ) -> Laboratory {
            let world = self.world_default();
            world.read_model(player_id)
        }
    }

    #[generate_trait]
    impl InternalImpl of InternalTrait {
        fn world_default(self: @ContractState) -> dojo::world::WorldStorage {
            self.world(@"guild_of_elixer")
        }
    }
}