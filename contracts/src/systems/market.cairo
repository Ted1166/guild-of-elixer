use starknet::ContractAddress;
use dojo::world::{IWorldDispatcher, IWorldDispatcherTrait};
use potion_masters_guild::models::market::{
    MarketListing, MarketListingTrait, MarketTransaction, MarketTransactionTrait, PlayerMarketStats, PlayerMarketStatsTrait
};
use potion_masters_guild::models::potion::{Potion, PotionTrait};
use potion_masters_guild::models::player::{Player, PlayerTrait};
use potion_masters_guild::models::game_state::{IDCounter, IDCounterTrait};

#[dojo::interface]
trait IMarketSystem {
    fn list_potion(ref world: IWorldDispatcher, potion_id: u64, price: u64, duration_hours: u32);
    fn cancel_listing(ref world: IWorldDispatcher, listing_id: u64);
    fn buy_potion(ref world: IWorldDispatcher, listing_id: u64);
    fn get_active_listings(world: @IWorldDispatcher) -> Array<u64>;
}

#[dojo::contract]
mod market_system {
    use super::{IMarketSystem, MarketListing, MarketListingTrait, MarketTransaction};
    use super::{MarketTransactionTrait, PlayerMarketStats, PlayerMarketStatsTrait};
    use super::{Potion, PotionTrait, Player, PlayerTrait, IDCounter, IDCounterTrait};
    use starknet::{ContractAddress, get_caller_address, get_block_timestamp};

    #[abi(embed_v0)]
    impl MarketSystemImpl of IMarketSystem<ContractState> {
        fn list_potion(
            ref world: IWorldDispatcher,
            potion_id: u64,
            price: u64,
            duration_hours: u32
        ) {
            let player_id = get_caller_address();
            let timestamp = get_block_timestamp();
            
            let potion = get!(world, potion_id, (Potion));
            
            assert(potion.creator == player_id, 'Not your potion');
            assert(potion.is_available(), 'Potion not available');
            assert(!potion.is_expired(timestamp), 'Potion expired');
            assert(price > 0, 'Invalid price');
            
            let mut listing_counter = get!(world, 'market_listing', (IDCounter));
            let listing_id = listing_counter.next();
            
            let listing = MarketListingTrait::new(
                listing_id,
                player_id,
                potion_id,
                price,
                timestamp,
                duration_hours
            );
            
            set!(world, (listing, listing_counter));
            
            emit!(world, PotionListed {
                listing_id,
                seller: player_id,
                potion_id,
                price,
                expires_at: listing.expires_at,
            });
        }

        fn cancel_listing(ref world: IWorldDispatcher, listing_id: u64) {
            let player_id = get_caller_address();
            let mut listing = get!(world, listing_id, (MarketListing));
            
            assert(listing.seller == player_id, 'Not your listing');
            assert(listing.is_available(), 'Listing not available');
            
            listing.cancel();
            set!(world, (listing));
            
            emit!(world, ListingCancelled {
                listing_id,
                seller: player_id,
            });
        }

        fn buy_potion(ref world: IWorldDispatcher, listing_id: u64) {
            let buyer_id = get_caller_address();
            let timestamp = get_block_timestamp();
            
            let mut buyer = get!(world, buyer_id, (Player));
            let mut listing = get!(world, listing_id, (MarketListing));
            let mut seller = get!(world, listing.seller, (Player));
            let mut potion = get!(world, listing.potion_id, (Potion));
            
            assert(listing.seller != buyer_id, 'Cannot buy own potion');
            assert(listing.is_available(), 'Listing not available');
            assert(!listing.is_expired(timestamp), 'Listing expired');
            assert(buyer.can_afford(listing.price), 'Insufficient gold');
            
            buyer.spend_gold(listing.price);
            seller.add_gold(listing.price);
            
            potion.mark_as_sold();
            listing.purchase(buyer_id);
            
            let mut seller_stats = get!(world, listing.seller, (PlayerMarketStats));
            if seller_stats.player_id.is_zero() {
                seller_stats = PlayerMarketStatsTrait::new(listing.seller);
            }
            seller_stats.record_sale(listing.price);
            
            let mut buyer_stats = get!(world, buyer_id, (PlayerMarketStats));
            if buyer_stats.player_id.is_zero() {
                buyer_stats = PlayerMarketStatsTrait::new(buyer_id);
            }
            buyer_stats.record_purchase(listing.price);
            
            let mut transaction_counter = get!(world, 'market_transaction', (IDCounter));
            let transaction_id = transaction_counter.next();
            
            let transaction = MarketTransactionTrait::new(
                transaction_id,
                listing.seller,
                buyer_id,
                listing.potion_id,
                listing.price,
                timestamp
            );
            
            set!(world, (
                buyer, 
                seller, 
                potion, 
                listing, 
                seller_stats, 
                buyer_stats, 
                transaction,
                transaction_counter
            ));
            
            emit!(world, PotionSold {
                listing_id,
                transaction_id,
                seller: listing.seller,
                buyer: buyer_id,
                potion_id: listing.potion_id,
                price: listing.price,
            });
        }

        fn get_active_listings(world: @IWorldDispatcher) -> Array<u64> {
            let timestamp = get_block_timestamp();
            let mut active_listings = ArrayTrait::new();
            let listing_counter = get!(world, 'market_listing', (IDCounter));
            
            let start_id = if listing_counter.current_id > 100 {
                listing_counter.current_id - 100
            } else {
                1
            };
            
            let mut id = start_id;
            loop {
                if id >= listing_counter.current_id { break; }
                
                let listing = get!(world, id, (MarketListing));
                if listing.is_available() && !listing.is_expired(timestamp) {
                    active_listings.append(id);
                }
                
                id += 1;
            };
            
            active_listings
        }
    }

    #[event]
    #[derive(Drop, starknet::Event)]
    enum Event {
        PotionListed: PotionListed,
        ListingCancelled: ListingCancelled,
        PotionSold: PotionSold,
    }

    #[derive(Drop, starknet::Event)]
    struct PotionListed {
        listing_id: u64,
        seller: ContractAddress,
        potion_id: u64,
        price: u64,
        expires_at: u64,
    }

    #[derive(Drop, starknet::Event)]
    struct ListingCancelled {
        listing_id: u64,
        seller: ContractAddress,
    }

    #[derive(Drop, starknet::Event)]
    struct PotionSold {
        listing_id: u64,
        transaction_id: u64,
        seller: ContractAddress,
        buyer: ContractAddress,
        potion_id: u64,
        price: u64,
    }
}