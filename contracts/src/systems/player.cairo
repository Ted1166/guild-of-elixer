use starknet::ContractAddress;
use dojo::world::{IWorldDispatcher, IWorldDispatcherTrait};
use potion_masters_guild::models::player::{Player, PlayerTrait, PlayerInventory, GuildRank, Specialization};
use potion_masters_guild::models::laboratory::{Laboratory, LaboratoryTrait};
use potion_masters_guild::models::game_state::{GameState, IDCounter, IDCounterTrait};

#[dojo::interface]
trait IPlayerSystem {
    fn create_player(ref world: IWorldDispatcher, name: felt252);
    fn get_player(world: @IWorldDispatcher, player_id: ContractAddress) -> Player;
    fn choose_specialization(ref world: IWorldDispatcher, specialization: Specialization);
    fn get_inventory(world: @IWorldDispatcher, player_id: ContractAddress, ingredient_id: u32) -> u32;
}

#[dojo::contract]
mod player_system {
    use super::{IPlayerSystem, Player, PlayerTrait, PlayerInventory, Laboratory, LaboratoryTrait};
    use super::{GameState, IDCounter, IDCounterTrait, GuildRank, Specialization};
    use starknet::{ContractAddress, get_caller_address, get_block_timestamp};

    #[abi(embed_v0)]
    impl PlayerSystemImpl of IPlayerSystem<ContractState> {
        fn create_player(ref world: IWorldDispatcher, name: felt252) {
            let player_id = get_caller_address();
            let timestamp = get_block_timestamp();
            
            // Check if player already exists
            let existing_player = get!(world, player_id, (Player));
            assert(existing_player.player_id.is_zero(), 'Player already exists');
            
            // Create new player
            let player = PlayerTrait::new(player_id, name, timestamp);
            
            // Create starting laboratory
            let lab = LaboratoryTrait::new(player_id);
            
            // Update game state
            let mut game_state = get!(world, 1, (GameState));
            game_state.add_player();
            
            // Give starting ingredients (3 common herbs)
            let starting_inventory = PlayerInventory {
                player_id,
                ingredient_id: 1, // Common healing herb
                quantity: 5,
            };
            
            set!(world, (player, lab, game_state, starting_inventory));
            
            emit!(world, PlayerCreated { 
                player_id, 
                name,
                timestamp 
            });
        }

        fn get_player(world: @IWorldDispatcher, player_id: ContractAddress) -> Player {
            get!(world, player_id, (Player))
        }

        fn choose_specialization(ref world: IWorldDispatcher, specialization: Specialization) {
            let player_id = get_caller_address();
            let mut player = get!(world, player_id, (Player));
            
            assert(player.specialization.is_none(), 'Already specialized');
            assert(player.reputation >= 10, 'Need 10 reputation');
            
            player.specialization = Option::Some(specialization);
            set!(world, (player));
            
            emit!(world, SpecializationChosen { 
                player_id, 
                specialization 
            });
        }

        fn get_inventory(
            world: @IWorldDispatcher, 
            player_id: ContractAddress, 
            ingredient_id: u32
        ) -> u32 {
            let inventory = get!(world, (player_id, ingredient_id), (PlayerInventory));
            inventory.quantity
        }
    }

    #[event]
    #[derive(Drop, starknet::Event)]
    enum Event {
        PlayerCreated: PlayerCreated,
        SpecializationChosen: SpecializationChosen,
    }

    #[derive(Drop, starknet::Event)]
    struct PlayerCreated {
        player_id: ContractAddress,
        name: felt252,
        timestamp: u64,
    }

    #[derive(Drop, starknet::Event)]
    struct SpecializationChosen {
        player_id: ContractAddress,
        specialization: Specialization,
    }
}