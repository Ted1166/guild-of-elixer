use starknet::ContractAddress;
use guild_of_elixer::models::market::{
    MarketListing, MarketListingTrait, MarketTransaction, MarketTransactionTrait, 
    PlayerMarketStats, PlayerMarketStatsTrait
};
use guild_of_elixer::models::potion::{Potion, PotionTrait};
use guild_of_elixer::models::player::{Player, PlayerTrait};
use guild_of_elixer::models::game_state::{IDCounter, IDCounterTrait};

#[starknet::interface]
trait IMarketSystem<T> {
    fn list_potion(ref self: T, potion_id: u64, price: u64, duration_hours: u32);
    fn cancel_listing(ref self: T, listing_id: u64);
    fn buy_potion(ref self: T, listing_id: u64);
    fn get_active_listings(self: @T) -> Array<u64>;
}

#[dojo::contract]
mod market_system {
    use super::{IMarketSystem, MarketListing, MarketListingTrait, MarketTransaction};
    use super::{MarketTransactionTrait, PlayerMarketStats, PlayerMarketStatsTrait};
    use super::{Potion, PotionTrait, Player, PlayerTrait, IDCounter, IDCounterTrait};
    use starknet::{ContractAddress, get_caller_address, get_block_timestamp};
    use dojo::model::ModelStorage;
    use core::num::traits::Zero;
    use starknet::event::EventEmitter;

    #[event]
    #[derive(Drop, starknet::Event)]
    pub enum Event {
        PotionListed: PotionListed,
        ListingCancelled: ListingCancelled,
        PotionSold: PotionSold,
    }

    #[derive(Drop, starknet::Event)]
    pub struct PotionListed {
        #[key]
        pub listing_id: u64,
        pub seller: ContractAddress,
        pub potion_id: u64,
        pub price: u64,
        pub expires_at: u64,
    }

    #[derive(Drop, starknet::Event)]
    pub struct ListingCancelled {
        #[key]
        pub listing_id: u64,
        pub seller: ContractAddress,
    }

    #[derive(Drop, starknet::Event)]
    pub struct PotionSold {
        #[key]
        pub listing_id: u64,
        pub transaction_id: u64,
        pub seller: ContractAddress,
        pub buyer: ContractAddress,
        pub potion_id: u64,
        pub price: u64,
    }

    #[abi(embed_v0)]
    impl MarketSystemImpl of IMarketSystem<ContractState> {
        fn list_potion(
            ref self: ContractState,
            potion_id: u64,
            price: u64,
            duration_hours: u32
        ) {
            let mut world = self.world_default();
            let player_id = get_caller_address();
            let timestamp = get_block_timestamp();
            
            let potion: Potion = world.read_model(potion_id);
            
            assert!(potion.creator == player_id, "Not your potion");
            assert!(potion.is_available(), "Potion not available");
            assert!(!potion.is_expired(timestamp), "Potion expired");
            assert!(price > 0, "Invalid price");
            
            let mut listing_counter: IDCounter = world.read_model('market_listing');
            let listing_id = IDCounterTrait::next(ref listing_counter);
            
            let listing = MarketListingTrait::new(
                listing_id,
                player_id,
                potion_id,
                price,
                timestamp,
                duration_hours
            );
            
            world.write_model(@listing);
            world.write_model(@listing_counter);
            
            self.emit(Event::PotionListed(
                PotionListed {
                    listing_id,
                    seller: player_id,
                    potion_id,
                    price,
                    expires_at: listing.expires_at,
                }
            ));
        }

        fn cancel_listing(ref self: ContractState, listing_id: u64) {
            let mut world = self.world_default();
            let player_id = get_caller_address();
            
            let mut listing: MarketListing = world.read_model(listing_id);
            
            assert!(listing.seller == player_id, "Not your listing");
            assert!(listing.is_available(), "Listing not available");
            
            listing.cancel();
            world.write_model(@listing);
            
            self.emit(Event::ListingCancelled(
                ListingCancelled {
                    listing_id,
                    seller: player_id,
                }
            ));
        }

        fn buy_potion(ref self: ContractState, listing_id: u64) {
            let mut world = self.world_default();
            let buyer_id = get_caller_address();
            let timestamp = get_block_timestamp();
            
            let mut buyer: Player = world.read_model(buyer_id);
            let mut listing: MarketListing = world.read_model(listing_id);
            let mut seller: Player = world.read_model(listing.seller);
            let mut potion: Potion = world.read_model(listing.potion_id);
            
            assert!(listing.seller != buyer_id, "Cannot buy own potion");
            assert!(listing.is_available(), "Listing not available");
            assert!(!listing.is_expired(timestamp), "Listing expired");
            assert!(buyer.can_afford(listing.price), "Insufficient gold");
            
            buyer.spend_gold(listing.price);
            seller.add_gold(listing.price);
            
            potion.mark_as_sold();
            listing.purchase(buyer_id);
            
            let mut seller_stats: PlayerMarketStats = world.read_model(listing.seller);
            if seller_stats.player_id.is_zero() {
                seller_stats = PlayerMarketStatsTrait::new(listing.seller);
            }
            seller_stats.record_sale(listing.price);
            
            let mut buyer_stats: PlayerMarketStats = world.read_model(buyer_id);
            if buyer_stats.player_id.is_zero() {
                buyer_stats = PlayerMarketStatsTrait::new(buyer_id);
            }
            buyer_stats.record_purchase(listing.price);
            
            let mut transaction_counter: IDCounter = world.read_model('market_transaction');
            let transaction_id = IDCounterTrait::next(ref transaction_counter);
            
            let transaction = MarketTransactionTrait::new(
                transaction_id,
                listing.seller,
                buyer_id,
                listing.potion_id,
                listing.price,
                timestamp
            );
            
            world.write_model(@buyer);
            world.write_model(@seller);
            world.write_model(@potion);
            world.write_model(@listing);
            world.write_model(@seller_stats);
            world.write_model(@buyer_stats);
            world.write_model(@transaction);
            world.write_model(@transaction_counter);
            
            self.emit(Event::PotionSold(
                PotionSold {
                    listing_id,
                    transaction_id,
                    seller: listing.seller,
                    buyer: buyer_id,
                    potion_id: listing.potion_id,
                    price: listing.price,
                }
            ));
        }

        fn get_active_listings(self: @ContractState) -> Array<u64> {
            let world = self.world_default();
            let timestamp = get_block_timestamp();
            let mut active_listings = ArrayTrait::new();
            
            let listing_counter: IDCounter = world.read_model('market_listing');
            
            let start_id = if listing_counter.current_id > 100 {
                listing_counter.current_id - 100
            } else {
                1
            };
            
            let mut id = start_id;
            loop {
                if id >= listing_counter.current_id { break; }
                
                let listing: MarketListing = world.read_model(id);
                if listing.is_available() && !listing.is_expired(timestamp) {
                    active_listings.append(id);
                }
                
                id += 1;
            };
            
            active_listings
        }
    }

    #[generate_trait]
    impl InternalImpl of InternalTrait {
        fn world_default(self: @ContractState) -> dojo::world::WorldStorage {
            self.world(@"guild_of_elixer")
        }
    }
}