#[cfg(test)]
mod order_tests {
    use starknet::ContractAddress;
    use dojo::world::{IWorldDispatcher, IWorldDispatcherTrait};
    use dojo::utils::test::{spawn_test_world, deploy_contract};
    
    use potion_masters_guild::models::player::{Player, player};
    use potion_masters_guild::models::customer_order::{CustomerOrder, customer_order, OrderPool, order_pool};
    use potion_masters_guild::models::potion::{Potion, potion};
    use potion_masters_guild::models::game_state::{IDCounter, i_d_counter};
    
    use potion_masters_guild::systems::player_system::{player_system, IPlayerSystemDispatcher, IPlayerSystemDispatcherTrait};
    use potion_masters_guild::systems::order_system::{order_system, IOrderSystemDispatcher, IOrderSystemDispatcherTrait};
    use potion_masters_guild::systems::init_system::{init_system, IInitSystemDispatcher, IInitSystemDispatcherTrait};

    fn setup_world() -> (IWorldDispatcher, IPlayerSystemDispatcher, IOrderSystemDispatcher, IInitSystemDispatcher, ContractAddress) {
        let mut models = array![
            player::TEST_CLASS_HASH,
            customer_order::TEST_CLASS_HASH,
            order_pool::TEST_CLASS_HASH,
            potion::TEST_CLASS_HASH,
            i_d_counter::TEST_CLASS_HASH,
        ];
        
        let world = spawn_test_world("potion_masters_guild", models);
        
        let player_system_address = world.deploy_contract(
            'salt1',
            player_system::TEST_CLASS_HASH.try_into().unwrap(),
            array![].span()
        );
        
        let order_system_address = world.deploy_contract(
            'salt2',
            order_system::TEST_CLASS_HASH.try_into().unwrap(),
            array![].span()
        );
        
        let init_system_address = world.deploy_contract(
            'salt3',
            init_system::TEST_CLASS_HASH.try_into().unwrap(),
            array![].span()
        );
        
        let player_system = IPlayerSystemDispatcher { contract_address: player_system_address };
        let order_system = IOrderSystemDispatcher { contract_address: order_system_address };
        let init_system = IInitSystemDispatcher { contract_address: init_system_address };
        
        (world, player_system, order_system, init_system, player_system_address)
    }

    #[test]
    #[available_gas(30000000)]
    fn test_order_generation() {
        let (world, player_system, order_system, init_system, _) = setup_world();
        
        init_system.initialize_game();
        
        order_system.generate_daily_orders();
        
        let current_day = starknet::get_block_timestamp() / 86400;
        let pool = get!(world, current_day, (OrderPool));
        
        assert(pool.total_orders_generated >= 5, 'Not enough orders generated');
        assert(pool.total_orders_generated <= 8, 'Too many orders generated');
    }

    #[test]
    #[available_gas(30000000)]
    fn test_claim_order() {
        let (world, player_system, order_system, init_system, player_address) = setup_world();
        
        init_system.initialize_game();
        player_system.create_player('TestAlchemist');
        
        order_system.generate_daily_orders();
        
        let available = order_system.get_available_orders(player_address);
        assert(available.len() > 0, 'No available orders');
        
        let order_id = *available.at(0);
        order_system.claim_order(order_id);
        
        let order = get!(world, order_id, (CustomerOrder));
        assert(order.claimed_by == Option::Some(player_address), 'Order not claimed');
    }

    #[test]
    #[available_gas(30000000)]
    #[should_panic(expected: ('Insufficient reputation', ))]
    fn test_claim_high_tier_order_without_reputation() {
        let (world, player_system, order_system, init_system, player_address) = setup_world();
        
        init_system.initialize_game();
        player_system.create_player('Novice');
        
        use potion_masters_guild::models::customer_order::{CustomerOrderTrait, CustomerType, OrderPriority};
        
        let high_tier_order = CustomerOrderTrait::new(
            999,
            CustomerType::Duke,
            'Duke Edmund',
            'rare_antidote',
            4,
            80,
            300,
            12,
            starknet::get_block_timestamp(),
            24,
            OrderPriority::Urgent
        );
        set!(world, (high_tier_order));
        
        order_system.claim_order(999);
    }
}