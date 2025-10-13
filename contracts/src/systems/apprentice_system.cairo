use starknet::ContractAddress;
use guild_of_elixer::models::apprentice::{
    Apprentice, ApprenticeTrait, ApprenticeType, ApprenticeTask, ApprenticeTaskTrait, TaskType
};
use guild_of_elixer::models::player::{Player, PlayerTrait, PlayerInventory, PlayerInventoryTrait};
use guild_of_elixer::models::game_state::{IDCounter, IDCounterTrait};

#[starknet::interface]
trait IApprenticeSystem<T> {
    fn hire_apprentice(ref self: T, name: felt252, apprentice_type: ApprenticeType);
    fn assign_task(ref self: T, apprentice_id: u64, task_type: TaskType, target_id: u32);
    fn complete_task(ref self: T, task_id: u64);
    fn dismiss_apprentice(ref self: T, apprentice_id: u64);
    fn pay_wages(ref self: T, apprentice_id: u64);
}

#[dojo::contract]
mod apprentice_system {
    use super::{IApprenticeSystem, Apprentice, ApprenticeTrait, ApprenticeType};
    use super::{ApprenticeTask, ApprenticeTaskTrait, TaskType, Player, PlayerTrait, PlayerInventory, PlayerInventoryTrait};
    use super::{IDCounter, IDCounterTrait};
    use starknet::{ContractAddress, get_caller_address, get_block_timestamp};
    use dojo::model::ModelStorage;
    use starknet::event::EventEmitter;

    #[event]
    #[derive(Drop, starknet::Event)]
    pub enum Event {
        ApprenticeHired: ApprenticeHired,
        TaskAssigned: TaskAssigned,
        TaskCompleted: TaskCompleted,
        ApprenticeDismissed: ApprenticeDismissed,
        WagesPaid: WagesPaid,
    }

    #[derive(Drop, starknet::Event)]
    pub struct ApprenticeHired {
        #[key]
        pub player_id: ContractAddress,
        pub apprentice_id: u64,
        pub name: felt252,
        pub apprentice_type: ApprenticeType,
    }

    #[derive(Drop, starknet::Event)]
    pub struct TaskAssigned {
        #[key]
        pub player_id: ContractAddress,
        pub apprentice_id: u64,
        pub task_id: u64,
        pub task_type: TaskType,
        pub completion_time: u64,
    }

    #[derive(Drop, starknet::Event)]
    pub struct TaskCompleted {
        #[key]
        pub player_id: ContractAddress,
        pub apprentice_id: u64,
        pub task_id: u64,
        pub task_type: TaskType,
    }

    #[derive(Drop, starknet::Event)]
    pub struct ApprenticeDismissed {
        #[key]
        pub player_id: ContractAddress,
        pub apprentice_id: u64,
    }

    #[derive(Drop, starknet::Event)]
    pub struct WagesPaid {
        #[key]
        pub player_id: ContractAddress,
        pub apprentice_id: u64,
        pub amount: u64,
    }

    #[abi(embed_v0)]
    impl ApprenticeSystemImpl of IApprenticeSystem<ContractState> {
        fn hire_apprentice(
            ref self: ContractState,
            name: felt252,
            apprentice_type: ApprenticeType
        ) {
            let mut world = self.world_default();
            let player_id = get_caller_address();
            let timestamp = get_block_timestamp();

            let mut player: Player = world.read_model(player_id);

            let hiring_cost = 100;
            assert!(player.spend_gold(hiring_cost), "Insufficient gold");

            let mut apprentice_counter: IDCounter = world.read_model('apprentice');
            let apprentice_id = IDCounterTrait::next(ref apprentice_counter);

            let apprentice = ApprenticeTrait::new(
                apprentice_id,
                player_id,
                name,
                apprentice_type,
                timestamp
            );

            world.write_model(@apprentice);
            world.write_model(@player);
            world.write_model(@apprentice_counter);

            self.emit(Event::ApprenticeHired(
                ApprenticeHired {
                    player_id,
                    apprentice_id,
                    name,
                    apprentice_type,
                }
            ));
        }

