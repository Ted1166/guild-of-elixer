use starknet::ContractAddress;
use guild_of_elixer::models::game_state::Season;

#[derive(Copy, Drop, Serde, Debug)]
#[dojo::model]
pub struct Ingredient {
    #[key]
    pub ingredient_id: u32,
    pub name: felt252,
    pub ingredient_type: IngredientType,
    pub rarity: Rarity,
    pub base_price: u64,
    pub healing: u8,
    pub volatile: u8,
    pub toxic: u8,
    pub mystic: u8,
    pub stability: u8,
    pub seasonal_type: SeasonalAvailability,
}

/// Categories of ingredients
#[derive(Serde, Copy, Drop, Introspect, PartialEq, Debug, DojoStore, Default)]
pub enum IngredientType {
    #[default]
    Herb,          // Plants, flowers, roots
    Mineral,       // Crystals, metals, ores
    MonsterPart,   // Dragon scales, phoenix feathers
    Essence,       // Magical extracts, spirits
    Catalyst,      // Rare materials that enhance reactions
}

/// Ingredient rarity affects availability and power
#[derive(Serde, Copy, Drop, Introspect, PartialEq, Debug, DojoStore, Default)]
pub enum Rarity {
    #[default]
    Common,        // Always available
    Uncommon,      // Frequently available
    Rare,          // Sometimes available
    Epic,          // Rarely available
    Legendary,     // Very rarely available
}

/// Seasonal availability pattern
#[derive(Serde, Copy, Drop, Introspect, PartialEq, Debug, DojoStore, Default)]
pub enum SeasonalAvailability {
    #[default]
    AlwaysAvailable,
    SpringOnly,
    SummerOnly,
    AutumnOnly,
    WinterOnly,
}

#[generate_trait]
pub impl IngredientImpl of IngredientTrait {
    #[inline(always)]
    fn new(
        ingredient_id: u32,
        name: felt252,
        ingredient_type: IngredientType,
        rarity: Rarity,
        base_price: u64,
        healing: u8,
        volatile: u8,
        toxic: u8,
        mystic: u8,
        stability: u8,
    ) -> Ingredient {
        Ingredient {
            ingredient_id,
            name,
            ingredient_type,
            rarity,
            base_price,
            healing,
            volatile,
            toxic,
            mystic,
            stability,
            seasonal_type: SeasonalAvailability::AlwaysAvailable,
        }
    }

    #[inline(always)]
    fn get_total_power(self: Ingredient) -> u32 {
        self.healing.into() 
            + self.volatile.into() 
            + self.toxic.into() 
            + self.mystic.into()
    }

    #[inline(always)]
    fn is_dangerous(self: Ingredient) -> bool {
        self.volatile > 70 || self.toxic > 70
    }

    #[inline(always)]
    fn is_safe_for_novice(self: Ingredient) -> bool {
        self.volatile < 30 && self.toxic < 30 && self.stability > 50
    }

    #[inline(always)]
    fn get_market_price(self: Ingredient, market_modifier: u8) -> u64 {
        // Apply market modifier (80-120% of base price)
        let modifier: u64 = market_modifier.into();
        (self.base_price * modifier) / 100
    }

    #[inline(always)]
    fn is_available_in_season(self: Ingredient, current_season: Season) -> bool {
        match self.seasonal_type {
            SeasonalAvailability::AlwaysAvailable => true,
            SeasonalAvailability::SpringOnly => current_season == Season::Spring,
            SeasonalAvailability::SummerOnly => current_season == Season::Summer,
            SeasonalAvailability::AutumnOnly => current_season == Season::Autumn,
            SeasonalAvailability::WinterOnly => current_season == Season::Winter,
        }
    }

    #[inline(always)]
    fn get_rarity_multiplier(self: Ingredient) -> u8 {
        match self.rarity {
            Rarity::Common => 1,
            Rarity::Uncommon => 2,
            Rarity::Rare => 4,
            Rarity::Epic => 8,
            Rarity::Legendary => 16,
        }
    }

    #[inline(always)]
    fn conflicts_with(self: Ingredient, other: Ingredient) -> bool {
        // Volatile + Toxic = Explosion risk
        if self.volatile > 60 && other.toxic > 60 {
            return true;
        }
        
        // High mystic + high stability = cancellation
        if self.mystic > 70 && other.stability > 70 {
            return true;
        }
        
        false
    }

    #[inline(always)]
    fn synergizes_with(self: Ingredient, other: Ingredient) -> bool {
        // Same type ingredients work well together
        if self.ingredient_type == other.ingredient_type {
            return true;
        }
        
        // Healing + Mystic = powerful combo
        if self.healing > 50 && other.mystic > 50 {
            return true;
        }
        
        // Catalyst enhances everything
        if self.ingredient_type == IngredientType::Catalyst 
            || other.ingredient_type == IngredientType::Catalyst {
            return true;
        }
        
        false
    }
}

/// Game season tracker
// #[derive(Serde, Copy, Drop, Introspect, PartialEq, Debug)]
// pub enum Season {
//     Spring,
//     Summer,
//     Autumn,
//     Winter,
// }

/// Global ingredient market state
#[derive(Copy, Drop, Serde, Debug)]
#[dojo::model]
pub struct IngredientMarket {
    #[key]
    pub ingredient_id: u32,
    pub current_stock: u32,
    pub max_stock: u32,
    pub price_modifier: u8,        // 80-120 (represents 80%-120%)
    pub demand_level: u8,          // 0-100
    pub last_restock: u64,
}

#[generate_trait]
pub impl IngredientMarketImpl of IngredientMarketTrait {
    #[inline(always)]
    fn new(ingredient_id: u32, max_stock: u32, timestamp: u64) -> IngredientMarket {
        IngredientMarket {
            ingredient_id,
            current_stock: max_stock,
            max_stock,
            price_modifier: 100,
            demand_level: 50,
            last_restock: timestamp,
        }
    }

    #[inline(always)]
    fn is_in_stock(self: IngredientMarket) -> bool {
        self.current_stock > 0
    }

    #[inline(always)]
    fn can_purchase(self: IngredientMarket, quantity: u32) -> bool {
        self.current_stock >= quantity
    }

    #[inline(always)]
    fn purchase(ref self: IngredientMarket, quantity: u32) -> bool {
        if self.current_stock >= quantity {
            self.current_stock -= quantity;
            self.adjust_price_from_demand();
            true
        } else {
            false
        }
    }

    #[inline(always)]
    fn restock(ref self: IngredientMarket, amount: u32) {
        if self.current_stock + amount > self.max_stock {
            self.current_stock = self.max_stock;
        } else {
            self.current_stock += amount;
        }
    }

    #[inline(always)]
    fn adjust_price_from_demand(ref self: IngredientMarket) {
        // Low stock increases price
        let stock_ratio = (self.current_stock * 100) / self.max_stock;
        
        if stock_ratio < 20 {
            // Very low stock: +20% price
            self.price_modifier = 120;
        } else if stock_ratio < 50 {
            // Low stock: +10% price
            self.price_modifier = 110;
        } else if stock_ratio > 80 {
            // High stock: -10% price
            self.price_modifier = 90;
        } else {
            // Normal stock: standard price
            self.price_modifier = 100;
        }
    }

    #[inline(always)]
    fn needs_restock(self: IngredientMarket, current_time: u64) -> bool {
        // Restock every 24 hours (86400 seconds)
        current_time - self.last_restock >= 86400
    }
}