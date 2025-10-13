use starknet::ContractAddress;
use guild_of_elixer::models::game_state::{GameState, GameStateTrait, Season};
use guild_of_elixer::models::ingredient::{Ingredient, IngredientMarket};
use guild_of_elixer::models::customer_order::{CustomerOrder, CustomerType, OrderPriority};

#[starknet::interface]
trait ISeasonalSystem<T> {
    fn advance_season(ref self: T);
    fn get_current_season(self: @T) -> Season;
    fn get_seasonal_bonus(self: @T) -> u8;
}

#[dojo::contract]
mod seasonal_system {
    use super::{ISeasonalSystem, GameState, GameStateTrait, Season};
    use super::{Ingredient, IngredientMarket, CustomerOrder, CustomerType, OrderPriority};
    use starknet::get_block_timestamp;
    use dojo::model::ModelStorage;
    use starknet::event::EventEmitter;

    #[event]
    #[derive(Drop, starknet::Event)]
    pub enum Event {
        SeasonChanged: SeasonChanged,
    }

    #[derive(Drop, starknet::Event)]
    pub struct SeasonChanged {
        pub old_season: Season,
        pub new_season: Season,
        pub timestamp: u64,
    }

    #[abi(embed_v0)]
    impl SeasonalSystemImpl of ISeasonalSystem<ContractState> {
        fn advance_season(ref self: ContractState) {
            let mut world = self.world_default();
            
            let mut game_state: GameState = world.read_model(1);
            let timestamp = get_block_timestamp();
            
            assert!(game_state.should_change_season(timestamp), "Too soon for season change");
            
            let old_season = game_state.current_season;
            GameStateTrait::advance_season(ref game_state,timestamp);
            
            self._adjust_seasonal_markets(game_state.current_season);
            
            world.write_model(@game_state);
            
            self.emit(Event::SeasonChanged(
                SeasonChanged {
                    old_season,
                    new_season: game_state.current_season,
                    timestamp,
                }
            ));
        }

        fn get_current_season(self: @ContractState) -> Season {
            let world = self.world_default();
            let game_state: GameState = world.read_model(1);
            game_state.current_season
        }

        fn get_seasonal_bonus(self: @ContractState) -> u8 {
            let world = self.world_default();
            let game_state: GameState = world.read_model(1);
            
            match game_state.current_season {
                Season::Spring => 10,  
                Season::Summer => 5,   
                Season::Autumn => 15,  
                Season::Winter => 0,   
            }
        }
    }

    #[generate_trait]
    impl InternalImpl of InternalTrait {
        fn world_default(self: @ContractState) -> dojo::world::WorldStorage {
            self.world(@"guild_of_elixer")
        }

        fn _adjust_seasonal_markets(
            ref self: ContractState,
            season: Season
        ) {
            match season {
                Season::Spring => {
                    self._adjust_ingredient_market(1, 150, 90);
                    self._adjust_ingredient_market(2, 150, 90);
                    self._adjust_ingredient_market(3, 150, 95);
                },
                Season::Summer => {
                    self._adjust_ingredient_market(1, 120, 100);
                    self._adjust_ingredient_market(2, 120, 100);
                    self._adjust_ingredient_market(4, 80, 100);
                },
                Season::Autumn => {
                    self._adjust_ingredient_market(4, 80, 85);
                    self._adjust_ingredient_market(5, 60, 85);
                },
                Season::Winter => {
                    self._adjust_ingredient_market(1, 80, 120);
                    self._adjust_ingredient_market(2, 80, 120);
                    self._adjust_ingredient_market(3, 60, 125);
                },
            }
        }

        fn _adjust_ingredient_market(
            ref self: ContractState,
            ingredient_id: u32,
            stock_percent: u32,
            price_modifier: u8
        ) {
            let mut world = self.world_default();
            let mut market: IngredientMarket = world.read_model(ingredient_id);
            
            let new_stock = (market.max_stock * stock_percent) / 100;
            market.current_stock = new_stock;
            market.price_modifier = price_modifier;
            
            world.write_model(@market);
        }
    }
}