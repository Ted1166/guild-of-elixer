use starknet::ContractAddress;

#[derive(Copy, Drop, Serde, Debug)]
#[dojo::model]
pub struct Guild {
    #[key]
    pub guild_id: u32,
    pub name: felt252,
    pub total_members: u32,
    pub total_reputation: u64,
    pub treasury: u64,
    pub guild_level: u8,
    pub founded_at: u64,
}

#[generate_trait]
pub impl GuildImpl of GuildTrait {
    #[inline(always)]
    fn new(guild_id: u32, name: felt252, founded_at: u64) -> Guild {
        Guild {
            guild_id,
            name,
            total_members: 0,
            total_reputation: 0,
            treasury: 0,
            guild_level: 1,
            founded_at,
        }
    }

    #[inline(always)]
    fn add_member(ref self: Guild) {
        self.total_members += 1;
    }

    #[inline(always)]
    fn add_reputation(ref self: Guild, amount: u64) {
        self.total_reputation += amount;
        self.check_level_up();
    }

    #[inline(always)]
    fn add_to_treasury(ref self: Guild, amount: u64) {
        self.treasury += amount;
    }

    #[inline(always)]
    fn check_level_up(ref self: Guild) {
        let new_level = if self.total_reputation >= 100000 {
            10
        } else if self.total_reputation >= 50000 {
            9
        } else if self.total_reputation >= 25000 {
            8
        } else if self.total_reputation >= 12500 {
            7
        } else if self.total_reputation >= 6000 {
            6
        } else if self.total_reputation >= 3000 {
            5
        } else if self.total_reputation >= 1500 {
            4
        } else if self.total_reputation >= 750 {
            3
        } else if self.total_reputation >= 300 {
            2
        } else {
            1
        };

        if new_level > self.guild_level {
            self.guild_level = new_level;
        }
    }
}

#[derive(Copy, Drop, Serde, Debug)]
#[dojo::model]
pub struct GuildMembership {
    #[key]
    pub player_id: ContractAddress,
    pub guild_id: u32,
    pub joined_at: u64,
    pub contribution_points: u32,
    pub member_rank: MemberRank,
}

#[derive(Serde, Copy, Drop, Introspect, PartialEq, Debug, DojoStore, Default)]
pub enum MemberRank {
    #[default]
    Initiate,
    Member,
    Veteran,
    Elder,
    Master,
}

#[generate_trait]
pub impl GuildMembershipImpl of GuildMembershipTrait {
    #[inline(always)]
    fn new(player_id: ContractAddress, guild_id: u32, joined_at: u64) -> GuildMembership {
        GuildMembership {
            player_id,
            guild_id,
            joined_at,
            contribution_points: 0,
            member_rank: MemberRank::Initiate,
        }
    }

    #[inline(always)]
    fn add_contribution(ref self: GuildMembership, points: u32) {
        self.contribution_points += points;
        self.update_rank();
    }

    #[inline(always)]
    fn update_rank(ref self: GuildMembership) {
        self.member_rank = if self.contribution_points >= 5000 {
            MemberRank::Master
        } else if self.contribution_points >= 2000 {
            MemberRank::Elder
        } else if self.contribution_points >= 800 {
            MemberRank::Veteran
        } else if self.contribution_points >= 200 {
            MemberRank::Member
        } else {
            MemberRank::Initiate
        };
    }

    #[inline(always)]
    fn get_rank_benefits(self: GuildMembership) -> u8 {
        match self.member_rank {
            MemberRank::Initiate => 0,
            MemberRank::Member => 5,
            MemberRank::Veteran => 10,
            MemberRank::Elder => 15,
            MemberRank::Master => 25,
        }
    }
}

#[derive(Copy, Drop, Serde, Debug)]
#[dojo::model]
pub struct GuildAchievement {
    #[key]
    pub guild_id: u32,
    #[key]
    pub achievement_id: u32,
    pub name: felt252,
    pub unlocked: bool,
    pub unlocked_at: u64,
    pub progress: u32,
    pub target: u32,
}

#[generate_trait]
pub impl GuildAchievementImpl of GuildAchievementTrait {
    #[inline(always)]
    fn new(
        guild_id: u32,
        achievement_id: u32,
        name: felt252,
        target: u32,
    ) -> GuildAchievement {
        GuildAchievement {
            guild_id,
            achievement_id,
            name,
            unlocked: false,
            unlocked_at: 0,
            progress: 0,
            target,
        }
    }

    #[inline(always)]
    fn add_progress(ref self: GuildAchievement, amount: u32, timestamp: u64) {
        if !self.unlocked {
            self.progress += amount;
            if self.progress >= self.target {
                self.unlocked = true;
                self.unlocked_at = timestamp;
            }
        }
    }

    #[inline(always)]
    fn is_complete(self: GuildAchievement) -> bool {
        self.unlocked
    }
}

#[derive(Copy, Drop, Serde, Debug)]
#[dojo::model]
pub struct GameStats {
    #[key]
    pub stat_id: u32,
    pub total_players: u32,
    pub total_potions_brewed: u64,
    pub total_orders_completed: u64,
    pub total_gold_earned: u64,
    pub legendary_potions_created: u32,
    pub total_experiments: u64,
    pub successful_experiments: u64,
}

#[generate_trait]
pub impl GameStatsImpl of GameStatsTrait {
    #[inline(always)]
    fn new() -> GameStats {
        GameStats {
            stat_id: 1,
            total_players: 0,
            total_potions_brewed: 0,
            total_orders_completed: 0,
            total_gold_earned: 0,
            legendary_potions_created: 0,
            total_experiments: 0,
            successful_experiments: 0,
        }
    }

    #[inline(always)]
    fn record_player(ref self: GameStats) {
        self.total_players += 1;
    }

    #[inline(always)]
    fn record_potion(ref self: GameStats, is_legendary: bool) {
        self.total_potions_brewed += 1;
        if is_legendary {
            self.legendary_potions_created += 1;
        }
    }

    #[inline(always)]
    fn record_order(ref self: GameStats, gold: u64) {
        self.total_orders_completed += 1;
        self.total_gold_earned += gold;
    }

    #[inline(always)]
    fn record_experiment(ref self: GameStats, success: bool) {
        self.total_experiments += 1;
        if success {
            self.successful_experiments += 1;
        }
    }

    #[inline(always)]
    fn get_experiment_success_rate(self: GameStats) -> u8 {
        if self.total_experiments == 0 {
            return 0;
        }
        let rate = (self.successful_experiments * 100) / self.total_experiments;
        rate.try_into().unwrap_or(0)
    }
}