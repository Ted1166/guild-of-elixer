use starknet::ContractAddress;
use dojo::world::{IWorldDispatcher, IWorldDispatcherTrait};
use potion_masters_guild::models::guild::{
    Guild, GuildTrait, GuildMembership, GuildMembershipTrait, MemberRank
};
use potion_masters_guild::models::player::{Player, PlayerTrait};

#[dojo::interface]
trait IGuildSystem {
    fn join_guild(ref world: IWorldDispatcher);
    fn contribute_to_guild(ref world: IWorldDispatcher, gold: u64, reputation: u32);
    fn get_guild_info(world: @IWorldDispatcher) -> Guild;
    fn get_membership(world: @IWorldDispatcher, player_id: ContractAddress) -> GuildMembership;
}

#[dojo::contract]
mod guild_system {
    use super::{IGuildSystem, Guild, GuildTrait, GuildMembership, GuildMembershipTrait, MemberRank};
    use super::{Player, PlayerTrait};
    use starknet::{ContractAddress, get_caller_address, get_block_timestamp};

    #[abi(embed_v0)]
    impl GuildSystemImpl of IGuildSystem<ContractState> {
        fn join_guild(ref world: IWorldDispatcher) {
            let player_id = get_caller_address();
            let timestamp = get_block_timestamp();
            
            let player = get!(world, player_id, (Player));
            let existing_membership = get!(world, player_id, (GuildMembership));
            let mut guild = get!(world, 1, (Guild));
            
            assert(existing_membership.player_id.is_zero(), 'Already in guild');
            assert(player.reputation >= 10, 'Need 10 reputation');
            
            let membership = GuildMembershipTrait::new(player_id, 1, timestamp);
            guild.add_member();
            
            set!(world, (membership, guild));
            
            emit!(world, PlayerJoinedGuild {
                player_id,
                guild_id: 1,
                timestamp,
            });
        }

        fn contribute_to_guild(ref world: IWorldDispatcher, gold: u64, reputation: u32) {
            let player_id = get_caller_address();
            
            let mut player = get!(world, player_id, (Player));
            let mut guild = get!(world, 1, (Guild));
            let mut membership = get!(world, player_id, (GuildMembership));
            
            assert(membership.guild_id == 1, 'Not in guild');
            
            if gold > 0 {
                assert(player.spend_gold(gold), 'Insufficient gold');
                guild.add_to_treasury(gold);
            }
            
            if reputation > 0 {
                let contribution_points = reputation;
                membership.add_contribution(contribution_points);
                guild.add_reputation(reputation.into());
            }
            
            set!(world, (player, guild, membership));
            
            emit!(world, GuildContribution {
                player_id,
                gold_contributed: gold,
                reputation_contributed: reputation,
            });
        }

        fn get_guild_info(world: @IWorldDispatcher) -> Guild {
            get!(world, 1, (Guild))
        }

        fn get_membership(world: @IWorldDispatcher, player_id: ContractAddress) -> GuildMembership {
            get!(world, player_id, (GuildMembership))
        }
    }

    #[event]
    #[derive(Drop, starknet::Event)]
    enum Event {
        PlayerJoinedGuild: PlayerJoinedGuild,
        GuildContribution: GuildContribution,
    }

    #[derive(Drop, starknet::Event)]
    struct PlayerJoinedGuild {
        player_id: ContractAddress,
        guild_id: u32,
        timestamp: u64,
    }

    #[derive(Drop, starknet::Event)]
    struct GuildContribution {
        player_id: ContractAddress,
        gold_contributed: u64,
        reputation_contributed: u32,
    }
}