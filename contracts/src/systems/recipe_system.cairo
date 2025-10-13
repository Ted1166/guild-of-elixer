use starknet::ContractAddress;
use guild_of_elixer::models::recipe::{
    Recipe, RecipeTrait, PlayerRecipe, PlayerRecipeTrait, RecipeIngredient
};
use guild_of_elixer::models::player::{Player, PlayerTrait};

#[starknet::interface]
trait IRecipeSystem<T> {
    fn learn_recipe(ref self: T, recipe_id: u32);
    fn purchase_recipe(ref self: T, recipe_id: u32);
    fn get_known_recipes(self: @T, player_id: ContractAddress) -> Array<u32>;
    fn get_recipe_mastery(self: @T, player_id: ContractAddress, recipe_id: u32) -> u8;
}

#[dojo::contract]
mod recipe_system {
    use super::{IRecipeSystem, Recipe, RecipeTrait, PlayerRecipe, PlayerRecipeTrait};
    use super::{RecipeIngredient, Player, PlayerTrait};
    use starknet::{ContractAddress, get_caller_address, get_block_timestamp};
    use dojo::model::ModelStorage;
    use starknet::event::EventEmitter;

    #[event]
    #[derive(Drop, starknet::Event)]
    pub enum Event {
        RecipeLearned: RecipeLearned,
        RecipePurchased: RecipePurchased,
    }

    #[derive(Drop, starknet::Event)]
    pub struct RecipeLearned {
        #[key]
        pub player_id: ContractAddress,
        pub recipe_id: u32,
        pub timestamp: u64,
    }

    #[derive(Drop, starknet::Event)]
    pub struct RecipePurchased {
        #[key]
        pub player_id: ContractAddress,
        pub recipe_id: u32,
        pub cost: u64,
        pub timestamp: u64,
    }

    #[abi(embed_v0)]
    impl RecipeSystemImpl of IRecipeSystem<ContractState> {
        fn learn_recipe(ref self: ContractState, recipe_id: u32) {
            let mut world = self.world_default();
            let player_id = get_caller_address();
            let timestamp = get_block_timestamp();
            
            let recipe: Recipe = world.read_model(recipe_id);
            let existing_knowledge: PlayerRecipe = world.read_model((player_id, recipe_id));
            
            assert!(existing_knowledge.recipe_id == 0, "Recipe already known");
            assert!(recipe.is_public, "Recipe not publicly available");
            
            let player_recipe = PlayerRecipeTrait::new(player_id, recipe_id, timestamp);
            world.write_model(@player_recipe);
            
            self.emit(Event::RecipeLearned(
                RecipeLearned {
                    player_id,
                    recipe_id,
                    timestamp,
                }
            ));
        }

        fn purchase_recipe(ref self: ContractState, recipe_id: u32) {
            let mut world = self.world_default();
            let player_id = get_caller_address();
            let timestamp = get_block_timestamp();
            
            let mut player: Player = world.read_model(player_id);
            let recipe: Recipe = world.read_model(recipe_id);
            let existing_knowledge: PlayerRecipe = world.read_model((player_id, recipe_id));
            
            assert!(existing_knowledge.recipe_id == 0, "Recipe already known");
            
            let cost = recipe.get_expected_value() / 2;
            assert!(player.spend_gold(cost), "Insufficient gold");
            
            let player_recipe = PlayerRecipeTrait::new(player_id, recipe_id, timestamp);
            
            world.write_model(@player);
            world.write_model(@player_recipe);
            
            self.emit(Event::RecipePurchased(
                RecipePurchased {
                    player_id,
                    recipe_id,
                    cost,
                    timestamp,
                }
            ));
        }

        fn get_known_recipes(
            self: @ContractState,
            player_id: ContractAddress
        ) -> Array<u32> {
            let world = self.world_default();
            let mut known_recipes = ArrayTrait::new();
            
            let mut recipe_id: u32 = 1;
            loop {
                if recipe_id > 100 { break; }
                
                let player_recipe: PlayerRecipe = world.read_model((player_id, recipe_id));
                if player_recipe.recipe_id != 0 {
                    known_recipes.append(recipe_id);
                }
                
                recipe_id += 1;
            };
            
            known_recipes
        }

        fn get_recipe_mastery(
            self: @ContractState,
            player_id: ContractAddress,
            recipe_id: u32
        ) -> u8 {
            let world = self.world_default();
            let player_recipe: PlayerRecipe = world.read_model((player_id, recipe_id));
            player_recipe.mastery_level
        }
    }

    #[generate_trait]
    impl InternalImpl of InternalTrait {
        fn world_default(self: @ContractState) -> dojo::world::WorldStorage {
            self.world(@"guild_of_elixer")
        }
    }
}