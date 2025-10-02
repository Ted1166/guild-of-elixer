use potion_masters_guild::models::ingredient::{Ingredient, IngredientType};

/// Calculate interaction between two ingredients
pub fn calculate_ingredient_interaction(ing1: Ingredient, ing2: Ingredient) -> InteractionResult {
    // Check for dangerous combinations
    if ing1.volatile > 60 && ing2.toxic > 60 {
        return InteractionResult::Explosive;
    }
    
    if ing1.mystic > 70 && ing2.stability > 70 {
        return InteractionResult::Neutralizing;
    }
    
    // Check for synergies
    if ing1.ingredient_type == ing2.ingredient_type {
        return InteractionResult::Synergistic;
    }
    
    if ing1.ingredient_type == IngredientType::Catalyst 
        || ing2.ingredient_type == IngredientType::Catalyst {
        return InteractionResult::Enhanced;
    }
    
    InteractionResult::Neutral
}

#[derive(Drop, Copy, Serde, PartialEq)]
pub enum InteractionResult {
    Synergistic,    // +20% quality
    Enhanced,       // +15% quality
    Neutral,        // No change
    Neutralizing,   // -20% quality
    Explosive,      // Risk of explosion
}

/// Calculate final potion quality from ingredients
pub fn calculate_potion_quality(
    ingredients: Span<Ingredient>,
    lab_bonus: u8,
    player_skill: u8
) -> u8 {
    let mut base_quality: u16 = 50;
    
    // Average ingredient quality
    let mut total_power: u32 = 0;
    let mut ingredient_count: u32 = 0;
    
    let mut i = 0;
    loop {
        if i >= ingredients.len() { break; }
        
        let ing = *ingredients.at(i);
        total_power += ing.get_total_power();
        ingredient_count += 1;
        
        i += 1;
    };
    
    if ingredient_count > 0 {
        let avg_power = total_power / ingredient_count;
        base_quality += (avg_power / 4).try_into().unwrap();
    }
    
    // Apply bonuses
    base_quality += lab_bonus.into();
    base_quality += player_skill.into();
    
    // Cap at 100
    if base_quality > 100 {
        100
    } else {
        base_quality.try_into().unwrap()
    }
}

/// Calculate explosion risk percentage
pub fn calculate_explosion_risk(
    ingredients: Span<Ingredient>,
    safety_rating: u8
) -> u8 {
    let mut risk: u16 = 0;
    
    let mut i = 0;
    loop {
        if i >= ingredients.len() { break; }
        
        let ing = *ingredients.at(i);
        risk += ing.volatile.into();
        
        if ing.toxic > 50 {
            risk += 10;
        }
        
        i += 1;
    };
    
    // Safety rating reduces risk
    let safety_reduction: u16 = safety_rating.into();
    if risk > safety_reduction {
        risk -= safety_reduction;
    } else {
        risk = 0;
    }
    
    // Cap at 100%
    if risk > 100 {
        100
    } else {
        risk.try_into().unwrap()
    }
}

/// Determine if ingredient combination is stable
pub fn is_stable_combination(ingredients: Span<Ingredient>) -> bool {
    let mut total_stability: u16 = 0;
    let mut total_volatile: u16 = 0;
    
    let mut i = 0;
    loop {
        if i >= ingredients.len() { break; }
        
        let ing = *ingredients.at(i);
        total_stability += ing.stability.into();
        total_volatile += ing.volatile.into();
        
        i += 1;
    };
    
    // Combination is stable if stability > volatility
    total_stability > total_volatile
}

/// Calculate potion potency from ingredients
pub fn calculate_potency(ingredients: Span<Ingredient>, quality: u8) -> u16 {
    let mut total_power: u32 = 0;
    
    let mut i = 0;
    loop {
        if i >= ingredients.len() { break; }
        
        let ing = *ingredients.at(i);
        total_power += ing.get_total_power();
        
        i += 1;
    };
    
    // Base potency from ingredients
    let base_potency: u16 = (total_power * 10).try_into().unwrap();
    
    // Quality multiplier
    let quality_mult: u16 = quality.into();
    let final_potency = (base_potency * quality_mult) / 100;
    
    final_potency
}

/// Determine potion side effects from ingredient properties
pub fn calculate_side_effects(ingredients: Span<Ingredient>) -> SideEffectLevel {
    let mut toxic_total: u16 = 0;
    let mut volatile_total: u16 = 0;
    
    let mut i = 0;
    loop {
        if i >= ingredients.len() { break; }
        
        let ing = *ingredients.at(i);
        toxic_total += ing.toxic.into();
        volatile_total += ing.volatile.into();
        
        i += 1;
    };
    
    if toxic_total > 150 || volatile_total > 150 {
        SideEffectLevel::Severe
    } else if toxic_total > 100 || volatile_total > 100 {
        SideEffectLevel::Moderate
    } else if toxic_total > 50 || volatile_total > 50 {
        SideEffectLevel::Minor
    } else {
        SideEffectLevel::None
    }
}

#[derive(Drop, Copy, Serde, PartialEq)]
pub enum SideEffectLevel {
    None,
    Minor,
    Moderate,
    Severe,
}

/// Check if ingredients match recipe requirements
pub fn matches_recipe_ingredients(
    provided: Span<u32>,
    required: Span<u32>
) -> bool {
    if provided.len() != required.len() {
        return false;
    }
    
    let mut i = 0;
    loop {
        if i >= provided.len() { break; }
        
        if *provided.at(i) != *required.at(i) {
            return false;
        }
        
        i += 1;
    };
    
    true
}