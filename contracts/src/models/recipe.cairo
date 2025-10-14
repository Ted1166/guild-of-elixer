use starknet::ContractAddress;

#[derive(Copy, Drop, Serde, Debug)]
#[dojo::model]
pub struct Recipe {
    #[key]
    pub recipe_id: u32,
    pub name: felt252,
    pub recipe_type: RecipeType,
    pub difficulty: Difficulty,
    pub base_success_rate: u8,
    pub lab_level_required: u8,
    pub brewing_time: u32,
    pub is_public: bool,
    pub discovery_method: DiscoveryMethod,
}

#[derive(Serde, Copy, Drop, Introspect, PartialEq, Debug, DojoStore, Default)]
pub enum RecipeType {
    #[default]
    Healing,
    Strength,
    Speed,
    Intelligence,
    Defense,
    Poison,
    Antidote,
    Utility,
    Legendary,
}

#[derive(Serde, Copy, Drop, Introspect, PartialEq, Debug, DojoStore, Default)]
pub enum Difficulty {
    #[default]
    Novice,        
    Apprentice,    
    Journeyman,    
    Expert,        
    Master,        
}

#[derive(Serde, Copy, Drop, Introspect, PartialEq, Debug, DojoStore, Default)]
pub enum DiscoveryMethod {
    #[default]
    StartingKnowledge,  
    Purchased,          
    Experimented,       
    Quest,              
    GuildReward,        
}

#[derive(Copy, Drop, Serde, Debug)]
#[dojo::model]
pub struct RecipeIngredient {
    #[key]
    pub recipe_id: u32,
    #[key]
    pub slot: u8,              
    pub ingredient_id: u32,
    pub quantity: u8,
    pub is_optional: bool,     
}

#[derive(Copy, Drop, Serde, Debug)]
#[dojo::model]
pub struct PlayerRecipe {
    #[key]
    pub player_id: ContractAddress,
    #[key]
    pub recipe_id: u32,
    pub times_brewed: u32,
    pub successful_brews: u32,
    pub best_quality: u8,
    pub discovered_at: u64,
    pub mastery_level: u8,     
}

#[generate_trait]
pub impl RecipeImpl of RecipeTrait {
    #[inline(always)]
    fn new(
        recipe_id: u32,
        name: felt252,
        recipe_type: RecipeType,
        difficulty: Difficulty,
        lab_level_required: u8,
        brewing_time: u32,
    ) -> Recipe {
        let base_success_rate = match difficulty {
            Difficulty::Novice => 90,
            Difficulty::Apprentice => 75,
            Difficulty::Journeyman => 60,
            Difficulty::Expert => 45,
            Difficulty::Master => 30,
        };

        Recipe {
            recipe_id,
            name,
            recipe_type,
            difficulty,
            base_success_rate,
            lab_level_required,
            brewing_time,
            is_public: true,
            discovery_method: DiscoveryMethod::StartingKnowledge,
        }
    }

    #[inline(always)]
    fn can_brew(self: Recipe, player_lab_level: u8) -> bool {
        player_lab_level >= self.lab_level_required
    }

    #[inline(always)]
    fn get_brew_cost(self: Recipe) -> u64 {
        match self.difficulty {
            Difficulty::Novice => 5,
            Difficulty::Apprentice => 10,
            Difficulty::Journeyman => 20,
            Difficulty::Expert => 40,
            Difficulty::Master => 80,
        }
    }

    #[inline(always)]
    fn calculate_success_chance(
        self: Recipe, 
        player_lab_level: u8,
        player_bonus: u8,
        mastery_level: u8
    ) -> u8 {
        let mut total: u16 = self.base_success_rate.into();
        
        let lab_bonus = if player_lab_level > self.lab_level_required {
            ((player_lab_level - self.lab_level_required) * 3).into()
        } else {
            0
        };
        total += lab_bonus;
        
        total += player_bonus.into();
        
        let mastery_bonus = (mastery_level / 5).into();
        total += mastery_bonus;
        
        if total > 95 {
            95
        } else {
            total.try_into().unwrap()
        }
    }

