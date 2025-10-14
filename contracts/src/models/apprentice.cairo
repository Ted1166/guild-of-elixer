use starknet::ContractAddress;

#[derive(Copy, Drop, Serde, Debug)]
#[dojo::model]
pub struct Apprentice {
    #[key]
    pub apprentice_id: u64,
    pub owner: ContractAddress,
    pub name: felt252,
    pub apprentice_type: ApprenticeType,
    pub level: u8,
    pub experience: u32,
    pub efficiency: u8,          
    pub loyalty: u8,              
    pub daily_wage: u64,
    pub hired_at: u64,
    pub is_active: bool,
}

#[derive(Serde, Copy, Drop, Introspect, PartialEq, Debug, DojoStore, Default)]
pub enum ApprenticeType {
    #[default]
    Gatherer,      
    Researcher,    
    Trader,        
    Brewer,        
    Guard,         
}

#[generate_trait]
pub impl ApprenticeImpl of ApprenticeTrait {
    #[inline(always)]
    fn new(
        apprentice_id: u64,
        owner: ContractAddress,
        name: felt252,
        apprentice_type: ApprenticeType,
        hired_at: u64,
    ) -> Apprentice {
        let daily_wage = match apprentice_type {
            ApprenticeType::Gatherer => 10,
            ApprenticeType::Researcher => 15,
            ApprenticeType::Trader => 12,
            ApprenticeType::Brewer => 20,
            ApprenticeType::Guard => 8,
        };

        Apprentice {
            apprentice_id,
            owner,
            name,
            apprentice_type,
            level: 1,
            experience: 0,
            efficiency: 30,
            loyalty: 50,
            daily_wage,
            hired_at,
            is_active: true,
        }
    }

    #[inline(always)]
    fn add_experience(ref self: Apprentice, amount: u32) {
        self.experience += amount;
        self.check_level_up();
    }

    #[inline(always)]
    fn check_level_up(ref self: Apprentice) {
        let required_exp = (self.level.into() * 100);
        if self.experience >= required_exp && self.level < 10 {
            self.level += 1;
            
            if self.efficiency < 100 {
                self.efficiency += 5;
                if self.efficiency > 100 {
                    self.efficiency = 100;
                }
            }
        }
    }

    #[inline(always)]
    fn adjust_loyalty(ref self: Apprentice, change: i8) {
        if change > 0 {
            let new_loyalty = self.loyalty + change.try_into().unwrap();
            self.loyalty = if new_loyalty > 100 { 100 } else { new_loyalty };
        } else {
            let decrease: u8 = (-change).try_into().unwrap();
            if self.loyalty > decrease {
                self.loyalty -= decrease;
            } else {
                self.loyalty = 0;
            }
        }
    }

    #[inline(always)]
    fn get_work_modifier(self: Apprentice) -> u8 {
        let base = self.efficiency;
        let loyalty_bonus = self.loyalty / 10;
        let level_bonus = self.level * 2;
        
        let total = base + loyalty_bonus + level_bonus;
        if total > 150 {
            150
        } else {
            total
        }
    }

    #[inline(always)]
    fn might_quit(self: Apprentice) -> bool {
        self.loyalty < 20
    }

    #[inline(always)]
    fn dismiss(ref self: Apprentice) {
        self.is_active = false;
    }

    #[inline(always)]
    fn get_gathering_bonus(self: Apprentice) -> u8 {
        if self.apprentice_type == ApprenticeType::Gatherer {
            self.level * 5
        } else {
            0
        }
    }

    #[inline(always)]
    fn get_research_bonus(self: Apprentice) -> u8 {
        if self.apprentice_type == ApprenticeType::Researcher {
            self.level * 3
        } else {
            0
        }
    }

    #[inline(always)]
    fn get_trading_discount(self: Apprentice) -> u8 {
        if self.apprentice_type == ApprenticeType::Trader {
            self.level * 2
        } else {
            0
        }
    }

    #[inline(always)]
    fn get_brewing_bonus(self: Apprentice) -> u8 {
        if self.apprentice_type == ApprenticeType::Brewer {
            self.level * 4
        } else {
            0
        }
    }
}

#[derive(Copy, Drop, Serde, Debug)]
#[dojo::model]
pub struct ApprenticeTask {
    #[key]
    pub task_id: u64,
    pub apprentice_id: u64,
    pub player_id: ContractAddress,
    pub task_type: TaskType,
    pub target_id: u32,           
    pub started_at: u64,
    pub completion_time: u64,
    pub is_complete: bool,
}

#[derive(Serde, Copy, Drop, Introspect, PartialEq, Debug, DojoStore, Default)]
pub enum TaskType {
    #[default]
    GatherIngredient,
    ResearchRecipe,
    SellPotion,
    BrewPotion,
    GuardLaboratory,
}

#[generate_trait]
pub impl ApprenticeTaskImpl of ApprenticeTaskTrait {
    #[inline(always)]
    fn new(
        task_id: u64,
        apprentice_id: u64,
        player_id: ContractAddress,
        task_type: TaskType,
        target_id: u32,
        started_at: u64,
        duration: u32,
    ) -> ApprenticeTask {
        ApprenticeTask {
            task_id,
            apprentice_id,
            player_id,
            task_type,
            target_id,
            started_at,
            completion_time: started_at + duration.into(),
            is_complete: false,
        }
    }

    #[inline(always)]
    fn is_ready(self: ApprenticeTask, current_time: u64) -> bool {
        current_time >= self.completion_time && !self.is_complete
    }

    #[inline(always)]
    fn complete(ref self: ApprenticeTask) {
        self.is_complete = true;
    }

    #[inline(always)]
    fn time_remaining(self: ApprenticeTask, current_time: u64) -> u64 {
        if current_time >= self.completion_time {
            0
        } else {
            self.completion_time - current_time
        }
    }
}