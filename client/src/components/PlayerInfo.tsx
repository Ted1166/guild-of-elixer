import { usePlayer } from "../hooks/usePlayer";
import { Coins, Crown, TrendingUp } from "lucide-react";

export const PlayerInfo = () => {
  const { player, loading } = usePlayer();

  if (loading || !player) {
    return (
      <div className="p-4 bg-black/40 backdrop-blur rounded-lg border border-purple-500/20">
        <p className="text-white">Loading player data...</p>
      </div>
    );
  }

  const rankNames = ["Novice", "Apprentice", "Adept", "Expert", "Master", "Grand Master"];

  return (
    <div className="p-6 bg-black/40 backdrop-blur rounded-lg border border-purple-500/20">
      <div className="flex items-center justify-between">
        <div>
          <h2 className="text-2xl font-bold text-white mb-2">Your Guild Status</h2>
          <div className="space-y-2">
            <div className="flex items-center gap-2 text-purple-200">
              <Crown className="w-5 h-5 text-yellow-400" />
              <span className="font-semibold">Rank:</span>
              <span>{rankNames[player.guild_rank - 1] || "Novice"}</span>
            </div>
            <div className="flex items-center gap-2 text-purple-200">
              <Coins className="w-5 h-5 text-yellow-400" />
              <span className="font-semibold">Gold:</span>
              <span>{player.gold}</span>
            </div>
            <div className="flex items-center gap-2 text-purple-200">
              <TrendingUp className="w-5 h-5 text-blue-400" />
              <span className="font-semibold">Reputation:</span>
              <span>{player.reputation}</span>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};