    #[inline(always)]
    fn get_expected_value(self: Recipe) -> u64 {
        match self.difficulty {
            Difficulty::Novice => 20,
            Difficulty::Apprentice => 50,
            Difficulty::Journeyman => 100,
            Difficulty::Expert => 200,
            Difficulty::Master => 500,
        }
    }

    #[inline(always)]
    fn is_legendary(self: Recipe) -> bool {
        self.recipe_type == RecipeType::Legendary
    }
}

#[generate_trait]
pub impl RecipeIngredientImpl of RecipeIngredientTrait {
    #[inline(always)]
    fn new(
        recipe_id: u32,
        slot: u8,
        ingredient_id: u32,
        quantity: u8,
        is_optional: bool
    ) -> RecipeIngredient {
        RecipeIngredient {
            recipe_id,
            slot,
            ingredient_id,
            quantity,
            is_optional,
        }
    }
}

#[generate_trait]
pub impl PlayerRecipeImpl of PlayerRecipeTrait {
    #[inline(always)]
    fn new(
        player_id: ContractAddress,
        recipe_id: u32,
        discovered_at: u64
    ) -> PlayerRecipe {
        PlayerRecipe {
            player_id,
            recipe_id,
            times_brewed: 0,
            successful_brews: 0,
            best_quality: 0,
            discovered_at,
            mastery_level: 0,
        }
    }

    #[inline(always)]
    fn record_brew(ref self: PlayerRecipe, success: bool, quality: u8) {
        self.times_brewed += 1;
        
        if success {
            self.successful_brews += 1;
            
            if quality > self.best_quality {
                self.best_quality = quality;
            }
            
            if self.mastery_level < 100 {
                let gain = if self.mastery_level < 50 { 2 } else { 1 };
                self.mastery_level += gain;
                if self.mastery_level > 100 {
                    self.mastery_level = 100;
                }
            }
        }
    }

    #[inline(always)]
    fn get_success_rate(self: PlayerRecipe) -> u8 {
        if self.times_brewed == 0 {
            return 0;
        }
        let rate = (self.successful_brews * 100) / self.times_brewed;
        rate.try_into().unwrap()
    }

    #[inline(always)]
    fn is_mastered(self: PlayerRecipe) -> bool {
        self.mastery_level >= 80
    }
}

#[derive(Copy, Drop, Serde, Debug)]
#[dojo::model]
pub struct ExperimentAttempt {
    #[key]
    pub player_id: ContractAddress,
    #[key]
    pub attempt_id: u64,
    pub ingredient_1: u32,
    pub ingredient_2: u32,
    pub ingredient_3: u32,
    pub timestamp: u64,
    pub result: ExperimentResult,
}

#[derive(Serde, Copy, Drop, Introspect, PartialEq, Debug, DojoStore, Default)]
pub enum ExperimentResult {
    #[default]
    Success,       
    Failure,       
    Explosion,     
    PartialSuccess, 
}

#[generate_trait]
pub impl ExperimentAttemptImpl of ExperimentAttemptTrait {
    #[inline(always)]
    fn new(
        player_id: ContractAddress,
        attempt_id: u64,
        ingredient_1: u32,
        ingredient_2: u32,
        ingredient_3: u32,
        timestamp: u64,
        result: ExperimentResult,
    ) -> ExperimentAttempt {
        ExperimentAttempt {
            player_id,
            attempt_id,
            ingredient_1,
            ingredient_2,
            ingredient_3,
            timestamp,
            result,
        }
    }

    #[inline(always)]
    fn was_successful(self: ExperimentAttempt) -> bool {
        self.result == ExperimentResult::Success 
            || self.result == ExperimentResult::PartialSuccess
    }
}