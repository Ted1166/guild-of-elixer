use starknet::ContractAddress;
use dojo::world::{IWorldDispatcher, IWorldDispatcherTrait};
use potion_masters_guild::models::player::{Player, PlayerTrait, PlayerInventory};
use potion_masters_guild::models::recipe::{Recipe, RecipeTrait, RecipeIngredient, PlayerRecipe, PlayerRecipeTrait};
use potion_masters_guild::models::potion::{Potion, PotionTrait, PotionEffects, PotionType, QualityGrade};
use potion_masters_guild::models::laboratory::{Laboratory, LaboratoryTrait, BrewingProcess, BrewingProcessTrait, BrewingStatus};
use potion_masters_guild::models::ingredient::{Ingredient, IngredientTrait};
use potion_masters_guild::models::game_state::{IDCounter, IDCounterTrait};

#[dojo::interface]
trait IBrewingSystem {
    fn start_brewing(
        ref world: IWorldDispatcher,
        recipe_id: u32
    ) -> u64;
    
    fn complete_brewing(ref world: IWorldDispatcher, process_id: u64) -> u64;
    
    fn cancel_brewing(ref world: IWorldDispatcher, process_id: u64);
    
    fn get_brewing_status(
        world: @IWorldDispatcher,
        process_id: u64
    ) -> BrewingStatus;
}

#[dojo::contract]
mod brewing_system {
    use super::{IBrewingSystem, Player, PlayerTrait, PlayerInventory};
    use super::{Recipe, RecipeTrait, RecipeIngredient, PlayerRecipe, PlayerRecipeTrait};
    use super::{Potion, PotionTrait, PotionEffects, PotionType, QualityGrade};
    use super::{Laboratory, LaboratoryTrait, BrewingProcess, BrewingProcessTrait, BrewingStatus};
    use super::{Ingredient, IngredientTrait, IDCounter, IDCounterTrait};
    use starknet::{ContractAddress, get_caller_address, get_block_timestamp};
    use potion_masters_guild::utils::random::get_pseudo_random;

    #[abi(embed_v0)]
    impl BrewingSystemImpl of IBrewingSystem<ContractState> {
        fn start_brewing(ref world: IWorldDispatcher, recipe_id: u32) -> u64 {
            let player_id = get_caller_address();
            let timestamp = get_block_timestamp();
            
            let mut player = get!(world, player_id, (Player));
            let recipe = get!(world, recipe_id, (Recipe));
            let mut lab = get!(world, player_id, (Laboratory));
            let player_recipe = get!(world, (player_id, recipe_id), (PlayerRecipe));
            
            assert(lab.can_brew(), 'Lab at max capacity');
            assert(recipe.can_brew(lab.lab_level), 'Lab level too low');
            assert(player_recipe.recipe_id != 0, 'Recipe not known');
            
            self._consume_ingredients(ref world, player_id, recipe_id);
            
            let brew_cost = recipe.get_brew_cost();
            assert(player.spend_gold(brew_cost), 'Insufficient gold');
            
            let mut process_counter = get!(world, 'brewing_process', (IDCounter));
            let process_id = process_counter.next();
            
            let brewing_process = BrewingProcessTrait::new(
                process_id,
                player_id,
                recipe_id,
                timestamp,
                recipe.brewing_time,
            );
            
            lab.start_brewing();
            
            set!(world, (brewing_process, lab, player, process_counter));
            
            emit!(world, BrewingStarted {
                player_id,
                recipe_id,
                process_id,
                completion_time: brewing_process.completion_time,
            });
            
            process_id
        }

        fn complete_brewing(ref world: IWorldDispatcher, process_id: u64) -> u64 {
            let player_id = get_caller_address();
            let timestamp = get_block_timestamp();
            
            let mut brewing_process = get!(world, process_id, (BrewingProcess));
            let recipe = get!(world, brewing_process.recipe_id, (Recipe));
            let mut player = get!(world, player_id, (Player));
            let mut lab = get!(world, player_id, (Laboratory));
            let mut player_recipe = get!(world, (player_id, brewing_process.recipe_id), (PlayerRecipe));
            
            assert(brewing_process.player_id == player_id, 'Not your brewing process');
            assert(brewing_process.is_complete(timestamp), 'Brewing not complete');
            assert(brewing_process.is_in_progress(), 'Already completed');
            
            let success_chance = recipe.calculate_success_chance(
                lab.lab_level,
                player.get_specialization_bonus(),
                player_recipe.mastery_level
            );
            
            let random_val = get_pseudo_random(process_id.into(), timestamp.into());
            let success = (random_val % 100) < success_chance.into();
            
            if success {
                let potion_id = self._create_potion(
                    ref world,
                    player_id,
                    brewing_process.recipe_id,
                    recipe,
                    lab,
                    timestamp
                );
                
                player.record_brewing();
                player_recipe.record_brew(true, 75); 
                brewing_process.mark_completed();
                
                set!(world, (player, player_recipe, brewing_process));
                
                emit!(world, BrewingCompleted {
                    player_id,
                    recipe_id: brewing_process.recipe_id,
                    process_id,
                    potion_id,
                    success: true,
                });
                
                potion_id
            } else {
                player_recipe.record_brew(false, 0);
                brewing_process.mark_failed();
                
                set!(world, (player_recipe, brewing_process));
                
                emit!(world, BrewingCompleted {
                    player_id,
                    recipe_id: brewing_process.recipe_id,
                    process_id,
                    potion_id: 0,
                    success: false,
                });
                
                0
            }
        }

