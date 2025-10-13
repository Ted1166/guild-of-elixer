use starknet::ContractAddress;
use guild_of_elixer::models::recipe::{
    Recipe, RecipeTrait, RecipeType, Difficulty, ExperimentAttempt, ExperimentAttemptTrait, 
    ExperimentResult, PlayerRecipe, PlayerRecipeTrait
};
use guild_of_elixer::models::player::{Player, PlayerTrait, PlayerInventory, PlayerInventoryTrait, Specialization};
use guild_of_elixer::models::ingredient::{Ingredient, IngredientTrait};
use guild_of_elixer::models::laboratory::{Laboratory, LaboratoryTrait};
use guild_of_elixer::models::game_state::{IDCounter, IDCounterTrait};

#[starknet::interface]
trait IExperimentSystem<T> {
    fn experiment_brew(
        ref self: T,
        ingredient_1: u32,
        ingredient_2: u32,
        ingredient_3: u32
    ) -> ExperimentResult;
}

#[dojo::contract]
mod experiment_system {
    use super::{IExperimentSystem, Recipe, RecipeTrait, RecipeType, Difficulty};
    use super::{ExperimentAttempt, ExperimentAttemptTrait, ExperimentResult};
    use super::{PlayerRecipe, PlayerRecipeTrait, Player, PlayerTrait, PlayerInventory, PlayerInventoryTrait, Specialization};
    use super::{Ingredient, IngredientTrait, Laboratory, LaboratoryTrait, IDCounter, IDCounterTrait};
    use starknet::{ContractAddress, get_caller_address, get_block_timestamp};
    use guild_of_elixer::utils::random::get_pseudo_random;
    use dojo::model::ModelStorage;
    use starknet::event::EventEmitter;

    #[event]
    #[derive(Drop, starknet::Event)]
    pub enum Event {
        ExperimentConducted: ExperimentConducted,
    }

    #[derive(Drop, starknet::Event)]
    pub struct ExperimentConducted {
        #[key]
        pub player_id: ContractAddress,
        pub attempt_id: u64,
        pub ingredients: Array<u32>,
        pub result: ExperimentResult,
        pub timestamp: u64,
    }

    #[abi(embed_v0)]
    impl ExperimentSystemImpl of IExperimentSystem<ContractState> {
        fn experiment_brew(
            ref self: ContractState,
            ingredient_1: u32,
            ingredient_2: u32,
            ingredient_3: u32
        ) -> ExperimentResult {
            let mut world = self.world_default();
            let player_id = get_caller_address();
            let timestamp = get_block_timestamp();
            
            let mut player: Player = world.read_model(player_id);
            let lab: Laboratory = world.read_model(player_id);
            
            let ing1: Ingredient = world.read_model(ingredient_1);
            let ing2: Ingredient = world.read_model(ingredient_2);
            let ing3: Ingredient = world.read_model(ingredient_3);
            
            assert!(ingredient_1 != ingredient_2 && ingredient_2 != ingredient_3, "Duplicate ingredients");
            
            self._consume_experiment_ingredients(
                player_id,
                ingredient_1,
                ingredient_2,
                ingredient_3
            );
            
            let experiment_cost = 20;
            assert!(player.spend_gold(experiment_cost), "Insufficient gold");
            
            let base_chance = 25; 
            let lab_bonus = lab.lab_level * 3;
            let specialization_bonus = if player.specialization == Option::Some(Specialization::Experimental) {
                25
            } else {
                0
            };
            
            let safety_factor = lab.get_explosion_protection();
            
            let success_chance = base_chance + lab_bonus + specialization_bonus;
            
            let is_dangerous = ing1.conflicts_with(ing2) 
                || ing2.conflicts_with(ing3) 
                || ing1.conflicts_with(ing3);
            
            let player_felt: felt252 = player_id.into();
            let random_val = get_pseudo_random(timestamp.into(), player_felt.into());
            let roll = (random_val % 100).try_into().unwrap();
            
            let result = if is_dangerous && roll > safety_factor {
                let damage = 50;
                player.spend_gold(damage); 
                ExperimentResult::Explosion
            } else if roll < success_chance {
                let recipe_id = self._create_discovered_recipe(
                    ingredient_1,
                    ingredient_2,
                    ingredient_3,
                    timestamp
                );
                
                let player_recipe = PlayerRecipeTrait::new(player_id, recipe_id, timestamp);
                world.write_model(@player_recipe);
                
                player.record_experiment(true);
                
                ExperimentResult::Success
            } else if roll < success_chance + 20 {
                player.record_experiment(false);
                ExperimentResult::PartialSuccess
            } else {
                player.record_experiment(false);
                ExperimentResult::Failure
            };
            
            let mut attempt_counter: IDCounter = world.read_model('experiment');
            let attempt_id = IDCounterTrait::next(ref attempt_counter);
            
            let attempt = ExperimentAttemptTrait::new(
                player_id,
                attempt_id,
                ingredient_1,
                ingredient_2,
                ingredient_3,
                timestamp,
                result
            );
            
            world.write_model(@player);
            world.write_model(@attempt);
            world.write_model(@attempt_counter);
            
            self.emit(Event::ExperimentConducted(
                ExperimentConducted {
                    player_id,
                    attempt_id,
                    ingredients: array![ingredient_1, ingredient_2, ingredient_3],
                    result,
                    timestamp,
                }
            ));
            
            result
        }
    }

    #[generate_trait]
    impl InternalImpl of InternalTrait {
        fn world_default(self: @ContractState) -> dojo::world::WorldStorage {
            self.world(@"guild_of_elixer")
        }

        fn _consume_experiment_ingredients(
            ref self: ContractState,
            player_id: ContractAddress,
            ing1: u32,
            ing2: u32,
            ing3: u32
        ) {
            let mut world = self.world_default();
            let ingredients = array![ing1, ing2, ing3];
            let mut i = 0;
            
            while i < ingredients.len() {
                let ing_id = *ingredients.at(i);
                
                let mut inventory: PlayerInventory = world.read_model((player_id, ing_id));
                
                assert!(PlayerInventoryTrait::has_quantity(inventory, 1), "Insufficient ingredients");
                
                PlayerInventoryTrait::remove(ref inventory, 1);
                
                world.write_model(@inventory);
                
                i += 1;
            };
        }

        fn _create_discovered_recipe(
            ref self: ContractState,
            ing1: u32,
            ing2: u32,
            ing3: u32,
            timestamp: u64
        ) -> u32 {
            let mut world = self.world_default();
            
            let recipe_hash = get_pseudo_random(ing1.into(), ing2.into() + ing3.into());
            let recipe_id = (recipe_hash % 10000).try_into().unwrap();
            
            let existing: Recipe = world.read_model(recipe_id);
            if existing.recipe_id != 0 {
                return recipe_id; 
            }
            
            let recipe = RecipeTrait::new(
                recipe_id,
                'experimental_potion',
                RecipeType::Utility,
                Difficulty::Journeyman,
                2, 
                1800 
            );
            
            world.write_model(@recipe);
            
            recipe_id
        }
    }
}