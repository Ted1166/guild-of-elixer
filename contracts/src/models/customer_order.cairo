use starknet::ContractAddress;

#[derive(Copy, Drop, Serde, Debug)]
#[dojo::model]
pub struct CustomerOrder {
    #[key]
    pub order_id: u64,
    pub customer_type: CustomerType,
    pub customer_name: felt252,
    pub potion_required: felt252,
    pub recipe_id: u32,
    pub min_quality: u8,
    pub payment: u64,
    pub reputation_reward: u8,
    pub created_at: u64,
    pub deadline: u64,
    pub is_active: bool,
    pub claimed_by: Option<ContractAddress>,
    pub fulfilled_by: Option<ContractAddress>,
    pub priority: OrderPriority,
}

#[derive(Serde, Copy, Drop, Introspect, PartialEq, Debug, DojoStore, Default)]
pub enum CustomerType {
    #[default]
    Villager,
    Farmer,
    Merchant,
    
    // Tier 2: Professionals (25+ reputation)
    Knight,
    Healer,
    Scholar,
    Explorer,
    
    // Tier 3: Nobility (50+ reputation)
    Baron,
    Countess,
    Duke,
    
    // Tier 4: Royalty & Guild (100+ reputation)
    King,
    Queen,
    GuildMaster,
}

#[derive(Serde, Copy, Drop, Introspect, PartialEq, Debug, DojoStore, Default)]
pub enum OrderPriority {
    #[default]
    Low,           // 72+ hours
    Normal,        // 48 hours
    High,          // 24 hours
    Urgent,        // 12 hours
    Emergency,     // 6 hours
}

#[generate_trait]
pub impl CustomerOrderImpl of CustomerOrderTrait {
    #[inline(always)]
    fn new(
        order_id: u64,
        customer_type: CustomerType,
        customer_name: felt252,
        potion_required: felt252,
        recipe_id: u32,
        min_quality: u8,
        payment: u64,
        reputation_reward: u8,
        created_at: u64,
        deadline_hours: u32,
        priority: OrderPriority,
    ) -> CustomerOrder {
        let deadline = created_at + (deadline_hours.into() * 3600);
        
        CustomerOrder {
            order_id,
            customer_type,
            customer_name,
            potion_required,
            recipe_id,
            min_quality,
            payment,
            reputation_reward,
            created_at,
            deadline,
            is_active: true,
            claimed_by: Option::None,
            fulfilled_by: Option::None,
            priority,
        }
    }

    #[inline(always)]
    fn get_required_reputation(self: CustomerOrder) -> u32 {
        match self.customer_type {
            CustomerType::Villager 
            | CustomerType::Farmer 
            | CustomerType::Merchant => 0,
            
            CustomerType::Knight 
            | CustomerType::Healer 
            | CustomerType::Scholar 
            | CustomerType::Explorer => 25,
            
            CustomerType::Baron 
            | CustomerType::Countess 
            | CustomerType::Duke => 50,
            
            CustomerType::King 
            | CustomerType::Queen 
            | CustomerType::GuildMaster => 100,
        }
    }

    #[inline(always)]
    fn is_expired(self: CustomerOrder, current_time: u64) -> bool {
        current_time >= self.deadline
    }

    #[inline(always)]
    fn time_remaining(self: CustomerOrder, current_time: u64) -> u64 {
        if current_time >= self.deadline {
            0
        } else {
            self.deadline - current_time
        }
    }

    #[inline(always)]
    fn is_available(self: CustomerOrder) -> bool {
        self.is_active && self.claimed_by.is_none()
    }

    #[inline(always)]
    fn is_claimed(self: CustomerOrder) -> bool {
        self.claimed_by.is_some()
    }

    #[inline(always)]
    fn is_fulfilled(self: CustomerOrder) -> bool {
        self.fulfilled_by.is_some()
    }

    #[inline(always)]
    fn can_claim(self: CustomerOrder, player_reputation: u32) -> bool {
        self.is_active 
            && self.claimed_by.is_none() 
            && player_reputation >= self.get_required_reputation()
    }

    #[inline(always)]
    fn claim(ref self: CustomerOrder, player: ContractAddress) {
        self.claimed_by = Option::Some(player);
    }

    #[inline(always)]
    fn fulfill(ref self: CustomerOrder, player: ContractAddress) {
        self.fulfilled_by = Option::Some(player);
        self.is_active = false;
    }