        fn cancel_brewing(ref world: IWorldDispatcher, process_id: u64) {
            let player_id = get_caller_address();
            
            let mut brewing_process = get!(world, process_id, (BrewingProcess));
            let mut lab = get!(world, player_id, (Laboratory));
            
            assert(brewing_process.player_id == player_id, 'Not your brewing process');
            assert(brewing_process.is_in_progress(), 'Not in progress');
            
            brewing_process.mark_failed();
            lab.finish_brewing();
            
            set!(world, (brewing_process, lab));
            
            emit!(world, BrewingCancelled { player_id, process_id });
        }

        fn get_brewing_status(world: @IWorldDispatcher, process_id: u64) -> BrewingStatus {
            let brewing_process = get!(world, process_id, (BrewingProcess));
            brewing_process.status
        }
    }

    #[generate_trait]
    impl InternalImpl of InternalTrait {
        fn _consume_ingredients(
            ref self: ContractState,
            ref world: IWorldDispatcher,
            player_id: ContractAddress,
            recipe_id: u32
        ) {
            let mut slot: u8 = 0;
            loop {
                if slot >= 5 { break; }
                
                let recipe_ingredient = get!(world, (recipe_id, slot), (RecipeIngredient));
                
                if recipe_ingredient.ingredient_id != 0 {
                    let mut inventory = get!(
                        world,
                        (player_id, recipe_ingredient.ingredient_id),
                        (PlayerInventory)
                    );
                    
                    assert(
                        inventory.has_quantity(recipe_ingredient.quantity.into()),
                        'Insufficient ingredients'
                    );
                    
                    inventory.remove(recipe_ingredient.quantity.into());
                    set!(world, (inventory));
                }
                
                slot += 1;
            };
        }

        fn _create_potion(
            ref self: ContractState,
            ref world: IWorldDispatcher,
            creator: ContractAddress,
            recipe_id: u32,
            recipe: Recipe,
            lab: Laboratory,
            timestamp: u64
        ) -> u64 {
            let mut potion_counter = get!(world, 'potion', (IDCounter));
            let potion_id = potion_counter.next();
            
            let base_quality = 50;
            let lab_bonus = lab.get_quality_bonus();
            let random_val = get_pseudo_random(potion_id.into(), timestamp.into());
            let random_variation = (random_val % 30).try_into().unwrap();
            
            let quality = base_quality + lab_bonus + random_variation;
            let final_quality = if quality > 100 { 100 } else { quality };
            
            let potency = (final_quality.into() * 10) + 50;
            
            let potion_type = match recipe.recipe_type {
                potion_masters_guild::models::recipe::RecipeType::Healing => PotionType::Healing,
                potion_masters_guild::models::recipe::RecipeType::Strength => PotionType::Strength,
                potion_masters_guild::models::recipe::RecipeType::Speed => PotionType::Speed,
                potion_masters_guild::models::recipe::RecipeType::Intelligence => PotionType::Intelligence,
                potion_masters_guild::models::recipe::RecipeType::Defense => PotionType::Defense,
                potion_masters_guild::models::recipe::RecipeType::Poison => PotionType::Poison,
                potion_masters_guild::models::recipe::RecipeType::Antidote => PotionType::Antidote,
                potion_masters_guild::models::recipe::RecipeType::Utility => PotionType::Utility,
                potion_masters_guild::models::recipe::RecipeType::Legendary => PotionType::Legendary,
            };
            
            let potion = PotionTrait::new(
                potion_id,
                recipe_id,
                recipe.name,
                creator,
                final_quality,
                potency,
                80,
                potion_type,
                timestamp
            );
            
            set!(world, (potion, potion_counter));
            
            potion_id
        }
    }

    #[event]
    #[derive(Drop, starknet::Event)]
    enum Event {
        BrewingStarted: BrewingStarted,
        BrewingCompleted: BrewingCompleted,
        BrewingCancelled: BrewingCancelled,
    }

    #[derive(Drop, starknet::Event)]
    struct BrewingStarted {
        player_id: ContractAddress,
        recipe_id: u32,
        process_id: u64,
        completion_time: u64,
    }

    #[derive(Drop, starknet::Event)]
    struct BrewingCompleted {
        player_id: ContractAddress,
        recipe_id: u32,
        process_id: u64,
        potion_id: u64,
        success: bool,
    }

    #[derive(Drop, starknet::Event)]
    struct BrewingCancelled {
        player_id: ContractAddress,
        process_id: u64,
    }
}