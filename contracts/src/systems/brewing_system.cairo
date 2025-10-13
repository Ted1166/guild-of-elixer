use starknet::ContractAddress;
use guild_of_elixer::models::player::{Player, PlayerTrait, PlayerInventory, PlayerInventoryTrait};
use guild_of_elixer::models::recipe::{Recipe, RecipeTrait, RecipeIngredient, PlayerRecipe, PlayerRecipeTrait};
use guild_of_elixer::models::potion::{Potion, PotionTrait, PotionEffects, PotionType, QualityGrade};
use guild_of_elixer::models::laboratory::{Laboratory, LaboratoryTrait, BrewingProcess, BrewingProcessTrait, BrewingStatus};
use guild_of_elixer::models::ingredient::{Ingredient, IngredientTrait};
use guild_of_elixer::models::game_state::{IDCounter, IDCounterTrait};

#[starknet::interface]
trait IBrewingSystem<T> {
    fn start_brewing(ref self: T, recipe_id: u32) -> u64;
    fn complete_brewing(ref self: T, process_id: u64) -> u64;
    fn cancel_brewing(ref self: T, process_id: u64);
    fn get_brewing_status(self: @T, process_id: u64) -> BrewingStatus;
}

#[dojo::contract]
mod brewing_system {
    use super::{IBrewingSystem, Player, PlayerTrait, PlayerInventory, PlayerInventoryTrait};
    use super::{Recipe, RecipeTrait, RecipeIngredient, PlayerRecipe, PlayerRecipeTrait};
    use super::{Potion, PotionTrait, PotionEffects, PotionType, QualityGrade};
    use super::{Laboratory, LaboratoryTrait, BrewingProcess, BrewingProcessTrait, BrewingStatus};
    use super::{Ingredient, IngredientTrait, IDCounter, IDCounterTrait};
    use starknet::{ContractAddress, get_caller_address, get_block_timestamp};
    use guild_of_elixer::utils::random::get_pseudo_random;
    use dojo::model::ModelStorage;
    use starknet::event::EventEmitter;

    #[event]
    #[derive(Drop, starknet::Event)]
    pub enum Event {
        BrewingStarted: BrewingStarted,
        BrewingCompleted: BrewingCompleted,
        BrewingCancelled: BrewingCancelled,
    }

    #[derive(Drop, starknet::Event)]
    pub struct BrewingStarted {
        #[key]
        pub player_id: ContractAddress,
        pub recipe_id: u32,
        pub process_id: u64,
        pub completion_time: u64,
    }

    #[derive(Drop, starknet::Event)]
    pub struct BrewingCompleted {
        #[key]
        pub player_id: ContractAddress,
        pub recipe_id: u32,
        pub process_id: u64,
        pub potion_id: u64,
        pub success: bool,
    }

    #[derive(Drop, starknet::Event)]
    pub struct BrewingCancelled {
        #[key]
        pub player_id: ContractAddress,
        pub process_id: u64,
    }

    #[abi(embed_v0)]
    impl BrewingSystemImpl of IBrewingSystem<ContractState> {
        fn start_brewing(ref self: ContractState, recipe_id: u32) -> u64 {
            let mut world = self.world_default();
            let player_id = get_caller_address();
            let timestamp = get_block_timestamp();

            let mut player: Player = world.read_model(player_id);
            let recipe: Recipe = world.read_model(recipe_id);
            let mut lab: Laboratory = world.read_model(player_id);
            let mut player_recipe: PlayerRecipe = world.read_model((player_id, recipe_id));

            assert!(lab.can_brew(), "Lab at max capacity");
            assert!(recipe.can_brew(lab.lab_level), "Lab level too low");
            assert!(player_recipe.recipe_id != 0, "Recipe not known");

            self._consume_ingredients(player_id, recipe_id);

            let brew_cost = recipe.get_brew_cost();
            assert!(player.spend_gold(brew_cost), "Insufficient gold");

            let mut process_counter: IDCounter = world.read_model('brewing_process');
            let process_id: u64 = IDCounterTrait::next(ref process_counter);

            let brewing_process = BrewingProcessTrait::new(
                process_id,
                player_id,
                recipe_id,
                timestamp,
                recipe.brewing_time,
            );

            LaboratoryTrait::start_brewing(ref lab);

            world.write_model(@brewing_process);
            world.write_model(@lab);
            world.write_model(@player);
            world.write_model(@process_counter);

            self.emit(Event::BrewingStarted(
                BrewingStarted {
                    player_id,
                    recipe_id,
                    process_id,
                    completion_time: brewing_process.completion_time,
                }
            ));

            process_id
        }

