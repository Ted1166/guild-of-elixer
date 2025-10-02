use starknet::ContractAddress;

/// Marketplace listing for potions
#[derive(Copy, Drop, Serde, Debug)]
#[dojo::model]
pub struct MarketListing {
    #[key]
    pub listing_id: u64,
    pub seller: ContractAddress,
    pub potion_id: u64,
    pub price: u64,
    pub listed_at: u64,
    pub expires_at: u64,
    pub is_active: bool,
    pub buyer: Option<ContractAddress>,
}

#[generate_trait]
pub impl MarketListingImpl of MarketListingTrait {
    #[inline(always)]
    fn new(
        listing_id: u64,
        seller: ContractAddress,
        potion_id: u64,
        price: u64,
        listed_at: u64,
        duration_hours: u32,
    ) -> MarketListing {
        let expires_at = listed_at + (duration_hours.into() * 3600);
        
        MarketListing {
            listing_id,
            seller,
            potion_id,
            price,
            listed_at,
            expires_at,
            is_active: true,
            buyer: Option::None,
        }
    }

    #[inline(always)]
    fn is_expired(self: MarketListing, current_time: u64) -> bool {
        current_time >= self.expires_at
    }

    #[inline(always)]
    fn is_available(self: MarketListing) -> bool {
        self.is_active && self.buyer.is_none()
    }

    #[inline(always)]
    fn purchase(ref self: MarketListing, buyer: ContractAddress) {
        self.buyer = Option::Some(buyer);
        self.is_active = false;
    }

    #[inline(always)]
    fn cancel(ref self: MarketListing) {
        self.is_active = false;
    }
}

/// Market transaction history
#[derive(Copy, Drop, Serde, Debug)]
#[dojo::model]
pub struct MarketTransaction {
    #[key]
    pub transaction_id: u64,
    pub seller: ContractAddress,
    pub buyer: ContractAddress,
    pub potion_id: u64,
    pub price: u64,
    pub timestamp: u64,
}

#[generate_trait]
pub impl MarketTransactionImpl of MarketTransactionTrait {
    #[inline(always)]
    fn new(
        transaction_id: u64,
        seller: ContractAddress,
        buyer: ContractAddress,
        potion_id: u64,
        price: u64,
        timestamp: u64,
    ) -> MarketTransaction {
        MarketTransaction {
            transaction_id,
            seller,
            buyer,
            potion_id,
            price,
            timestamp,
        }
    }
}

/// Player's market statistics
#[derive(Copy, Drop, Serde, Debug)]
#[dojo::model]
pub struct PlayerMarketStats {
    #[key]
    pub player_id: ContractAddress,
    pub total_sales: u32,
    pub total_purchases: u32,
    pub gold_earned_from_sales: u64,
    pub gold_spent_on_purchases: u64,
    pub average_sale_price: u64,
    pub highest_sale_price: u64,
}

#[generate_trait]
pub impl PlayerMarketStatsImpl of PlayerMarketStatsTrait {
    #[inline(always)]
    fn new(player_id: ContractAddress) -> PlayerMarketStats {
        PlayerMarketStats {
            player_id,
            total_sales: 0,
            total_purchases: 0,
            gold_earned_from_sales: 0,
            gold_spent_on_purchases: 0,
            average_sale_price: 0,
            highest_sale_price: 0,
        }
    }

    #[inline(always)]
    fn record_sale(ref self: PlayerMarketStats, price: u64) {
        self.total_sales += 1;
        self.gold_earned_from_sales += price;
        
        if price > self.highest_sale_price {
            self.highest_sale_price = price;
        }
        
        self.average_sale_price = self.gold_earned_from_sales / self.total_sales.into();
    }

    #[inline(always)]
    fn record_purchase(ref self: PlayerMarketStats, price: u64) {
        self.total_purchases += 1;
        self.gold_spent_on_purchases += price;
    }

    #[inline(always)]
    fn get_profit(self: PlayerMarketStats) -> u64 {
        if self.gold_earned_from_sales > self.gold_spent_on_purchases {
            self.gold_earned_from_sales - self.gold_spent_on_purchases
        } else {
            0
        }
    }
}