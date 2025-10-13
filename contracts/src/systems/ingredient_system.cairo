use starknet::ContractAddress;
use guild_of_elixer::models::ingredient::{
    Ingredient, IngredientTrait, IngredientMarket, IngredientMarketTrait,
};
use guild_of_elixer::models::player::{Player, PlayerTrait, PlayerInventory, PlayerInventoryTrait};
use guild_of_elixer::models::game_state::{GameState, Season};

#[starknet::interface]
trait IIngredientSystem<T> {
    fn buy_ingredient(ref self: T, ingredient_id: u32, quantity: u32);
    fn sell_ingredient(ref self: T, ingredient_id: u32, quantity: u32);
    fn restock_market(ref self: T, ingredient_id: u32);
    fn get_market_price(self: @T, ingredient_id: u32) -> u64;
}

#[dojo::contract]
mod ingredient_system {
    use super::{IIngredientSystem, Ingredient, IngredientTrait, IngredientMarket};
    use super::{IngredientMarketTrait, Player,  PlayerTrait, PlayerInventory, PlayerInventoryTrait, GameState, Season};
    use starknet::{ContractAddress, get_caller_address, get_block_timestamp};
    use dojo::model::ModelStorage;
    use starknet::event::EventEmitter;

    #[event]
    #[derive(Drop, starknet::Event)]
    pub enum Event {
        IngredientPurchased: IngredientPurchased,
        IngredientSold: IngredientSold,
        MarketRestocked: MarketRestocked,
    }

    #[derive(Drop, starknet::Event)]
    pub struct IngredientPurchased {
        #[key]
        pub player_id: ContractAddress,
        pub ingredient_id: u32,
        pub quantity: u32,
        pub total_cost: u64,
    }

    #[derive(Drop, starknet::Event)]
    pub struct IngredientSold {
        #[key]
        pub player_id: ContractAddress,
        pub ingredient_id: u32,
        pub quantity: u32,
        pub total_revenue: u64,
    }

    #[derive(Drop, starknet::Event)]
    pub struct MarketRestocked {
        #[key]
        pub ingredient_id: u32,
        pub new_stock: u32,
        pub timestamp: u64,
    }

    #[abi(embed_v0)]
    impl IngredientSystemImpl of IIngredientSystem<ContractState> {
        fn buy_ingredient(
            ref self: ContractState,
            ingredient_id: u32,
            quantity: u32
        ) {
            let mut world = self.world_default();
            let player_id = get_caller_address();
            let _timestamp = get_block_timestamp();
            
            let mut player: Player = world.read_model(player_id);
            let ingredient: Ingredient = world.read_model(ingredient_id);
            let mut market: IngredientMarket = world.read_model(ingredient_id);
            let game_state: GameState = world.read_model(1);
            
            assert!(market.can_purchase(quantity), "Insufficient stock");
            assert!(
                ingredient.is_available_in_season(game_state.current_season),
                "Not in season"
            );
            
            let unit_price = IngredientTrait::get_market_price(ingredient, market.price_modifier);
            let total_cost = unit_price * quantity.into();
            
            assert!(player.spend_gold(total_cost), "Insufficient gold");
            
            let mut inventory: PlayerInventory = world.read_model((player_id, ingredient_id));
            PlayerInventoryTrait::add(ref inventory, quantity);
            
            market.purchase(quantity);
            
            world.write_model(@player);
            world.write_model(@inventory);
            world.write_model(@market);
            
            self.emit(Event::IngredientPurchased(
                IngredientPurchased {
                    player_id,
                    ingredient_id,
                    quantity,
                    total_cost,
                }
            ));
        }

        fn sell_ingredient(
            ref self: ContractState,
            ingredient_id: u32,
            quantity: u32
        ) {
            let mut world = self.world_default();
            let player_id = get_caller_address();
            
            let mut player: Player = world.read_model(player_id);
            let ingredient: Ingredient = world.read_model(ingredient_id);
            let mut inventory: PlayerInventory = world.read_model((player_id, ingredient_id));
            let market: IngredientMarket = world.read_model(ingredient_id);
            
            assert!(PlayerInventoryTrait::has_quantity(inventory, quantity), "Insufficient quantity");
            
            let unit_price = IngredientTrait::get_market_price(ingredient, market.price_modifier);
            let sell_price = (unit_price * 70) / 100;
            let total_revenue = sell_price * quantity.into();
            
            PlayerInventoryTrait::remove(ref inventory, quantity);
            player.add_gold(total_revenue);
            
            world.write_model(@player);
            world.write_model(@inventory);
            
            self.emit(Event::IngredientSold(
                IngredientSold {
                    player_id,
                    ingredient_id,
                    quantity,
                    total_revenue,
                }
            ));
        }

        fn restock_market(ref self: ContractState, ingredient_id: u32) {
            let mut world = self.world_default();
            let timestamp = get_block_timestamp();
            let mut market: IngredientMarket = world.read_model(ingredient_id);
            
            assert!(market.needs_restock(timestamp), "Not ready for restock");
            
            let restock_amount = (market.max_stock * 80) / 100;
            market.restock(restock_amount);
            market.last_restock = timestamp;
            
            if market.price_modifier > 100 {
                market.price_modifier -= 5;
            } else if market.price_modifier < 100 {
                market.price_modifier += 5;
            }
            
            world.write_model(@market);
            
            self.emit(Event::MarketRestocked(
                MarketRestocked {
                    ingredient_id,
                    new_stock: market.current_stock,
                    timestamp,
                }
            ));
        }

        fn get_market_price(self: @ContractState, ingredient_id: u32) -> u64 {
            let world = self.world_default();
            let ingredient: Ingredient = world.read_model(ingredient_id);
            let market: IngredientMarket = world.read_model(ingredient_id);
            IngredientTrait::get_market_price(ingredient, market.price_modifier)
        }
    }

    #[generate_trait]
    impl InternalImpl of InternalTrait {
        fn world_default(self: @ContractState) -> dojo::world::WorldStorage {
            self.world(@"guild_of_elixer")
        }
    }
}