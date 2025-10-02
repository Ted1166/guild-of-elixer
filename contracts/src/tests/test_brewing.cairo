#[cfg(test)]
mod brewing_tests {
    use starknet::ContractAddress;
    use dojo::world::{IWorldDispatcher, IWorldDispatcherTrait};
    use dojo::utils::test::{spawn_test_world, deploy_contract};
    
    use potion_masters_guild::models::player::{Player, player, PlayerInventory, player_inventory};
    use potion_masters_guild::models::laboratory::{Laboratory, laboratory};
    use potion_masters_guild::models::recipe::{Recipe, recipe, PlayerRecipe, player_recipe, RecipeIngredient, recipe_ingredient};
    use potion_masters_guild::models::potion::{Potion, potion};
    use potion_masters_guild::models::ingredient::{Ingredient, ingredient};
    use potion_masters_guild::models::game_state::{IDCounter, i_d_counter};
    
    use potion_masters_guild::systems::player_system::{player_system, IPlayerSystemDispatcher, IPlayerSystemDispatcherTrait};
    use potion_masters_guild::systems::brewing_system::{brewing_system, IBrewingSystemDispatcher, IBrewingSystemDispatcherTrait};
    use potion_masters_guild::systems::init_system::{init_system, IInitSystemDispatcher, IInitSystemDispatcherTrait};

    fn setup_world() -> (IWorldDispatcher, IPlayerSystemDispatcher, IBrewingSystemDispatcher, IInitSystemDispatcher, ContractAddress) {
        let mut models = array![
            player::TEST_CLASS_HASH,
            player_inventory::TEST_CLASS_HASH,
            laboratory::TEST_CLASS_HASH,
            recipe::TEST_CLASS_HASH,
            player_recipe::TEST_CLASS_HASH,
            recipe_ingredient::TEST_CLASS_HASH,
            potion::TEST_CLASS_HASH,
            ingredient::TEST_CLASS_HASH,
            i_d_counter::TEST_CLASS_HASH,
        ];
        
        let world = spawn_test_world("potion_masters_guild", models);
        
        let player_system_address = world.deploy_contract(
            'salt1',
            player_system::TEST_CLASS_HASH.try_into().unwrap(),
            array![].span()
        );
        
        let brewing_system_address = world.deploy_contract(
            'salt2',
            brewing_system::TEST_CLASS_HASH.try_into().unwrap(),
            array![].span()
        );
        
        let init_system_address = world.deploy_contract(
            'salt3',
            init_system::TEST_CLASS_HASH.try_into().unwrap(),
            array![].span()
        );
        
        let player_system = IPlayerSystemDispatcher { contract_address: player_system_address };
        let brewing_system = IBrewingSystemDispatcher { contract_address: brewing_system_address };
        let init_system = IInitSystemDispatcher { contract_address: init_system_address };
        
        (world, player_system, brewing_system, init_system, player_system_address)
    }

    #[test]
    #[available_gas(30000000)]
    fn test_complete_brewing_flow() {
        let (world, player_system, brewing_system, init_system, player_address) = setup_world();
        
        init_system.initialize_game();
        
        player_system.create_player('TestAlchemist');
        
        let player = player_system.get_player(player_address);
        assert(player.name == 'TestAlchemist', 'Wrong player name');
        assert(player.gold == 100, 'Wrong starting gold');
        
        let player_recipe = potion_masters_guild::models::recipe::PlayerRecipeTrait::new(
            player_address,
            1,
            starknet::get_block_timestamp()
        );
        set!(world, (player_recipe));
        
        let mut inventory1 = PlayerInventory {
            player_id: player_address,
            ingredient_id: 1,
            quantity: 5,
        };
        let mut inventory2 = PlayerInventory {
            player_id: player_address,
            ingredient_id: 2,
            quantity: 5,
        };
        set!(world, (inventory1, inventory2));
        
        let process_id = brewing_system.start_brewing(1);
        assert(process_id > 0, 'Brewing did not start');
        
        starknet::testing::set_block_timestamp(starknet::get_block_timestamp() + 1800);
        
        let potion_id = brewing_system.complete_brewing(process_id);
        
        if potion_id > 0 {
            let potion = get!(world, potion_id, (Potion));
            assert(potion.creator == player_address, 'Wrong potion creator');
            assert(potion.recipe_name == 'healing_potion', 'Wrong potion type');
        }
    }

    #[test]
    #[available_gas(30000000)]
    #[should_panic(expected: ('Insufficient ingredients', ))]
    fn test_brewing_without_ingredients() {
        let (world, player_system, brewing_system, init_system, player_address) = setup_world();
        
        init_system.initialize_game();
        player_system.create_player('TestAlchemist');
        
        let player_recipe = potion_masters_guild::models::recipe::PlayerRecipeTrait::new(
            player_address,
            1,
            starknet::get_block_timestamp()
        );
        set!(world, (player_recipe));
        
        brewing_system.start_brewing(1);
    }

    #[test]
    #[available_gas(30000000)]
    #[should_panic(expected: ('Recipe not known', ))]
    fn test_brewing_unknown_recipe() {
        let (world, player_system, brewing_system, init_system, player_address) = setup_world();
        
        init_system.initialize_game();
        player_system.create_player('TestAlchemist');
        
        let mut inventory = PlayerInventory {
            player_id: player_address,
            ingredient_id: 1,
            quantity: 10,
        };
        set!(world, (inventory));
        
        brewing_system.start_brewing(1);
    }
}