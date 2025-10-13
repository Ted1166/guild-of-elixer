use starknet::ContractAddress;
use guild_of_elixer::models::customer_order::{
    CustomerOrder, CustomerOrderTrait, CustomerType, OrderPriority, OrderPool, OrderPoolTrait
};
use guild_of_elixer::models::player::{Player, PlayerTrait};
use guild_of_elixer::models::potion::{Potion, PotionTrait};
use guild_of_elixer::models::game_state::{IDCounter, IDCounterTrait};

#[starknet::interface]
trait IOrderSystem<T> {
    fn generate_daily_orders(ref self: T);
    fn claim_order(ref self: T, order_id: u64);
    fn fulfill_order(ref self: T, order_id: u64, potion_id: u64);
    fn get_available_orders(self: @T, player_id: ContractAddress) -> Array<u64>;
}

#[dojo::contract]
mod order_system {
    use super::{IOrderSystem, CustomerOrder, CustomerOrderTrait, CustomerType, OrderPriority};
    use super::{OrderPool, OrderPoolTrait, Player, PlayerTrait, Potion, PotionTrait};
    use super::{IDCounter, IDCounterTrait};
    use starknet::{ContractAddress, get_caller_address, get_block_timestamp};
    use guild_of_elixer::utils::random::get_pseudo_random;
    use dojo::model::ModelStorage;

    #[event]
    #[derive(Drop, starknet::Event)]
    pub enum Event {
        DailyOrdersGenerated: DailyOrdersGenerated,
        OrderClaimed: OrderClaimed,
        OrderFulfilled: OrderFulfilled,
    }

    #[derive(Drop, starknet::Event)]
    pub struct DailyOrdersGenerated {
        #[key]
        pub day: u64,
        pub order_count: u32,
        pub timestamp: u64,
    }

    #[derive(Drop, starknet::Event)]
    pub struct OrderClaimed {
        #[key]
        pub order_id: u64,
        pub player_id: ContractAddress,
        pub deadline: u64,
    }

    #[derive(Drop, starknet::Event)]
    pub struct OrderFulfilled {
        #[key]
        pub order_id: u64,
        pub player_id: ContractAddress,
        pub potion_id: u64,
        pub payment: u64,
        pub reputation_gained: u8,
        pub on_time: bool,
    }

    #[abi(embed_v0)]
    impl OrderSystemImpl of IOrderSystem<ContractState> {
        fn generate_daily_orders(ref self: ContractState) {
            let mut world = self.world_default();
            let timestamp = get_block_timestamp();
            let current_day = timestamp / 86400;
            
            let mut pool: OrderPool = world.read_model(current_day);
            
            if pool.day == current_day && pool.total_orders_generated > 0 {
                return;
            }
            
            if pool.day != current_day {
                pool = OrderPoolTrait::new(current_day, timestamp);
            }
            
            let seed = timestamp.into();
            let order_count = 5 + (get_pseudo_random(seed, 0) % 4).try_into().unwrap();
            
            let mut order_counter: IDCounter = world.read_model('customer_order');
            
            let mut i: u32 = 0;
            loop {
                if i >= order_count { break; }
                
                let order_id = IDCounterTrait::next(ref order_counter);
                let order = self._generate_order(
                    order_id,
                    seed,
                    i,
                    timestamp
                );
                
                pool.record_order_generated();
                world.write_model(@order);
                
                i += 1;
            };
            
            world.write_model(@pool);
            world.write_model(@order_counter);
            
            self.emit(Event::DailyOrdersGenerated(
                DailyOrdersGenerated {
                    day: current_day,
                    order_count,
                    timestamp,
                }
            ));
        }

        fn claim_order(ref self: ContractState, order_id: u64) {
            let mut world = self.world_default();
            let player_id = get_caller_address();
            let timestamp = get_block_timestamp();
            
            let player: Player = world.read_model(player_id);
            let mut order: CustomerOrder = world.read_model(order_id);
            let current_day = timestamp / 86400;
            let mut pool: OrderPool = world.read_model(current_day);
            
            assert!(order.can_claim(player.reputation), "Insufficient reputation");
            assert!(!order.is_expired(timestamp), "Order expired");
            
            order.claim(player_id);
            pool.record_order_claimed();
            
            world.write_model(@order);
            world.write_model(@pool);
            
            self.emit(Event::OrderClaimed(
                OrderClaimed {
                    order_id,
                    player_id,
                    deadline: order.deadline,
                }
            ));
        }

