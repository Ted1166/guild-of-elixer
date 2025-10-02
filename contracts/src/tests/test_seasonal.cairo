#[cfg(test)]
mod seasonal_tests {
    use starknet::ContractAddress;
    use dojo::world::{IWorldDispatcher, IWorldDispatcherTrait};
    use dojo::utils::test::{spawn_test_world, deploy_contract};
    
    use potion_masters_guild::models::game_state::{GameState, game_state, Season};
    use potion_masters_guild::models::ingredient::{IngredientMarket, ingredient_market};
    
    use potion_masters_guild::systems::seasonal_system::{seasonal_system, ISeasonalSystemDispatcher, ISeasonalSystemDispatcherTrait};
    use potion_masters_guild::systems::init_system::{init_system, IInitSystemDispatcher, IInitSystemDispatcherTrait};

    fn setup_world() -> (IWorldDispatcher, ISeasonalSystemDispatcher, IInitSystemDispatcher) {
        let mut models = array![
            game_state::TEST_CLASS_HASH,
            ingredient_market::TEST_CLASS_HASH,
        ];
        
        let world = spawn_test_world("potion_masters_guild", models);
        
        let seasonal_system_address = world.deploy_contract(
            'salt1',
            seasonal_system::TEST_CLASS_HASH.try_into().unwrap(),
            array![].span()
        );
        
        let init_system_address = world.deploy_contract(
            'salt2',
            init_system::TEST_CLASS_HASH.try_into().unwrap(),
            array![].span()
        );
        
        let seasonal_system = ISeasonalSystemDispatcher { contract_address: seasonal_system_address };
        let init_system = IInitSystemDispatcher { contract_address: init_system_address };
        
        (world, seasonal_system, init_system)
    }

    #[test]
    #[available_gas(30000000)]
    fn test_season_starts_as_spring() {
        let (world, seasonal_system, init_system) = setup_world();
        
        init_system.initialize_game();
        
        let season = seasonal_system.get_current_season();
        assert(season == Season::Spring, 'Should start in Spring');
    }

    #[test]
    #[available_gas(30000000)]
    fn test_season_advancement() {
        let (world, seasonal_system, init_system) = setup_world();
        
        init_system.initialize_game();
        
        let initial_time = starknet::get_block_timestamp();
        starknet::testing::set_block_timestamp(initial_time + (30 * 86400));
        
        seasonal_system.advance_season();
        
        let season = seasonal_system.get_current_season();
        assert(season == Season::Summer, 'Should advance to Summer');
    }

    #[test]
    #[available_gas(30000000)]
    fn test_seasonal_market_adjustment() {
        let (world, seasonal_system, init_system) = setup_world();
        
        init_system.initialize_game();
        
        let spring_market = get!(world, 1, (IngredientMarket));
        let spring_price = spring_market.price_modifier;
        
        starknet::testing::set_block_timestamp(starknet::get_block_timestamp() + (90 * 86400));
        seasonal_system.advance_season(); 
        starknet::testing::set_block_timestamp(starknet::get_block_timestamp() + (30 * 86400));
        seasonal_system.advance_season(); 
        starknet::testing::set_block_timestamp(starknet::get_block_timestamp() + (30 * 86400));
        seasonal_system.advance_season(); 
        
        let winter_market = get!(world, 1, (IngredientMarket));
        let winter_price = winter_market.price_modifier;
        
        assert(winter_price > spring_price, 'Winter should be expensive');
    }

    #[test]
    #[available_gas(30000000)]
    #[should_panic(expected: ('Too soon for season change', ))]
    fn test_cannot_advance_season_early() {
        let (world, seasonal_system, init_system) = setup_world();
        
        init_system.initialize_game();
        
        starknet::testing::set_block_timestamp(starknet::get_block_timestamp() + 86400);
        
        seasonal_system.advance_season();
    }

    #[test]
    #[available_gas(30000000)]
    fn test_seasonal_bonuses() {
        let (world, seasonal_system, init_system) = setup_world();
        
        init_system.initialize_game();
        
        let spring_bonus = seasonal_system.get_seasonal_bonus();
        assert(spring_bonus == 10, 'Wrong spring bonus');
        
        starknet::testing::set_block_timestamp(starknet::get_block_timestamp() + (90 * 86400));
        seasonal_system.advance_season();
        seasonal_system.advance_season();
        seasonal_system.advance_season();
        
        let winter_bonus = seasonal_system.get_seasonal_bonus();
        assert(winter_bonus == 0, 'Winter should have no bonus');
    }
}