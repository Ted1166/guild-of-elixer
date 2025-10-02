use starknet::ContractAddress;
use dojo::world::{IWorldDispatcher, IWorldDispatcherTrait};
use potion_masters_guild::models::apprentice::{
    Apprentice, ApprenticeTrait, ApprenticeType, ApprenticeTask, ApprenticeTaskTrait, TaskType
};
use potion_masters_guild::models::player::{Player, PlayerTrait, PlayerInventory};
use potion_masters_guild::models::game_state::{IDCounter, IDCounterTrait};

#[dojo::interface]
trait IApprenticeSystem {
    fn hire_apprentice(ref world: IWorldDispatcher, name: felt252, apprentice_type: ApprenticeType);
    fn assign_task(ref world: IWorldDispatcher, apprentice_id: u64, task_type: TaskType, target_id: u32);
    fn complete_task(ref world: IWorldDispatcher, task_id: u64);
    fn dismiss_apprentice(ref world: IWorldDispatcher, apprentice_id: u64);
    fn pay_wages(ref world: IWorldDispatcher, apprentice_id: u64);
}

#[dojo::contract]
mod apprentice_system {
    use super::{IApprenticeSystem, Apprentice, ApprenticeTrait, ApprenticeType};
    use super::{ApprenticeTask, ApprenticeTaskTrait, TaskType, Player, PlayerTrait, PlayerInventory};
    use super::{IDCounter, IDCounterTrait};
    use starknet::{ContractAddress, get_caller_address, get_block_timestamp};

    #[abi(embed_v0)]
    impl ApprenticeSystemImpl of IApprenticeSystem<ContractState> {
        fn hire_apprentice(
            ref world: IWorldDispatcher,
            name: felt252,
            apprentice_type: ApprenticeType
        ) {
            let player_id = get_caller_address();
            let timestamp = get_block_timestamp();
            
            let mut player = get!(world, player_id, (Player));
            
            let hiring_cost = 100;
            assert(player.spend_gold(hiring_cost), 'Insufficient gold');
            
            let mut apprentice_counter = get!(world, 'apprentice', (IDCounter));
            let apprentice_id = apprentice_counter.next();
            
            let apprentice = ApprenticeTrait::new(
                apprentice_id,
                player_id,
                name,
                apprentice_type,
                timestamp
            );
            
            set!(world, (apprentice, player, apprentice_counter));
            
            emit!(world, ApprenticeHired {
                player_id,
                apprentice_id,
                name,
                apprentice_type,
            });
        }

        fn assign_task(
            ref world: IWorldDispatcher,
            apprentice_id: u64,
            task_type: TaskType,
            target_id: u32
        ) {
            let player_id = get_caller_address();
            let timestamp = get_block_timestamp();
            
            let apprentice = get!(world, apprentice_id, (Apprentice));
            
            assert(apprentice.owner == player_id, 'Not your apprentice');
            assert(apprentice.is_active, 'Apprentice inactive');
            
            let base_duration = match task_type {
                TaskType::GatherIngredient => 3600,    
                TaskType::ResearchRecipe => 7200,      
                TaskType::SellPotion => 1800,          
                TaskType::BrewPotion => 5400,          
                TaskType::GuardLaboratory => 14400,    
            };
            
            let efficiency_modifier = 100 + apprentice.efficiency.into();
            let actual_duration = (base_duration * 100) / efficiency_modifier;
            
            let mut task_counter = get!(world, 'apprentice_task', (IDCounter));
            let task_id = task_counter.next();
            
            let task = ApprenticeTaskTrait::new(
                task_id,
                apprentice_id,
                player_id,
                task_type,
                target_id,
                timestamp,
                actual_duration
            );
            
            set!(world, (task, task_counter));
            
            emit!(world, TaskAssigned {
                player_id,
                apprentice_id,
                task_id,
                task_type,
                completion_time: task.completion_time,
            });
        }

        fn complete_task(ref world: IWorldDispatcher, task_id: u64) {
            let player_id = get_caller_address();
            let timestamp = get_block_timestamp();
            
            let mut task = get!(world, task_id, (ApprenticeTask));
            let mut apprentice = get!(world, task.apprentice_id, (Apprentice));
            
            assert(task.player_id == player_id, 'Not your task');
            assert(task.is_ready(timestamp), 'Task not ready');
            
            match task.task_type {
                TaskType::GatherIngredient => {
                    let quantity = 2 + (apprentice.level / 2).into();
                    let mut inventory = get!(world, (player_id, task.target_id), (PlayerInventory));
                    inventory.add(quantity);
                    set!(world, (inventory));
                },
                TaskType::ResearchRecipe => {
                },
                TaskType::SellPotion => {
                    let mut player = get!(world, player_id, (Player));
                    player.add_gold(50);
                    set!(world, (player));
                },
                _ => {}
            }
            
            apprentice.add_experience(10);
            apprentice.adjust_loyalty(1);
            
            task.complete();
            
            set!(world, (task, apprentice));
            
            emit!(world, TaskCompleted {
                player_id,
                apprentice_id: task.apprentice_id,
                task_id,
                task_type: task.task_type,
            });
        }

        fn dismiss_apprentice(ref world: IWorldDispatcher, apprentice_id: u64) {
            let player_id = get_caller_address();
            let mut apprentice = get!(world, apprentice_id, (Apprentice));
            
            assert(apprentice.owner == player_id, 'Not your apprentice');
            assert(apprentice.is_active, 'Already dismissed');
            
            apprentice.dismiss();
            set!(world, (apprentice));
            
            emit!(world, ApprenticeDismissed {
                player_id,
                apprentice_id,
            });
        }

        fn pay_wages(ref world: IWorldDispatcher, apprentice_id: u64) {
            let player_id = get_caller_address();
            
            let mut player = get!(world, player_id, (Player));
            let mut apprentice = get!(world, apprentice_id, (Apprentice));
            
            assert(apprentice.owner == player_id, 'Not your apprentice');
            assert(apprentice.is_active, 'Apprentice inactive');
            
            let wages = apprentice.daily_wage;
            assert(player.spend_gold(wages), 'Cannot afford wages');
            
            apprentice.adjust_loyalty(5);
            
            set!(world, (player, apprentice));
            
            emit!(world, WagesPaid {
                player_id,
                apprentice_id,
                amount: wages,
            });
        }
    }

    #[event]
    #[derive(Drop, starknet::Event)]
    enum Event {
        ApprenticeHired: ApprenticeHired,
        TaskAssigned: TaskAssigned,
        TaskCompleted: TaskCompleted,
        ApprenticeDismissed: ApprenticeDismissed,
        WagesPaid: WagesPaid,
    }

    #[derive(Drop, starknet::Event)]
    struct ApprenticeHired {
        player_id: ContractAddress,
        apprentice_id: u64,
        name: felt252,
        apprentice_type: ApprenticeType,
    }

    #[derive(Drop, starknet::Event)]
    struct TaskAssigned {
        player_id: ContractAddress,
        apprentice_id: u64,
        task_id: u64,
        task_type: TaskType,
        completion_time: u64,
    }

    #[derive(Drop, starknet::Event)]
    struct TaskCompleted {
        player_id: ContractAddress,
        apprentice_id: u64,
        task_id: u64,
        task_type: TaskType,
    }

    #[derive(Drop, starknet::Event)]
    struct ApprenticeDismissed {
        player_id: ContractAddress,
        apprentice_id: u64,
    }

    #[derive(Drop, starknet::Event)]
    struct WagesPaid {
        player_id: ContractAddress,
        apprentice_id: u64,
        amount: u64,
    }
}