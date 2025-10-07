use starknet::ContractAddress;
use dojo::world::{IWorldDispatcher, IWorldDispatcherTrait};
use guild_of_elixer::models::game_state::{GameState, GameStateTrait, Season};
use guild_of_elixer::models::ingredient::{Ingredient, IngredientMarket};
use guild_of_elixer::models::customer_order::{CustomerOrder, CustomerType, OrderPriority};

#[dojo::interface]
trait ISeasonalSystem {
    fn advance_season(ref world: IWorldDispatcher);
    fn get_current_season(world: @IWorldDispatcher) -> Season;
    fn get_seasonal_bonus(world: @IWorldDispatcher) -> u8;
}

#[dojo::contract]
mod seasonal_system {
    use super::IWorldDispatcher;
use dojo::world::world::ContractState;
use super::{ISeasonalSystem, GameState, GameStateTrait, Season};
    use super::{Ingredient, IngredientMarket, CustomerOrder, CustomerType, OrderPriority};
    use starknet::get_block_timestamp;

    #[abi(embed_v0)]
    impl SeasonalSystemImpl of ISeasonalSystem<ContractState> {
        fn advance_season(ref world: IWorldDispatcher) {
            let mut game_state = get!(world, 1, (GameState));
            let timestamp = get_block_timestamp();
            
            assert(game_state.should_change_season(timestamp), 'Too soon for season change');
            
            let old_season = game_state.current_season;
            game_state.advance_season(timestamp);
            
            self._adjust_seasonal_markets(ref world, game_state.current_season);
            
            set!(world, (game_state));
            
            emit!(world, SeasonChanged {
                old_season,
                new_season: game_state.current_season,
                timestamp,
            });
        }

        fn get_current_season(world: @IWorldDispatcher) -> Season {
            let game_state = get!(world, 1, (GameState));
            game_state.current_season
        }

        fn get_seasonal_bonus(world: @IWorldDispatcher) -> u8 {
            let game_state = get!(world, 1, (GameState));
            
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
        fn _adjust_seasonal_markets(
            ref self: ContractState,
            ref world: IWorldDispatcher,
            season: Season
        ) {
            match season {
                Season::Spring => {
                    self._adjust_ingredient_market(ref world, 1, 150, 90);
                    self._adjust_ingredient_market(ref world, 2, 150, 90);
                    self._adjust_ingredient_market(ref world, 3, 150, 95);
                },
                Season::Summer => {
                    self._adjust_ingredient_market(ref world, 1, 120, 100);
                    self._adjust_ingredient_market(ref world, 2, 120, 100);
                    self._adjust_ingredient_market(ref world, 4, 80, 100);
                },
                Season::Autumn => {
                    self._adjust_ingredient_market(ref world, 4, 80, 85);
                    self._adjust_ingredient_market(ref world, 5, 60, 85);
                },
                Season::Winter => {
                    self._adjust_ingredient_market(ref world, 1, 80, 120);
                    self._adjust_ingredient_market(ref world, 2, 80, 120);
                    self._adjust_ingredient_market(ref world, 3, 60, 125);
                },
            }
        }

        fn _adjust_ingredient_market(
            ref self: ContractState,
            ref world: IWorldDispatcher,
            ingredient_id: u32,
            stock_percent: u32,
            price_modifier: u8
        ) {
            let mut market = get!(world, ingredient_id, (IngredientMarket));
            
            let new_stock = (market.max_stock * stock_percent) / 100;
            market.current_stock = new_stock;
            
            market.price_modifier = price_modifier;
            
            set!(world, (market));
        }
    }

    #[event]
    #[derive(Drop, starknet::Event)]
    enum Event {
        SeasonChanged: SeasonChanged,
    }

    #[derive(Drop, starknet::Event)]
    struct SeasonChanged {
        old_season: Season,
        new_season: Season,
        timestamp: u64,
    }
}