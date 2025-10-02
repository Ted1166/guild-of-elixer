use starknet::ContractAddress;
use dojo::world::{IWorldDispatcher, IWorldDispatcherTrait};
use potion_masters_guild::models::recipe::{
    Recipe, RecipeTrait, PlayerRecipe, PlayerRecipeTrait, RecipeIngredient
};
use potion_masters_guild::models::player::{Player, PlayerTrait};

#[dojo::interface]
trait IRecipeSystem {
    fn learn_recipe(ref world: IWorldDispatcher, recipe_id: u32);
    fn purchase_recipe(ref world: IWorldDispatcher, recipe_id: u32);
    fn get_known_recipes(world: @IWorldDispatcher, player_id: ContractAddress) -> Array<u32>;
    fn get_recipe_mastery(world: @IWorldDispatcher, player_id: ContractAddress, recipe_id: u32) -> u8;
}

#[dojo::contract]
mod recipe_system {
    use super::{IRecipeSystem, Recipe, RecipeTrait, PlayerRecipe, PlayerRecipeTrait};
    use super::{RecipeIngredient, Player, PlayerTrait};
    use starknet::{ContractAddress, get_caller_address, get_block_timestamp};

    #[abi(embed_v0)]
    impl RecipeSystemImpl of IRecipeSystem<ContractState> {
        fn learn_recipe(ref world: IWorldDispatcher, recipe_id: u32) {
            let player_id = get_caller_address();
            let timestamp = get_block_timestamp();
            
            let recipe = get!(world, recipe_id, (Recipe));
            let existing_knowledge = get!(world, (player_id, recipe_id), (PlayerRecipe));
            
            assert(existing_knowledge.recipe_id == 0, 'Recipe already known');
            
            assert(recipe.is_public, 'Recipe not publicly available');
            
            let player_recipe = PlayerRecipeTrait::new(player_id, recipe_id, timestamp);
            set!(world, (player_recipe));
            
            emit!(world, RecipeLearned {
                player_id,
                recipe_id,
                timestamp,
            });
        }

        fn purchase_recipe(ref world: IWorldDispatcher, recipe_id: u32) {
            let player_id = get_caller_address();
            let timestamp = get_block_timestamp();
            
            let mut player = get!(world, player_id, (Player));
            let recipe = get!(world, recipe_id, (Recipe));
            let existing_knowledge = get!(world, (player_id, recipe_id), (PlayerRecipe));
            
            assert(existing_knowledge.recipe_id == 0, 'Recipe already known');
            
            let cost = recipe.get_expected_value() / 2;
            assert(player.spend_gold(cost), 'Insufficient gold');
            
            let player_recipe = PlayerRecipeTrait::new(player_id, recipe_id, timestamp);
            
            set!(world, (player, player_recipe));
            
            emit!(world, RecipePurchased {
                player_id,
                recipe_id,
                cost,
                timestamp,
            });
        }

        fn get_known_recipes(
            world: @IWorldDispatcher,
            player_id: ContractAddress
        ) -> Array<u32> {
            let mut known_recipes = ArrayTrait::new();
            
            let mut recipe_id: u32 = 1;
            loop {
                if recipe_id > 100 { break; }
                
                let player_recipe = get!(world, (player_id, recipe_id), (PlayerRecipe));
                if player_recipe.recipe_id != 0 {
                    known_recipes.append(recipe_id);
                }
                
                recipe_id += 1;
            };
            
            known_recipes
        }

        fn get_recipe_mastery(
            world: @IWorldDispatcher,
            player_id: ContractAddress,
            recipe_id: u32
        ) -> u8 {
            let player_recipe = get!(world, (player_id, recipe_id), (PlayerRecipe));
            player_recipe.mastery_level
        }
    }

    #[event]
    #[derive(Drop, starknet::Event)]
    enum Event {
        RecipeLearned: RecipeLearned,
        RecipePurchased: RecipePurchased,
    }

    #[derive(Drop, starknet::Event)]
    struct RecipeLearned {
        player_id: ContractAddress,
        recipe_id: u32,
        timestamp: u64,
    }

    #[derive(Drop, starknet::Event)]
    struct RecipePurchased {
        player_id: ContractAddress,
        recipe_id: u32,
        cost: u64,
        timestamp: u64,
    }
}