        fn fulfill_order(ref self: ContractState, order_id: u64, potion_id: u64) {
            let mut world = self.world_default();
            let player_id = get_caller_address();
            let timestamp = get_block_timestamp();
            
            let mut player: Player = world.read_model(player_id);
            let mut order: CustomerOrder = world.read_model(order_id);
            let mut potion: Potion = world.read_model(potion_id);
            let current_day = timestamp / 86400;
            let mut pool: OrderPool = world.read_model(current_day);
            
            assert!(order.claimed_by == Option::Some(player_id), "Order not claimed by you");
            assert!(potion.creator == player_id, "Not your potion");
            assert!(potion.is_available(), "Potion not available");
            assert!(potion.recipe_name == order.potion_required, "Wrong potion type");
            assert!(!potion.is_expired(timestamp), "Potion expired");
            assert!(potion.quality >= order.min_quality, "Quality too low");
            
            let delivered_on_time = !order.is_expired(timestamp);
            let final_payment = order.calculate_final_payment(
                potion.quality,
                delivered_on_time
            );
            
            player.add_gold(final_payment);
            player.add_reputation(order.reputation_reward.into());
            player.record_order_completion();
            
            order.fulfill(player_id);
            potion.mark_as_consumed();
            pool.record_order_fulfilled();
            
            world.write_model(@player);
            world.write_model(@order);
            world.write_model(@potion);
            world.write_model(@pool);
            
            self.emit(Event::OrderFulfilled(
                OrderFulfilled {
                    order_id,
                    player_id,
                    potion_id,
                    payment: final_payment,
                    reputation_gained: order.reputation_reward,
                    on_time: delivered_on_time,
                }
            ));
        }

        fn get_available_orders(
            self: @ContractState,
            player_id: ContractAddress
        ) -> Array<u64> {
            let world = self.world_default();
            let player: Player = world.read_model(player_id);
            let timestamp = get_block_timestamp();
            let current_day = timestamp / 86400;
            let _pool: OrderPool = world.read_model(current_day);
            
            let mut available = ArrayTrait::new();
            let order_counter: IDCounter = world.read_model('customer_order');
            
            let start_id = if order_counter.current_id > 100 {
                order_counter.current_id - 100
            } else {
                1
            };
            
            let mut id = start_id;
            loop {
                if id >= order_counter.current_id { break; }
                
                let order: CustomerOrder = world.read_model(id);
                
                if order.is_available() 
                    && !order.is_expired(timestamp)
                    && order.can_claim(player.reputation) {
                    available.append(id);
                }
                
                id += 1;
            };
            
            available
        }
    }

    #[generate_trait]
    impl InternalImpl of InternalTrait {
        fn world_default(self: @ContractState) -> dojo::world::WorldStorage {
            self.world(@"guild_of_elixer")
        }

        fn _generate_order(
            ref self: ContractState,
            order_id: u64,
            seed: u256,
            index: u32,
            timestamp: u64
        ) -> CustomerOrder {
            let random_val = get_pseudo_random(seed, index.into());
            
            let tier_roll: u8 = (random_val % 100).try_into().unwrap();
            let customer_type = if tier_roll < 60_u8 {
                self._get_common_customer(random_val)
            } else if tier_roll < 85_u8 {
                self._get_professional_customer(random_val)
            } else if tier_roll < 95_u8 {
                self._get_noble_customer(random_val)
            } else {
                self._get_royal_customer(random_val)
            };
            
            let (payment, reputation, deadline_hours, priority, min_quality) = 
                self._get_order_params(customer_type);
            
            let customer_name = self._generate_customer_name(random_val);
            let potion_required = self._get_required_potion(customer_type, random_val);
            
            CustomerOrderTrait::new(
                order_id,
                customer_type,
                customer_name,
                potion_required,
                1, 
                min_quality,
                payment,
                reputation,
                timestamp,
                deadline_hours,
                priority
            )
        }

