use starknet::ContractAddress;

#[derive(Copy, Drop, Serde, Debug)]
#[dojo::model]
pub struct Player {
    #[key]
    pub player_id: ContractAddress,
    pub name: felt252,
    pub gold: u64,
    pub reputation: u32,
    pub lab_level: u8,
    pub total_potions_brewed: u32,
    pub successful_experiments: u32,
    pub orders_completed: u32,
    pub guild_rank: GuildRank,
    pub specialization: Option<Specialization>,
    pub joined_at: u64,
    pub last_active: u64,
}

#[derive(Serde, Copy, Drop, Introspect, PartialEq, Debug, DojoStore, Default)]
pub enum GuildRank {
    #[default]
    Novice,        
    Apprentice,    
    Journeyman,    
    Expert,        
    Master,        
    GrandMaster,   
}

#[derive(Serde, Copy, Drop, Introspect, PartialEq, Debug, DojoStore, Default)]
pub enum Specialization {
    #[default]
    Herbalist,      
    Mineralogist,   
    BattleAlchemist, 
    Experimental,   
    Merchant,       
}

#[generate_trait]
pub impl PlayerImpl of PlayerTrait {
    #[inline(always)]
    fn new(player_id: ContractAddress, name: felt252, timestamp: u64) -> Player {
        Player {
            player_id,
            name,
            gold: 100,
            reputation: 0,
            lab_level: 1,
            total_potions_brewed: 0,
            successful_experiments: 0,
            orders_completed: 0,
            guild_rank: GuildRank::Novice,
            specialization: Option::None,
            joined_at: timestamp,
            last_active: timestamp,
        }
    }

    #[inline(always)]
    fn can_afford(self: Player, cost: u64) -> bool {
        self.gold >= cost
    }

    #[inline(always)]
    fn add_gold(ref self: Player, amount: u64) {
        self.gold += amount;
    }

    #[inline(always)]
    fn spend_gold(ref self: Player, amount: u64) -> bool {
        if self.gold >= amount {
            self.gold -= amount;
            true
        } else {
            false
        }
    }

    #[inline(always)]
    fn add_reputation(ref self: Player, amount: u32) {
        self.reputation += amount;
        self.update_rank();
    }

    #[inline(always)]
    fn update_rank(ref self: Player) {
        self.guild_rank = if self.reputation >= 500 {
            GuildRank::GrandMaster
        } else if self.reputation >= 200 {
            GuildRank::Master
        } else if self.reputation >= 100 {
            GuildRank::Expert
        } else if self.reputation >= 50 {
            GuildRank::Journeyman
        } else if self.reputation >= 25 {
            GuildRank::Apprentice
        } else {
            GuildRank::Novice
        };
    }

    #[inline(always)]
    fn can_access_tier(self: Player, required_reputation: u32) -> bool {
        self.reputation >= required_reputation
    }

    #[inline(always)]
    fn max_brewing_slots(self: Player) -> u8 {
        match self.lab_level {
            0 => 1,
            1 => 1,
            2 => 2,
            3 => 3,
            _ => 4,
        }
    }

    #[inline(always)]
    fn brewing_success_bonus(self: Player) -> u8 {
        if self.lab_level > 5 {
            20
        } else {
            self.lab_level * 4
        }
    }

    #[inline(always)]
    fn get_specialization_bonus(self: Player) -> u8 {
        match self.specialization {
            Option::Some(Specialization::Herbalist) => 20,
            Option::Some(Specialization::Mineralogist) => 20,
            Option::Some(Specialization::BattleAlchemist) => 15,
            Option::Some(Specialization::Experimental) => 25,
            Option::Some(Specialization::Merchant) => 10,
            Option::None => 0,
        }
    }

    #[inline(always)]
    fn record_brewing(ref self: Player) {
        self.total_potions_brewed += 1;
    }

    #[inline(always)]
    fn record_experiment(ref self: Player, success: bool) {
        if success {
            self.successful_experiments += 1;
        }
    }

    #[inline(always)]
    fn record_order_completion(ref self: Player) {
        self.orders_completed += 1;
    }

    #[inline(always)]
    fn update_activity(ref self: Player, timestamp: u64) {
        self.last_active = timestamp;
    }
}

#[derive(Copy, Drop, Serde, Debug)]
#[dojo::model]
pub struct PlayerInventory {
    #[key]
    pub player_id: ContractAddress,
    #[key]
    pub ingredient_id: u32,
    pub quantity: u32,
}

#[generate_trait]
pub impl PlayerInventoryImpl of PlayerInventoryTrait {
    #[inline(always)]
    fn has_quantity(self: PlayerInventory, required: u32) -> bool {
        self.quantity >= required
    }

    #[inline(always)]
    fn add(ref self: PlayerInventory, amount: u32) {
        self.quantity += amount;
    }

    #[inline(always)]
    fn remove(ref self: PlayerInventory, amount: u32) -> bool {
        if self.quantity >= amount {
            self.quantity -= amount;
            true
        } else {
            false
        }
    }
}