        fn complete_brewing(ref self: ContractState, process_id: u64) -> u64 {
            let mut world = self.world_default();
            let player_id = get_caller_address();
            let timestamp = get_block_timestamp();

            let mut brewing_process: BrewingProcess = world.read_model(process_id);
            let recipe: Recipe = world.read_model(brewing_process.recipe_id);
            let mut player: Player = world.read_model(player_id);
            let mut lab: Laboratory = world.read_model(player_id);
            let mut player_recipe: PlayerRecipe = world.read_model((player_id, brewing_process.recipe_id));

            assert!(brewing_process.player_id == player_id, "Not your brewing process");
            assert!(brewing_process.is_complete(timestamp), "Brewing not complete");
            assert!(brewing_process.is_in_progress(), "Already completed");

            let success_chance = recipe.calculate_success_chance(
                lab.lab_level,
                player.get_specialization_bonus(),
                player_recipe.mastery_level
            );

            let random_val = get_pseudo_random(process_id.into(), timestamp.into());
            let success = (random_val % 100) < success_chance.into();

            if success {
                let potion_id = self._create_potion(
                    player_id,
                    brewing_process.recipe_id,
                    recipe,
                    lab,
                    timestamp
                );

                player.record_brewing();
                player_recipe.record_brew(true, 75);
                brewing_process.mark_completed();

                world.write_model(@player);
                world.write_model(@player_recipe);
                world.write_model(@brewing_process);

                self.emit(Event::BrewingCompleted(
                    BrewingCompleted {
                        player_id,
                        recipe_id: brewing_process.recipe_id,
                        process_id,
                        potion_id,
                        success: true,
                    }
                ));

                potion_id
            } else {
                player_recipe.record_brew(false, 0);
                brewing_process.mark_failed();

                world.write_model(@player_recipe);
                world.write_model(@brewing_process);

                self.emit(Event::BrewingCompleted(
                    BrewingCompleted {
                        player_id,
                        recipe_id: brewing_process.recipe_id,
                        process_id,
                        potion_id: 0,
                        success: false,
                    }
                ));

                0
            }
        }

        fn cancel_brewing(ref self: ContractState, process_id: u64) {
            let mut world = self.world_default();
            let player_id = get_caller_address();

            let mut brewing_process: BrewingProcess = world.read_model(process_id);
            let mut lab: Laboratory = world.read_model(player_id);

            assert!(brewing_process.player_id == player_id, "Not your brewing process");
            assert!(brewing_process.is_in_progress(), "Not in progress");

            brewing_process.mark_failed();
            lab.finish_brewing();

            world.write_model(@brewing_process);
            world.write_model(@lab);

            self.emit(Event::BrewingCancelled(
                BrewingCancelled { player_id, process_id }
            ));
        }

        fn get_brewing_status(self: @ContractState, process_id: u64) -> BrewingStatus {
            let world = self.world_default();
            let brewing_process: BrewingProcess = world.read_model(process_id);
            brewing_process.status
        }
    }

    #[generate_trait]
    impl InternalImpl of InternalTrait {
        fn world_default(self: @ContractState) -> dojo::world::WorldStorage {
            self.world(@"guild_of_elixer")
        }

        fn _consume_ingredients(
            ref self: ContractState,
            player_id: ContractAddress,
            recipe_id: u32
        ) {
            let mut world = self.world_default();
            let mut slot: u8 = 0;
            
            while slot < 5 {
                let recipe_ingredient: RecipeIngredient = world.read_model((recipe_id, slot));
                if recipe_ingredient.ingredient_id != 0 {
                    let mut inventory: PlayerInventory = world.read_model((player_id, recipe_ingredient.ingredient_id));

                    assert!(
                        PlayerInventoryTrait::has_quantity(inventory, recipe_ingredient.quantity.into()),
                        "Insufficient ingredients"
                    );

                    PlayerInventoryTrait::remove(ref inventory, recipe_ingredient.quantity.into());

                    world.write_model(@inventory);
                }

                slot += 1;
            }
        }

        fn _create_potion(
            ref self: ContractState,
            creator: ContractAddress,
            recipe_id: u32,
            recipe: Recipe,
            lab: Laboratory,
            timestamp: u64
        ) -> u64 {
            let mut world = self.world_default();
            
            let mut potion_counter: IDCounter = world.read_model('potion');
            let potion_id: u64 = IDCounterTrait::next(ref potion_counter);

            let base_quality: u8 = 50;
            let lab_bonus: u8 = lab.get_quality_bonus();
            let random_val = get_pseudo_random(potion_id.into(), timestamp.into());
            let random_variation: u8 = (random_val % 30).try_into().unwrap();

            let quality_sum: u16 = base_quality.into() + lab_bonus.into() + random_variation.into();
            let final_quality: u8 = if quality_sum > 100 { 100 } else { quality_sum.try_into().unwrap() };

            let potency: u16 = (final_quality.into() * 10_u16) + 50_u16;

            let potion_type = match recipe.recipe_type {
                guild_of_elixer::models::recipe::RecipeType::Healing => PotionType::Healing,
                guild_of_elixer::models::recipe::RecipeType::Strength => PotionType::Strength,
                guild_of_elixer::models::recipe::RecipeType::Speed => PotionType::Speed,
                guild_of_elixer::models::recipe::RecipeType::Intelligence => PotionType::Intelligence,
                guild_of_elixer::models::recipe::RecipeType::Defense => PotionType::Defense,
                guild_of_elixer::models::recipe::RecipeType::Poison => PotionType::Poison,
                guild_of_elixer::models::recipe::RecipeType::Antidote => PotionType::Antidote,
                guild_of_elixer::models::recipe::RecipeType::Utility => PotionType::Utility,
                guild_of_elixer::models::recipe::RecipeType::Legendary => PotionType::Legendary,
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

            world.write_model(@potion);
            world.write_model(@potion_counter);

            potion_id
        }
    }
}