    #[inline(always)]
    fn calculate_final_payment(
        self: CustomerOrder,
        potion_quality: u8,
        delivered_on_time: bool
    ) -> u64 {
        let mut payment = self.payment;
        
        if potion_quality >= 90 {
            payment = (payment * 130) / 100;
        } else if potion_quality >= 80 {
            payment = (payment * 115) / 100;
        } else if potion_quality < self.min_quality {
            payment = (payment * 70) / 100;
        }
        
        if !delivered_on_time {
            payment = (payment * 80) / 100; 
        } else if self.priority == OrderPriority::Emergency {
            payment = (payment * 150) / 100; 
        }
        
        payment
    }

    #[inline(always)]
    fn is_high_value(self: CustomerOrder) -> bool {
        self.payment >= 100
    }

    #[inline(always)]
    fn is_noble_customer(self: CustomerOrder) -> bool {
        match self.customer_type {
            CustomerType::Baron
            | CustomerType::Countess
            | CustomerType::Duke
            | CustomerType::King
            | CustomerType::Queen
            | CustomerType::GuildMaster => true,
            _ => false,
        }
    }
}

#[derive(Copy, Drop, Serde, Debug)]
#[dojo::model]
pub struct OrderPool {
    #[key]
    pub day: u64,
    pub total_orders_generated: u32,
    pub orders_claimed: u32,
    pub orders_fulfilled: u32,
    pub orders_expired: u32,
    pub last_refresh: u64,
    pub next_refresh: u64,
}

#[generate_trait]
pub impl OrderPoolImpl of OrderPoolTrait {
    #[inline(always)]
    fn new(day: u64, current_time: u64) -> OrderPool {
        OrderPool {
            day,
            total_orders_generated: 0,
            orders_claimed: 0,
            orders_fulfilled: 0,
            orders_expired: 0,
            last_refresh: current_time,
            next_refresh: current_time + 86400,
        }
    }

    #[inline(always)]
    fn needs_refresh(self: OrderPool, current_time: u64) -> bool {
        current_time >= self.next_refresh
    }

    #[inline(always)]
    fn record_order_generated(ref self: OrderPool) {
        self.total_orders_generated += 1;
    }

    #[inline(always)]
    fn record_order_claimed(ref self: OrderPool) {
        self.orders_claimed += 1;
    }

    #[inline(always)]
    fn record_order_fulfilled(ref self: OrderPool) {
        self.orders_fulfilled += 1;
    }

    #[inline(always)]
    fn record_order_expired(ref self: OrderPool) {
        self.orders_expired += 1;
    }

    #[inline(always)]
    fn get_fulfillment_rate(self: OrderPool) -> u8 {
        if self.orders_claimed == 0 {
            return 0;
        }
        let rate = (self.orders_fulfilled * 100) / self.orders_claimed;
        rate.try_into().unwrap_or(0)
    }
}

#[derive(Copy, Drop, Serde, Debug)]
#[dojo::model]
pub struct CustomerRelationship {
    #[key]
    pub player_id: ContractAddress,
    #[key]
    pub customer_type: CustomerType,
    pub orders_completed: u32,
    pub orders_failed: u32,
    pub loyalty_level: u8,         
    pub preferred_customer: bool,
    pub unlocked_special_orders: bool,
}

#[generate_trait]
pub impl CustomerRelationshipImpl of CustomerRelationshipTrait {
    #[inline(always)]
    fn new(player_id: ContractAddress, customer_type: CustomerType) -> CustomerRelationship {
        CustomerRelationship {
            player_id,
            customer_type,
            orders_completed: 0,
            orders_failed: 0,
            loyalty_level: 0,
            preferred_customer: false,
            unlocked_special_orders: false,
        }
    }

    #[inline(always)]
    fn record_success(ref self: CustomerRelationship) {
        self.orders_completed += 1;
        
        if self.loyalty_level < 100 {
            self.loyalty_level += 5;
            if self.loyalty_level > 100 {
                self.loyalty_level = 100;
            }
        }

        if self.loyalty_level >= 50 && !self.preferred_customer {
            self.preferred_customer = true;
        }
        
        if self.loyalty_level >= 80 && !self.unlocked_special_orders {
            self.unlocked_special_orders = true;
        }
    }

    #[inline(always)]
    fn record_failure(ref self: CustomerRelationship) {
        self.orders_failed += 1;
        
        if self.loyalty_level > 10 {
            self.loyalty_level -= 10;
        } else {
            self.loyalty_level = 0;
        }
    }

    #[inline(always)]
    fn get_loyalty_bonus(self: CustomerRelationship) -> u8 {
        self.loyalty_level / 10
    }
}