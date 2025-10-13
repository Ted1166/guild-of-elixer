use starknet::ContractAddress;
use guild_of_elixer::models::player::{Player, PlayerTrait, PlayerInventory, Specialization};
use guild_of_elixer::models::laboratory::LaboratoryTrait;
use guild_of_elixer::models::game_state::{GameState, GameStateTrait};

#[starknet::interface]
trait IPlayerSystem<T> {
    fn create_player(ref self: T, name: felt252);
    fn get_player(self: @T, player_id: ContractAddress) -> Player;
    fn choose_specialization(ref self: T, specialization: Specialization);
    fn get_inventory(self: @T, player_id: ContractAddress, ingredient_id: u32) -> u32;
}

#[dojo::contract]
mod player_system {
    use super::{IPlayerSystem, Player, PlayerTrait, PlayerInventory, LaboratoryTrait};
    use super::{GameState, GameStateTrait, Specialization};
    use starknet::{ContractAddress, get_caller_address, get_block_timestamp};
    use dojo::model::ModelStorage;
    use core::num::traits::Zero;
    use starknet::event::EventEmitter;

    #[event]
    #[derive(Drop, starknet::Event)]
    pub enum Event {
        PlayerCreated: PlayerCreated,
        SpecializationChosen: SpecializationChosen,
    }

    #[derive(Drop, starknet::Event)]
    pub struct PlayerCreated {
        pub player_id: ContractAddress,
        pub name: felt252,
        pub timestamp: u64,
    }

    #[derive(Drop, starknet::Event)]
    pub struct SpecializationChosen {
        pub player_id: ContractAddress,
        pub specialization: Specialization,
    }

    #[abi(embed_v0)]
    impl PlayerSystemImpl of IPlayerSystem<ContractState> {
        fn create_player(ref self: ContractState, name: felt252) {
            let mut world = self.world_default();
            
            let player_id = get_caller_address();
            let timestamp = get_block_timestamp();
            
            let existing_player: Player = world.read_model(player_id);
            assert!(existing_player.player_id.is_zero(), "Player already exists");
            
            let player = PlayerTrait::new(player_id, name, timestamp);
            let lab = LaboratoryTrait::new(player_id);
            
            let mut game_state: GameState = world.read_model(1);
            game_state.add_player();
            
            let starting_inventory = PlayerInventory {
                player_id,
                ingredient_id: 1, 
                quantity: 5,
            };
            
            world.write_model(@player);
            world.write_model(@lab);
            world.write_model(@game_state);
            world.write_model(@starting_inventory);
            
            self.emit(Event::PlayerCreated(
                PlayerCreated { 
                    player_id, 
                    name,
                    timestamp 
                }
            ));
        }

        fn get_player(self: @ContractState, player_id: ContractAddress) -> Player {
            let world = self.world_default();
            world.read_model(player_id)
        }

        fn choose_specialization(ref self: ContractState, specialization: Specialization) {
            let mut world = self.world_default();
            
            let player_id = get_caller_address();
            let mut player: Player = world.read_model(player_id);
            
            assert!(player.specialization.is_none(), "Already specialized");
            assert!(player.reputation >= 10, "Need 10 reputation");
            
            player.specialization = Option::Some(specialization);
            world.write_model(@player);
            
            self.emit(Event::SpecializationChosen(
                SpecializationChosen { 
                    player_id, 
                    specialization 
                }
            ));
        }

        fn get_inventory(
            self: @ContractState, 
            player_id: ContractAddress, 
            ingredient_id: u32
        ) -> u32 {
            let world = self.world_default();
            let inventory: PlayerInventory = world.read_model((player_id, ingredient_id));
            inventory.quantity
        }
    }

    #[generate_trait]
    impl InternalImpl of InternalTrait {
        fn world_default(self: @ContractState) -> dojo::world::WorldStorage {
            self.world(@"guild_of_elixer")
        }
    }
}