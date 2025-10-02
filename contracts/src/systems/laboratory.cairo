use starknet::ContractAddress;
use dojo::world::{IWorldDispatcher, IWorldDispatcherTrait};
use potion_masters_guild::models::laboratory::{Laboratory, LaboratoryTrait, LabEquipment};
use potion_masters_guild::models::player::{Player, PlayerTrait};

#[dojo::interface]
trait ILaboratorySystem {
    fn upgrade_laboratory(ref world: IWorldDispatcher);
    fn install_equipment(ref world: IWorldDispatcher, equipment_id: u32);
    fn get_laboratory_info(world: @IWorldDispatcher, player_id: ContractAddress) -> Laboratory;
}

#[dojo::contract]
mod laboratory_system {
    use super::{ILaboratorySystem, Laboratory, LaboratoryTrait, LabEquipment, Player, PlayerTrait};
    use starknet::{ContractAddress, get_caller_address};

    #[abi(embed_v0)]
    impl LaboratorySystemImpl of ILaboratorySystem<ContractState> {
        fn upgrade_laboratory(ref world: IWorldDispatcher) {
            let player_id = get_caller_address();
            
            let mut player = get!(world, player_id, (Player));
            let mut lab = get!(world, player_id, (Laboratory));
            
            assert(lab.can_upgrade(), 'Max lab level reached');
            
            let upgrade_cost = lab.get_upgrade_cost();
            assert(player.spend_gold(upgrade_cost), 'Insufficient gold');
            
            lab.upgrade_level();
            
            set!(world, (player, lab));
            
            emit!(world, LaboratoryUpgraded {
                player_id,
                new_level: lab.lab_level,
                cost: upgrade_cost,
            });
        }

        fn install_equipment(ref world: IWorldDispatcher, equipment_id: u32) {
            let player_id = get_caller_address();
            
            let mut player = get!(world, player_id, (Player));
            let mut lab = get!(world, player_id, (Laboratory));
            let equipment = get!(world, equipment_id, (LabEquipment));
            
            assert(equipment.can_install(lab.lab_level), 'Lab level too low');
            assert(player.spend_gold(equipment.cost), 'Insufficient gold');
            
            // Apply equipment bonuses based on type
            match equipment.equipment_type {
                potion_masters_guild::models::laboratory::EquipmentType::SafetyGear => {
                    lab.install_safety_equipment();
                },
                potion_masters_guild::models::laboratory::EquipmentType::MagicEnhancer => {
                    lab.install_rare_equipment();
                },
                _ => {
                    lab.install_advanced_tools();
                }
            }
            
            set!(world, (player, lab));
            
            emit!(world, EquipmentInstalled {
                player_id,
                equipment_id,
                cost: equipment.cost,
            });
        }

        fn get_laboratory_info(
            world: @IWorldDispatcher,
            player_id: ContractAddress
        ) -> Laboratory {
            get!(world, player_id, (Laboratory))
        }
    }

    #[event]
    #[derive(Drop, starknet::Event)]
    enum Event {
        LaboratoryUpgraded: LaboratoryUpgraded,
        EquipmentInstalled: EquipmentInstalled,
    }

    #[derive(Drop, starknet::Event)]
    struct LaboratoryUpgraded {
        player_id: ContractAddress,
        new_level: u8,
        cost: u64,
    }

    #[derive(Drop, starknet::Event)]
    struct EquipmentInstalled {
        player_id: ContractAddress,
        equipment_id: u32,
        cost: u64,
    }
}