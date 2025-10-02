use starknet::ContractAddress;
use dojo::world::{IWorldDispatcher, IWorldDispatcherTrait};
use potion_masters_guild::models::ingredient::{
    Ingredient, IngredientTrait, IngredientMarket, IngredientMarketTrait, Season
};
use potion_masters_guild::models::player::{Player, PlayerTrait, PlayerInventory};
use potion_masters_guild::models::game_state::GameState;

#[dojo::interface]
trait IIngredientSystem {
    fn buy_ingredient(
        ref world: IWorldDispatcher,
        ingredient_id: u32,
        quantity: u32
    );
    
    fn sell_ingredient(
        ref world: IWorldDispatcher,
        ingredient_id: u32,
        quantity: u32
    );
    
    fn restock_market(ref world: IWorldDispatcher, ingredient_id: u32);
    
    fn get_market_price(
        world: @IWorldDispatcher,
        ingredient_id: u32
    ) -> u64;
}

#[dojo::contract]
mod ingredient_system {
    use super::{IIngredientSystem, Ingredient, IngredientTrait, IngredientMarket};
    use super::{IngredientMarketTrait, Season, Player, PlayerTrait, PlayerInventory, GameState};
    use starknet::{ContractAddress, get_caller_address, get_block_timestamp};

    #[abi(embed_v0)]
    impl IngredientSystemImpl of IIngredientSystem<ContractState> {
        fn buy_ingredient(
            ref world: IWorldDispatcher,
            ingredient_id: u32,
            quantity: u32
        ) {
            let player_id = get_caller_address();
            let timestamp = get_block_timestamp();
            
            let mut player = get!(world, player_id, (Player));
            let ingredient = get!(world, ingredient_id, (Ingredient));
            let mut market = get!(world, ingredient_id, (IngredientMarket));
            let game_state = get!(world, 1, (GameState));
            
            assert(market.can_purchase(quantity), 'Insufficient stock');
            assert(
                ingredient.is_available_in_season(game_state.current_season),
                'Not in season'
            );
            
            let unit_price = ingredient.get_market_price(market.price_modifier);
            let total_cost = unit_price * quantity.into();
            
            assert(player.spend_gold(total_cost), 'Insufficient gold');
            
            let mut inventory = get!(world, (player_id, ingredient_id), (PlayerInventory));
            inventory.add(quantity);
            
            market.purchase(quantity);
            
            set!(world, (player, inventory, market));
            
            emit!(world, IngredientPurchased {
                player_id,
                ingredient_id,
                quantity,
                total_cost,
            });
        }

        fn sell_ingredient(
            ref world: IWorldDispatcher,
            ingredient_id: u32,
            quantity: u32
        ) {
            let player_id = get_caller_address();
            
            let mut player = get!(world, player_id, (Player));
            let ingredient = get!(world, ingredient_id, (Ingredient));
            let mut inventory = get!(world, (player_id, ingredient_id), (PlayerInventory));
            let market = get!(world, ingredient_id, (IngredientMarket));
            
            assert(inventory.has_quantity(quantity), 'Insufficient quantity');
            
            let unit_price = ingredient.get_market_price(market.price_modifier);
            let sell_price = (unit_price * 70) / 100;
            let total_revenue = sell_price * quantity.into();
            
            inventory.remove(quantity);
            player.add_gold(total_revenue);
            
            set!(world, (player, inventory));
            
            emit!(world, IngredientSold {
                player_id,
                ingredient_id,
                quantity,
                total_revenue,
            });
        }

        fn restock_market(ref world: IWorldDispatcher, ingredient_id: u32) {
            let timestamp = get_block_timestamp();
            let mut market = get!(world, ingredient_id, (IngredientMarket));
            
            assert(market.needs_restock(timestamp), 'Not ready for restock');
            
            let restock_amount = (market.max_stock * 80) / 100;
            market.restock(restock_amount);
            market.last_restock = timestamp;
            
            if market.price_modifier > 100 {
                market.price_modifier -= 5;
            } else if market.price_modifier < 100 {
                market.price_modifier += 5;
            }
            
            set!(world, (market));
            
            emit!(world, MarketRestocked {
                ingredient_id,
                new_stock: market.current_stock,
                timestamp,
            });
        }

        fn get_market_price(world: @IWorldDispatcher, ingredient_id: u32) -> u64 {
            let ingredient = get!(world, ingredient_id, (Ingredient));
            let market = get!(world, ingredient_id, (IngredientMarket));
            ingredient.get_market_price(market.price_modifier)
        }
    }

    #[event]
    #[derive(Drop, starknet::Event)]
    enum Event {
        IngredientPurchased: IngredientPurchased,
        IngredientSold: IngredientSold,
        MarketRestocked: MarketRestocked,
    }

    #[derive(Drop, starknet::Event)]
    struct IngredientPurchased {
        player_id: ContractAddress,
        ingredient_id: u32,
        quantity: u32,
        total_cost: u64,
    }

    #[derive(Drop, starknet::Event)]
    struct IngredientSold {
        player_id: ContractAddress,
        ingredient_id: u32,
        quantity: u32,
        total_revenue: u64,
    }

    #[derive(Drop, starknet::Event)]
    struct MarketRestocked {
        ingredient_id: u32,
        new_stock: u32,
        timestamp: u64,
    }
}