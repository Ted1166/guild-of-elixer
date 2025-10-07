use starknet::ContractAddress;
use dojo::world::{IWorldDispatcher, IWorldDispatcherTrait};
use guild_of_elixer::models::recipe::{
    Recipe, ExperimentAttempt, ExperimentAttemptTrait, ExperimentResult, PlayerRecipe, PlayerRecipeTrait
};
use guild_of_elixer::models::player::{Player, PlayerTrait, PlayerInventory, Specialization};
use guild_of_elixer::models::ingredient::{Ingredient, IngredientTrait};
use guild_of_elixer::models::laboratory::{Laboratory, LaboratoryTrait};
use guild_of_elixer::models::game_state::{IDCounter, IDCounterTrait};

#[dojo::interface]
trait IExperimentSystem {
    fn experiment_brew(
        ref world: IWorldDispatcher,
        ingredient_1: u32,
        ingredient_2: u32,
        ingredient_3: u32
    ) -> ExperimentResult;
}

#[dojo::contract]
mod experiment_system {
    use crate::models::recipe::Difficulty;
use crate::models::recipe::RecipeType;
use super::IWorldDispatcher;
use dojo::world::world::ContractState;
use super::{IExperimentSystem, Recipe, ExperimentAttempt, ExperimentAttemptTrait, ExperimentResult};
    use super::{PlayerRecipe, PlayerRecipeTrait, Player, PlayerTrait, PlayerInventory, Specialization};
    use super::{Ingredient, IngredientTrait, Laboratory, LaboratoryTrait, IDCounter, IDCounterTrait};
    use starknet::{ContractAddress, get_caller_address, get_block_timestamp};
    use guild_of_elixer::utils::random::get_pseudo_random;

    #[abi(embed_v0)]
    impl ExperimentSystemImpl of IExperimentSystem<ContractState> {
        fn experiment_brew(
            ref world: IWorldDispatcher,
            ingredient_1: u32,
            ingredient_2: u32,
            ingredient_3: u32
        ) -> ExperimentResult {
            let player_id = get_caller_address();
            let timestamp = get_block_timestamp();
            
            let mut player = get!(world, player_id, (Player));
            let lab = get!(world, player_id, (Laboratory));
            
            let ing1 = get!(world, ingredient_1, (Ingredient));
            let ing2 = get!(world, ingredient_2, (Ingredient));
            let ing3 = get!(world, ingredient_3, (Ingredient));
            
            assert(ingredient_1 != ingredient_2 && ingredient_2 != ingredient_3, 'Duplicate ingredients');
            
            self._consume_experiment_ingredients(
                ref world,
                player_id,
                ingredient_1,
                ingredient_2,
                ingredient_3
            );
            
            let experiment_cost = 20;
            assert(player.spend_gold(experiment_cost), 'Insufficient gold');
            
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
            
            let random_val = get_pseudo_random(timestamp.into(), player_id.into());
            let roll = (random_val % 100).try_into().unwrap();
            
            let result = if is_dangerous && roll > safety_factor {
                let damage = 50;
                player.spend_gold(damage); 
                ExperimentResult::Explosion
            } else if roll < success_chance {
                let recipe_id = self._create_discovered_recipe(
                    ref world,
                    ingredient_1,
                    ingredient_2,
                    ingredient_3,
                    timestamp
                );
                
                let player_recipe = PlayerRecipeTrait::new(player_id, recipe_id, timestamp);
                set!(world, (player_recipe));
                
                player.record_experiment(true);
                
                ExperimentResult::Success
            } else if roll < success_chance + 20 {
                player.record_experiment(false);
                ExperimentResult::PartialSuccess
            } else {
                player.record_experiment(false);
                ExperimentResult::Failure
            };
            
            let mut attempt_counter = get!(world, 'experiment', (IDCounter));
            let attempt_id = attempt_counter.next();
            
            let attempt = ExperimentAttemptTrait::new(
                player_id,
                attempt_id,
                ingredient_1,
                ingredient_2,
                ingredient_3,
                timestamp,
                result
            );
            
            set!(world, (player, attempt, attempt_counter));
            
            emit!(world, ExperimentConducted {
                player_id,
                attempt_id,
                ingredients: array![ingredient_1, ingredient_2, ingredient_3],
                result,
                timestamp,
            });
            
            result
        }
    }

    #[generate_trait]
    impl InternalImpl of InternalTrait {
        fn _consume_experiment_ingredients(
            ref self: ContractState,
            ref world: IWorldDispatcher,
            player_id: ContractAddress,
            ing1: u32,
            ing2: u32,
            ing3: u32
        ) {
            let ingredients = array![ing1, ing2, ing3];
            let mut i = 0;
            
            while i < ingredients.len() {
            
                let _ing_id = *ingredients.at(i);
            
                let mut inventory = get!(world, (player_id, ing_id), (PlayerInventory));
            
                assert(inventory.has_quantity(1), 'Insufficient ingredients');
            
                inventory.remove(1);
            
                set!(world, (inventory));
            
                i += 1;
            
            }
;
        }

        fn _create_discovered_recipe(
            ref self: ContractState,
            ref world: IWorldDispatcher,
            ing1: u32,
            ing2: u32,
            ing3: u32,
            timestamp: u64
        ) -> u32 {
            let recipe_hash = get_pseudo_random(ing1.into(), ing2.into() + ing3.into());
            let recipe_id = (recipe_hash % 10000).try_into().unwrap();
            
            let existing = get!(world, recipe_id, (Recipe));
            if existing.recipe_id != 0 {
                return recipe_id; 
            }
            
            use guild_of_elixer::models::recipe::{RecipeTrait, Difficulty, RecipeType};
            
            let _recipe = RecipeTrait::new(
                recipe_id,
                'experimental_potion',
                RecipeType::Utility,
                Difficulty::Journeyman,
                2, 
                1800 
            );
            
            set!(world, (recipe));
            
            recipe_id
        }
    }

    #[event]
    #[derive(Drop, starknet::Event)]
    enum Event {
        ExperimentConducted: ExperimentConducted,
    }

    #[derive(Drop, starknet::Event)]
    struct ExperimentConducted {
        player_id: ContractAddress,
        attempt_id: u64,
        ingredients: Array<u32>,
        result: ExperimentResult,
        timestamp: u64,
    }
}