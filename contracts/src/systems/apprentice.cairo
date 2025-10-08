use starknet::ContractAddress;
use dojo::world::IWorldDispatcher;
use array::ArrayTrait;
use guild_of_elixer::models::apprentice::{
    Apprentice, ApprenticeTrait, ApprenticeType, ApprenticeTask, ApprenticeTaskTrait, TaskType
};
use guild_of_elixer::models::player::{Player, PlayerTrait, PlayerInventory};
use guild_of_elixer::models::game_state::{IDCounter, IDCounterTrait};
use starknet::{get_caller_address, get_block_timestamp};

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
    use super::IApprenticeSystem;
use starknet::ContractAddress;
use super::{IWorldDispatcher, Apprentice, ApprenticeTrait, ApprenticeType};
    use super::{ApprenticeTask, ApprenticeTaskTrait, TaskType, Player, PlayerTrait, PlayerInventory};
    use super::{IDCounter, IDCounterTrait};
    use super::array::ArrayTrait;
    use starknet::{get_caller_address, get_block_timestamp};
    use core::starknet::selector;

    #[abi(embed_v0)]
    impl ApprenticeSystemImpl of IApprenticeSystem {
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

            // create the apprentice binding (not underscore) so we can reference fields if needed
            let mut apprentice = ApprenticeTrait::new(
                apprentice_id,
                player_id,
                name,
                apprentice_type,
                timestamp
            );

            set!(world, (apprentice, player, apprentice_counter));

            // Build event: indexed keys and data values
            let selector = selector!("ApprenticeHired");

            let mut keys = ArrayTrait::<felt252>::new();
            // index by player address
            keys.append(player_id.0);

            let mut values = ArrayTrait::<felt252>::new();
            values.append(apprentice_id.into());
            values.append(name);
            // enums -> convert to small int (u8) then into felt252
            values.append(apprentice_type.into());

            world.emit_event(selector, keys.span(), values.span());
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

            // create the task with a binding so we can read completion_time
            let mut task = ApprenticeTaskTrait::new(
                task_id,
                apprentice_id,
                player_id,
                task_type,
                target_id,
                timestamp,
                actual_duration
            );

            set!(world, (task, task_counter));

            // Event: TaskAssigned
            let selector = selector!("TaskAssigned");
            let mut keys = ArrayTrait::<felt252>::new();
            keys.append(player_id.0);

            let mut values = ArrayTrait::<felt252>::new();
            values.append(apprentice_id.into());
            values.append(task_id.into());
            values.append(task_type.into());
            values.append(task.completion_time.into());

            world.emit_event(selector, keys.span(), values.span());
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

            // Event: TaskCompleted
            let selector = selector!("TaskCompleted");
            let mut keys = ArrayTrait::<felt252>::new();
            keys.append(player_id.0);

            let mut values = ArrayTrait::<felt252>::new();
            values.append(task.apprentice_id.into());
            values.append(task_id.into());
            values.append(task.task_type.into());

            world.emit_event(selector, keys.span(), values.span());
        }

        fn dismiss_apprentice(ref world: IWorldDispatcher, apprentice_id: u64) {
            let player_id = get_caller_address();
            let mut apprentice = get!(world, apprentice_id, (Apprentice));

            assert(apprentice.owner == player_id, 'Not your apprentice');
            assert(apprentice.is_active, 'Already dismissed');

            apprentice.dismiss();
            set!(world, (apprentice));

            let selector = selector!("ApprenticeDismissed");
            let mut keys = ArrayTrait::<felt252>::new();
            keys.append(player_id.0);

            let mut values = ArrayTrait::<felt252>::new();
            values.append(apprentice_id.into());

            world.emit_event(selector, keys.span(), values.span());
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

            let selector = selector!("WagesPaid");
            let mut keys = ArrayTrait::<felt252>::new();
            keys.append(player_id.0);

            let mut values = ArrayTrait::<felt252>::new();
            values.append(apprentice_id.into());
            values.append(wages.into());

            world.emit_event(selector, keys.span(), values.span());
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