        fn _get_common_customer(ref self: ContractState, seed: u256) -> CustomerType {
            let value: u8 = (seed % 3).try_into().unwrap();
            match value {
                0 => CustomerType::Villager,
                1 => CustomerType::Farmer,
                _ => CustomerType::Merchant,
            }
        }

        fn _get_professional_customer(ref self: ContractState, seed: u256) -> CustomerType {
            let value: u8 = (seed % 4).try_into().unwrap();
            match value {
                0 => CustomerType::Knight,
                1 => CustomerType::Healer,
                2 => CustomerType::Scholar,
                _ => CustomerType::Explorer,
            }
        }

        fn _get_noble_customer(ref self: ContractState, seed: u256) -> CustomerType {
            let value: u8 = (seed % 3).try_into().unwrap();
            match value {
                0 => CustomerType::Baron,
                1 => CustomerType::Countess,
                _ => CustomerType::Duke,
            }
        }

        fn _get_royal_customer(ref self: ContractState, seed: u256) -> CustomerType {
            let value: u8 = (seed % 3).try_into().unwrap();
            match value {
                0 => CustomerType::King,
                1 => CustomerType::Queen,
                _ => CustomerType::GuildMaster,
            }
        }

        fn _get_order_params(ref self: ContractState, customer_type: CustomerType
        ) -> (u64, u8, u32, OrderPriority, u8) {
            match customer_type {
                CustomerType::Villager => (20, 1, 72, OrderPriority::Normal, 30),
                CustomerType::Farmer => (25, 2, 72, OrderPriority::Low, 30),
                CustomerType::Merchant => (35, 2, 48, OrderPriority::Normal, 40),
                CustomerType::Knight => (90, 5, 24, OrderPriority::High, 60),
                CustomerType::Healer => (70, 4, 36, OrderPriority::High, 55),
                CustomerType::Scholar => (80, 4, 48, OrderPriority::Normal, 50),
                CustomerType::Explorer => (85, 5, 36, OrderPriority::Normal, 55),
                CustomerType::Baron => (180, 8, 24, OrderPriority::High, 70),
                CustomerType::Countess => (200, 9, 24, OrderPriority::High, 75),
                CustomerType::Duke => (300, 12, 18, OrderPriority::Urgent, 80),
                CustomerType::King => (600, 20, 12, OrderPriority::Emergency, 85),
                CustomerType::Queen => (550, 18, 12, OrderPriority::Emergency, 85),
                CustomerType::GuildMaster => (800, 25, 12, OrderPriority::Emergency, 90),
            }
        }

        fn _generate_customer_name(ref self: ContractState, seed: u256) -> felt252 {
            let value: u8 = (seed % 10).try_into().unwrap();
            match value {
                0 => 'Aldric',
                1 => 'Beatrice',
                2 => 'Cedric',
                3 => 'Delilah',
                4 => 'Edmund',
                5 => 'Fiona',
                6 => 'Gareth',
                7 => 'Helena',
                8 => 'Ivan',
                _ => 'Josephine',
            }
        }

        fn _get_required_potion(
            ref self: ContractState,
            customer_type: CustomerType,
            seed: u256
        ) -> felt252 {
            match customer_type {
                CustomerType::Villager | CustomerType::Healer => 'healing_potion',
                CustomerType::Farmer => 'growth_elixir',
                CustomerType::Merchant => 'energy_tonic',
                CustomerType::Knight => 'strength_brew',
                CustomerType::Scholar => 'focus_serum',
                CustomerType::Explorer => 'endurance_draft',
                CustomerType::Baron => 'beauty_essence',
                CustomerType::Countess => 'youth_elixir',
                CustomerType::Duke => 'rare_antidote',
                CustomerType::King => 'legendary_elixir',
                CustomerType::Queen => 'immortality_draft',
                CustomerType::GuildMaster => 'grand_panacea',
            }
        }
    }
}