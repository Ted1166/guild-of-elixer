use guild_of_elixer::models::ingredient::{
    Ingredient, IngredientTrait, IngredientType, Rarity, SeasonalAvailability, IngredientMarket, IngredientMarketTrait
};
use guild_of_elixer::models::recipe::{Recipe, RecipeTrait, RecipeType, Difficulty, RecipeIngredient, RecipeIngredientTrait, DiscoveryMethod};
use guild_of_elixer::models::game_state::{GameState, GameStateTrait, GameConfig, GameConfigTrait, IDCounter, IDCounterTrait, Season};
use guild_of_elixer::models::guild::{Guild, GuildTrait};

#[starknet::interface]
trait IInitSystem<T> {
    fn initialize_game(ref self: T);
}

#[dojo::contract]
mod init_system {
    use super::{IInitSystem, Ingredient, IngredientTrait, IngredientType, Rarity, SeasonalAvailability};
    use super::{IngredientMarket, IngredientMarketTrait, Recipe, RecipeTrait, RecipeType, Difficulty};
    use super::{RecipeIngredient, RecipeIngredientTrait, DiscoveryMethod, GameState, GameStateTrait};
    use super::{GameConfig, GameConfigTrait, IDCounter, IDCounterTrait, Season, Guild, GuildTrait};
    use starknet::get_block_timestamp;
    use dojo::model::ModelStorage;
    use starknet::event::EventEmitter;

    #[event]
    #[derive(Drop, starknet::Event)]
    pub enum Event {
        GameInitialized: GameInitialized,
    }

    #[derive(Drop, starknet::Event)]
    pub struct GameInitialized {
        pub timestamp: u64,
    }

    #[abi(embed_v0)]
    impl InitSystemImpl of IInitSystem<ContractState> {
        fn initialize_game(ref self: ContractState) {
            let mut world = self.world_default();
            let timestamp = get_block_timestamp();
            
            let game_state = GameStateTrait::new(1, timestamp);
            let game_config = GameConfigTrait::default();
            let guild = GuildTrait::new(1, 'Alchemists Guild', timestamp);
            
            let potion_counter = IDCounterTrait::new('potion');
            let order_counter = IDCounterTrait::new('customer_order');
            let brewing_counter = IDCounterTrait::new('brewing_process');
            let apprentice_counter = IDCounterTrait::new('apprentice');
            let task_counter = IDCounterTrait::new('apprentice_task');
            let experiment_counter = IDCounterTrait::new('experiment');
            let listing_counter = IDCounterTrait::new('market_listing');
            let transaction_counter = IDCounterTrait::new('market_transaction');
            
            world.write_model(@game_state);
            world.write_model(@game_config);
            world.write_model(@guild);
            world.write_model(@potion_counter);
            world.write_model(@order_counter);
            world.write_model(@brewing_counter);
            world.write_model(@apprentice_counter);
            world.write_model(@task_counter);
            world.write_model(@experiment_counter);
            world.write_model(@listing_counter);
            world.write_model(@transaction_counter);
            
            self._init_ingredients(timestamp);
            self._init_recipes();
            
            self.emit(Event::GameInitialized(
                GameInitialized { timestamp }
            ));
        }
    }

    #[generate_trait]
    impl InternalImpl of InternalTrait {
        fn world_default(self: @ContractState) -> dojo::world::WorldStorage {
            self.world(@"guild_of_elixer")
        }

