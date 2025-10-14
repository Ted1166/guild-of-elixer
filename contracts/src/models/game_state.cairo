use starknet::ContractAddress;

#[derive(Copy, Drop, Serde, Debug)]
#[dojo::model]
pub struct GameState {
    #[key]
    pub game_id: u32,
    pub current_season: Season,
    pub season_start: u64,
    pub day_count: u64,
    pub total_players: u32,
    pub is_active: bool,
    pub last_update: u64,
}

#[derive(Serde, Copy, Drop, Introspect, PartialEq, Debug, DojoStore, Default)]
pub enum Season {
    #[default]
    Spring,
    Summer,
    Autumn,
    Winter,
}

#[generate_trait]
pub impl GameStateImpl of GameStateTrait {
    #[inline(always)]
    fn new(game_id: u32, started_at: u64) -> GameState {
        GameState {
            game_id,
            current_season: Season::Spring,
            season_start: started_at,
            day_count: 0,
            total_players: 0,
            is_active: true,
            last_update: started_at,
        }
    }

    #[inline(always)]
    fn update_day(ref self: GameState, current_time: u64) {
        let days_passed = (current_time - self.season_start) / 86400;
        self.day_count = days_passed;
        self.last_update = current_time;
    }

    #[inline(always)]
    fn should_change_season(self: GameState, current_time: u64) -> bool {
        let days_in_season = (current_time - self.season_start) / 86400;
        days_in_season >= 30
    }

    #[inline(always)]
    fn advance_season(ref self: GameState, current_time: u64) {
        self.current_season = match self.current_season {
            Season::Spring => Season::Summer,
            Season::Summer => Season::Autumn,
            Season::Autumn => Season::Winter,
            Season::Winter => Season::Spring,
        };
        self.season_start = current_time;
    }

    #[inline(always)]
    fn add_player(ref self: GameState) {
        self.total_players += 1;
    }
}

#[derive(Copy, Drop, Serde, Debug)]
#[dojo::model]
pub struct GameConfig {
    #[key]
    pub config_id: u32,
    pub max_lab_level: u8,
    pub max_brewing_slots: u8,
    pub base_brewing_time: u32,
    pub season_duration_days: u32,
    pub order_refresh_interval: u64,
    pub max_apprentices_per_player: u8,
}

#[generate_trait]
pub impl GameConfigImpl of GameConfigTrait {
    #[inline(always)]
    fn default() -> GameConfig {
        GameConfig {
            config_id: 1,
            max_lab_level: 10,
            max_brewing_slots: 4,
            base_brewing_time: 3600,      
            season_duration_days: 30,
            order_refresh_interval: 86400,  
            max_apprentices_per_player: 3,
        }
    }
}

#[derive(Copy, Drop, Serde, Debug)]
#[dojo::model]
pub struct IDCounter {
    #[key]
    pub counter_type: felt252,
    pub current_id: u64,
}

#[generate_trait]
pub impl IDCounterImpl of IDCounterTrait {
    #[inline(always)]
    fn new(counter_type: felt252) -> IDCounter {
        IDCounter {
            counter_type,
            current_id: 1,
        }
    }

    #[inline(always)]
    fn next(ref self: IDCounter) -> u64 {
        let id = self.current_id;
        self.current_id += 1;
        id
    }
}