        fn assign_task(
            ref self: ContractState,
            apprentice_id: u64,
            task_type: TaskType,
            target_id: u32
        ) {
            let mut world = self.world_default();
            let player_id = get_caller_address();
            let timestamp = get_block_timestamp();

            let apprentice: Apprentice = world.read_model(apprentice_id);

            assert!(apprentice.owner == player_id, "Not your apprentice");
            assert!(apprentice.is_active, "Apprentice inactive");

            let base_duration = match task_type {
                TaskType::GatherIngredient => 3600,    
                TaskType::ResearchRecipe => 7200,      
                TaskType::SellPotion => 1800,          
                TaskType::BrewPotion => 5400,          
                TaskType::GuardLaboratory => 14400,    
            };

            let efficiency_modifier = 100 + apprentice.efficiency.into();
            let actual_duration = (base_duration * 100) / efficiency_modifier;

            let mut task_counter: IDCounter = world.read_model('apprentice_task');
            let task_id = IDCounterTrait::next(ref task_counter);

            let task = ApprenticeTaskTrait::new(
                task_id,
                apprentice_id,
                player_id,
                task_type,
                target_id,
                timestamp,
                actual_duration
            );

            world.write_model(@task);
            world.write_model(@task_counter);

            self.emit(Event::TaskAssigned(
                TaskAssigned {
                    player_id,
                    apprentice_id,
                    task_id,
                    task_type,
                    completion_time: task.completion_time,
                }
            ));
        }

        fn complete_task(ref self: ContractState, task_id: u64) {
            let mut world = self.world_default();
            let player_id = get_caller_address();
            let timestamp = get_block_timestamp();

            let mut task: ApprenticeTask = world.read_model(task_id);
            let mut apprentice: Apprentice = world.read_model(task.apprentice_id);

            assert!(task.player_id == player_id, "Not your task");
            assert!(task.is_ready(timestamp), "Task not ready");

            match task.task_type {
                TaskType::GatherIngredient => {
                    let quantity = 2 + (apprentice.level / 2).into();
                    let mut inventory: PlayerInventory = world.read_model((player_id, task.target_id));
                    PlayerInventoryTrait::add(ref inventory, quantity);
                    world.write_model(@inventory);
                },
                TaskType::ResearchRecipe => {
                    // Research logic here
                },
                TaskType::SellPotion => {
                    let mut player: Player = world.read_model(player_id);
                    player.add_gold(50);
                    world.write_model(@player);
                },
                _ => {}
            }

            apprentice.add_experience(10);
            apprentice.adjust_loyalty(1);
            task.complete();

            world.write_model(@task);
            world.write_model(@apprentice);

            self.emit(Event::TaskCompleted(
                TaskCompleted {
                    player_id,
                    apprentice_id: task.apprentice_id,
                    task_id,
                    task_type: task.task_type,
                }
            ));
        }

        fn dismiss_apprentice(ref self: ContractState, apprentice_id: u64) {
            let mut world = self.world_default();
            let player_id = get_caller_address();
            
            let mut apprentice: Apprentice = world.read_model(apprentice_id);

            assert!(apprentice.owner == player_id, "Not your apprentice");
            assert!(apprentice.is_active, "Already dismissed");

            apprentice.dismiss();
            world.write_model(@apprentice);

            self.emit(Event::ApprenticeDismissed(
                ApprenticeDismissed {
                    player_id,
                    apprentice_id,
                }
            ));
        }

        fn pay_wages(ref self: ContractState, apprentice_id: u64) {
            let mut world = self.world_default();
            let player_id = get_caller_address();

            let mut player: Player = world.read_model(player_id);
            let mut apprentice: Apprentice = world.read_model(apprentice_id);

            assert!(apprentice.owner == player_id, "Not your apprentice");
            assert!(apprentice.is_active, "Apprentice inactive");

            let wages = apprentice.daily_wage;
            assert!(player.spend_gold(wages), "Cannot afford wages");

            apprentice.adjust_loyalty(5);

            world.write_model(@player);
            world.write_model(@apprentice);

            self.emit(Event::WagesPaid(
                WagesPaid {
                    player_id,
                    apprentice_id,
                    amount: wages,
                }
            ));
        }
    }

    #[generate_trait]
    impl InternalImpl of InternalTrait {
        fn world_default(self: @ContractState) -> dojo::world::WorldStorage {
            self.world(@"guild_of_elixer")
        }
    }
}