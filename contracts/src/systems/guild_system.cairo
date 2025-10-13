use starknet::ContractAddress;
use guild_of_elixer::models::guild::{Guild, GuildTrait, GuildMembership, GuildMembershipTrait};
use guild_of_elixer::models::player::{Player, PlayerTrait};

#[starknet::interface]
trait IGuildSystem<T> {
    fn join_guild(ref self: T);
    fn contribute_to_guild(ref self: T, gold: u64, reputation: u32);
    fn get_guild_info(self: @T) -> Guild;
    fn get_membership(self: @T, player_id: ContractAddress) -> GuildMembership;
}

#[dojo::contract]
mod guild_system {
    use super::{IGuildSystem, Guild, GuildTrait, GuildMembership, GuildMembershipTrait};
    use super::{Player, PlayerTrait};
    use starknet::{ContractAddress, get_caller_address, get_block_timestamp};
    use dojo::model::ModelStorage;
    use starknet::event::EventEmitter;
    use core::num::traits::Zero;

    #[event]
    #[derive(Drop, starknet::Event)]
    pub enum Event {
        PlayerJoinedGuild: PlayerJoinedGuild,
        GuildContribution: GuildContribution,
    }

    #[derive(Drop, starknet::Event)]
    pub struct PlayerJoinedGuild {
        #[key]
        pub player_id: ContractAddress,
        pub guild_id: u32,
        pub timestamp: u64,
    }

    #[derive(Drop, starknet::Event)]
    pub struct GuildContribution {
        #[key]
        pub player_id: ContractAddress,
        pub gold_contributed: u64,
        pub reputation_contributed: u32,
    }

    #[abi(embed_v0)]
    impl GuildSystemImpl of IGuildSystem<ContractState> {
        fn join_guild(ref self: ContractState) {
            let mut world = self.world_default();
            
            let player_id = get_caller_address();
            let timestamp = get_block_timestamp();
            
            let player: Player = world.read_model(player_id);
            let existing_membership: GuildMembership = world.read_model(player_id);
            let mut guild: Guild = world.read_model(1);
            
            assert!(existing_membership.player_id.is_zero(), "Already in guild");
            assert!(player.reputation >= 10, "Need 10 reputation");
            
            let membership = GuildMembershipTrait::new(player_id, 1, timestamp);
            guild.add_member();
            
            world.write_model(@membership);
            world.write_model(@guild);
            
            self.emit(Event::PlayerJoinedGuild(
                PlayerJoinedGuild {
                    player_id,
                    guild_id: 1,
                    timestamp,
                }
            ));
        }

        fn contribute_to_guild(ref self: ContractState, gold: u64, reputation: u32) {
            let mut world = self.world_default();
            
            let player_id = get_caller_address();
            
            let mut player: Player = world.read_model(player_id);
            let mut guild: Guild = world.read_model(1);
            let mut membership: GuildMembership = world.read_model(player_id);
            
            assert!(membership.guild_id == 1, "Not in guild");
            
            if gold > 0 {
                assert!(player.spend_gold(gold), "Insufficient gold");
                guild.add_to_treasury(gold);
            }
            
            if reputation > 0 {
                let contribution_points = reputation;
                membership.add_contribution(contribution_points);
                guild.add_reputation(reputation.into());
            }
            
            world.write_model(@player);
            world.write_model(@guild);
            world.write_model(@membership);
            
            self.emit(Event::GuildContribution(
                GuildContribution {
                    player_id,
                    gold_contributed: gold,
                    reputation_contributed: reputation,
                }
            ));
        }

        fn get_guild_info(self: @ContractState) -> Guild {
            let world = self.world_default();
            world.read_model(1)
        }

        fn get_membership(self: @ContractState, player_id: ContractAddress) -> GuildMembership {
            let world = self.world_default();
            world.read_model(player_id)
        }
    }

    #[generate_trait]
    impl InternalImpl of InternalTrait {
        fn world_default(self: @ContractState) -> dojo::world::WorldStorage {
            self.world(@"guild_of_elixer")
        }
    }
}