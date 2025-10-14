use starknet::ContractAddress;

#[derive(Copy, Drop, Serde, Debug)]
#[dojo::model]
pub struct Potion {
    #[key]
    pub potion_id: u64,
    pub recipe_id: u32,
    pub recipe_name: felt252,
    pub creator: ContractAddress,
    pub quality: u8,               
    pub potency: u16,              
    pub stability: u8,             
    pub market_value: u64,
    pub potion_type: PotionType,
    pub created_at: u64,
    pub expires_at: u64,
    pub is_sold: bool,
    pub is_consumed: bool,
}

#[derive(Serde, Copy, Drop, Introspect, PartialEq, Debug, DojoStore, Default)]
pub enum PotionType {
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
    Experimental,  
}

#[derive(Copy, Drop, Serde, Debug)]
#[dojo::model]
pub struct PotionEffects {
    #[key]
    pub potion_id: u64,
    pub healing_power: u16,
    pub strength_boost: u16,
    pub speed_boost: u16,
    pub intelligence_boost: u16,
    pub defense_boost: u16,
    pub duration: u32,             
    pub side_effects: SideEffect,
}

#[derive(Serde, Copy, Drop, Introspect, PartialEq, Debug, DojoStore, Default)]
pub enum SideEffect {
    #[default]
    None,
    MinorNausea,       
    Drowsiness,        
    Jitters,           
    Hallucinations,    
    Explosion,         
}

#[generate_trait]
pub impl PotionImpl of PotionTrait {
    #[inline(always)]
    fn new(
        potion_id: u64,
        recipe_id: u32,
        recipe_name: felt252,
        creator: ContractAddress,
        quality: u8,
        potency: u16,
        stability: u8,
        potion_type: PotionType,
        created_at: u64,
    ) -> Potion {
        let shelf_life = Self::calculate_shelf_life(stability);
        
        let market_value = Self::calculate_market_value(quality, potency, potion_type);

        Potion {
            potion_id,
            recipe_id,
            recipe_name,
            creator,
            quality,
            potency,
            stability,
            market_value,
            potion_type,
            created_at,
            expires_at: created_at + shelf_life,
            is_sold: false,
            is_consumed: false,
        }
    }

    #[inline(always)]
    fn calculate_shelf_life(stability: u8) -> u64 {
        let base = 604800_u64;
        
        let modifier: u64 = (stability.into() + 50);
        (base * modifier) / 100
    }

    #[inline(always)]
    fn calculate_market_value(quality: u8, potency: u16, potion_type: PotionType) -> u64 {
        let base_value = match potion_type {
            PotionType::Healing => 50,
            PotionType::Strength => 80,
            PotionType::Speed => 70,
            PotionType::Intelligence => 90,
            PotionType::Defense => 85,
            PotionType::Poison => 60,
            PotionType::Antidote => 100,
            PotionType::Utility => 40,
            PotionType::Legendary => 500,
            PotionType::Experimental => 30,
        };

        let quality_mult: u64 = (quality.into() + 50);
        let value_with_quality = (base_value * quality_mult) / 100;
        
        let potency_bonus: u64 = potency.into() / 2;
        
        value_with_quality + potency_bonus
    }

    #[inline(always)]
    fn is_expired(self: Potion, current_time: u64) -> bool {
        current_time >= self.expires_at
    }

    #[inline(always)]
    fn is_available(self: Potion) -> bool {
        !self.is_sold && !self.is_consumed
    }

    #[inline(always)]
    fn is_high_quality(self: Potion) -> bool {
        self.quality >= 80
    }

    #[inline(always)]
    fn get_quality_grade(self: Potion) -> QualityGrade {
        if self.quality >= 90 {
            QualityGrade::Masterwork
        } else if self.quality >= 75 {
            QualityGrade::Superior
        } else if self.quality >= 50 {
            QualityGrade::Standard
        } else if self.quality >= 25 {
            QualityGrade::Poor
        } else {
            QualityGrade::Flawed
        }
    }

    #[inline(always)]
    fn mark_as_sold(ref self: Potion) {
        self.is_sold = true;
    }

    #[inline(always)]
    fn mark_as_consumed(ref self: Potion) {
        self.is_consumed = true;
    }

    #[inline(always)]
    fn get_sale_price(self: Potion, merchant_markup: u8) -> u64 {
        let markup: u64 = merchant_markup.into();
        (self.market_value * markup) / 100
    }

    #[inline(always)]
    fn remaining_shelf_life(self: Potion, current_time: u64) -> u64 {
        if current_time >= self.expires_at {
            0
        } else {
            self.expires_at - current_time
        }
    }
}

#[derive(Serde, Copy, Drop, Introspect, PartialEq, Debug, DojoStore, Default)]
pub enum QualityGrade {
    #[default]
    Flawed,        
    Poor,          
    Standard,      
    Superior,      
    Masterwork,    
}

#[generate_trait]
pub impl PotionEffectsImpl of PotionEffectsTrait {
    #[inline(always)]
    fn new(
        potion_id: u64,
        healing_power: u16,
        strength_boost: u16,
        speed_boost: u16,
        intelligence_boost: u16,
        defense_boost: u16,
        duration: u32,
        side_effects: SideEffect,
    ) -> PotionEffects {
        PotionEffects {
            potion_id,
            healing_power,
            strength_boost,
            speed_boost,
            intelligence_boost,
            defense_boost,
            duration,
            side_effects,
        }
    }

    #[inline(always)]
    fn get_total_power(self: PotionEffects) -> u32 {
        self.healing_power.into()
            + self.strength_boost.into()
            + self.speed_boost.into()
            + self.intelligence_boost.into()
            + self.defense_boost.into()
    }

    #[inline(always)]
    fn has_side_effects(self: PotionEffects) -> bool {
        self.side_effects != SideEffect::None
    }

    #[inline(always)]
    fn is_dangerous(self: PotionEffects) -> bool {
        self.side_effects == SideEffect::Explosion 
            || self.side_effects == SideEffect::Hallucinations
    }
}

#[derive(Copy, Drop, Serde, Debug)]
#[dojo::model]
pub struct PlayerPotionInventory {
    #[key]
    pub player_id: ContractAddress,
    pub total_potions_owned: u32,
    pub total_potions_sold: u32,
    pub total_gold_earned: u64,
    pub best_potion_quality: u8,
    pub legendary_potions_created: u32,
}