        fn _init_ingredients(ref self: ContractState, timestamp: u64) {
            let mut world = self.world_default();
            
            // Tier 1: Common Herbs (Always Available)
            let ing1 = IngredientTrait::new(
                1, 'healing_herb', IngredientType::Herb, Rarity::Common,
                5, 60, 10, 5, 10, 80
            );
            let market1 = IngredientMarketTrait::new(1, 100, timestamp);
            
            let ing2 = IngredientTrait::new(
                2, 'mint_leaf', IngredientType::Herb, Rarity::Common,
                4, 40, 5, 0, 15, 90
            );
            let market2 = IngredientMarketTrait::new(2, 120, timestamp);
            
            let ing3 = IngredientTrait::new(
                3, 'wild_mushroom', IngredientType::Herb, Rarity::Common,
                6, 30, 15, 20, 25, 70
            );
            let market3 = IngredientMarketTrait::new(3, 80, timestamp);
            
            // Tier 2: Uncommon Minerals
            let ing4 = IngredientTrait::new(
                4, 'silver_dust', IngredientType::Mineral, Rarity::Uncommon,
                15, 20, 30, 10, 40, 75
            );
            let market4 = IngredientMarketTrait::new(4, 50, timestamp);
            
            let ing5 = IngredientTrait::new(
                5, 'crystal_shard', IngredientType::Mineral, Rarity::Uncommon,
                20, 10, 5, 5, 60, 85
            );
            let market5 = IngredientMarketTrait::new(5, 40, timestamp);
            
            // Tier 3: Rare Monster Parts
            let ing6 = IngredientTrait::new(
                6, 'dragon_scale', IngredientType::MonsterPart, Rarity::Rare,
                50, 15, 60, 30, 50, 60
            );
            let market6 = IngredientMarketTrait::new(6, 20, timestamp);
            
            let ing7 = IngredientTrait::new(
                7, 'phoenix_feather', IngredientType::MonsterPart, Rarity::Rare,
                60, 70, 50, 5, 45, 65
            );
            let market7 = IngredientMarketTrait::new(7, 15, timestamp);
            
            // Tier 4: Epic Essences
            let ing8 = IngredientTrait::new(
                8, 'moon_essence', IngredientType::Essence, Rarity::Epic,
                100, 5, 10, 10, 80, 70
            );
            let market8 = IngredientMarketTrait::new(8, 10, timestamp);
            
            let ing9 = IngredientTrait::new(
                9, 'void_shard', IngredientType::Essence, Rarity::Epic,
                120, 10, 70, 60, 75, 50
            );
            let market9 = IngredientMarketTrait::new(9, 8, timestamp);
            
            // Tier 5: Legendary Catalyst
            let ing10 = IngredientTrait::new(
                10, 'philosophers_stone', IngredientType::Catalyst, Rarity::Legendary,
                500, 50, 20, 10, 90, 95
            );
            let market10 = IngredientMarketTrait::new(10, 3, timestamp);
            
            world.write_model(@ing1);
            world.write_model(@ing2);
            world.write_model(@ing3);
            world.write_model(@ing4);
            world.write_model(@ing5);
            world.write_model(@ing6);
            world.write_model(@ing7);
            world.write_model(@ing8);
            world.write_model(@ing9);
            world.write_model(@ing10);
            world.write_model(@market1);
            world.write_model(@market2);
            world.write_model(@market3);
            world.write_model(@market4);
            world.write_model(@market5);
            world.write_model(@market6);
            world.write_model(@market7);
            world.write_model(@market8);
            world.write_model(@market9);
            world.write_model(@market10);
        }

        fn _init_recipes(ref self: ContractState) {
            let mut world = self.world_default();
            
            let mut recipe1 = RecipeTrait::new(
                1, 'healing_potion', RecipeType::Healing, Difficulty::Novice, 1, 1800
            );
            recipe1.discovery_method = DiscoveryMethod::StartingKnowledge;
            
            let r1_ing1 = RecipeIngredientTrait::new(1, 0, 1, 2, false); 
            let r1_ing2 = RecipeIngredientTrait::new(1, 1, 2, 1, false); 
            
            let mut recipe2 = RecipeTrait::new(
                2, 'energy_tonic', RecipeType::Utility, Difficulty::Novice, 1, 1800
            );
            recipe2.discovery_method = DiscoveryMethod::StartingKnowledge;
            
            let r2_ing1 = RecipeIngredientTrait::new(2, 0, 2, 2, false); 
            let r2_ing2 = RecipeIngredientTrait::new(2, 1, 3, 1, false); 
            
            let mut recipe3 = RecipeTrait::new(
                3, 'strength_brew', RecipeType::Strength, Difficulty::Apprentice, 2, 3600
            );
            recipe3.discovery_method = DiscoveryMethod::Purchased;
            
            let r3_ing1 = RecipeIngredientTrait::new(3, 0, 3, 1, false); 
            let r3_ing2 = RecipeIngredientTrait::new(3, 1, 4, 2, false); 
            
            let mut recipe4 = RecipeTrait::new(
                4, 'focus_serum', RecipeType::Intelligence, Difficulty::Journeyman, 3, 5400
            );
            recipe4.discovery_method = DiscoveryMethod::Purchased;
            
            let r4_ing1 = RecipeIngredientTrait::new(4, 0, 2, 1, false); 
            let r4_ing2 = RecipeIngredientTrait::new(4, 1, 5, 1, false); 
            let r4_ing3 = RecipeIngredientTrait::new(4, 2, 8, 1, false); 
            
            let mut recipe5 = RecipeTrait::new(
                5, 'legendary_elixir', RecipeType::Legendary, Difficulty::Master, 5, 10800
            );
            recipe5.discovery_method = DiscoveryMethod::GuildReward;
            
            let r5_ing1 = RecipeIngredientTrait::new(5, 0, 7, 1, false); 
            let r5_ing2 = RecipeIngredientTrait::new(5, 1, 8, 1, false); 
            let r5_ing3 = RecipeIngredientTrait::new(5, 2, 10, 1, false); 
            
            world.write_model(@recipe1);
            world.write_model(@recipe2);
            world.write_model(@recipe3);
            world.write_model(@recipe4);
            world.write_model(@recipe5);
            world.write_model(@r1_ing1);
            world.write_model(@r1_ing2);
            world.write_model(@r2_ing1);
            world.write_model(@r2_ing2);
            world.write_model(@r3_ing1);
            world.write_model(@r3_ing2);
            world.write_model(@r4_ing1);
            world.write_model(@r4_ing2);
            world.write_model(@r4_ing3);
            world.write_model(@r5_ing1);
            world.write_model(@r5_ing2);
            world.write_model(@r5_ing3);
        }
    }
}