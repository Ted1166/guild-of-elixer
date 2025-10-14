import { usePlayerContext } from "../contexts/PlayerContext";
import { Crown, Coins, TrendingUp, Sparkles, Zap } from "lucide-react";
import { motion } from "framer-motion";
import { useState, useEffect } from "react";

const RANKS = [
  { name: "Novice", minRep: 0, color: "from-gray-400 to-gray-600", icon: "🧪" },
  { name: "Apprentice", minRep: 100, color: "from-blue-400 to-blue-600", icon: "⚗️" },
  { name: "Adept", minRep: 250, color: "from-purple-400 to-purple-600", icon: "🔮" },
  { name: "Expert", minRep: 500, color: "from-pink-400 to-pink-600", icon: "✨" },
  { name: "Master", minRep: 1000, color: "from-yellow-400 to-orange-600", icon: "👑" },
];

export const PlayerInfo = () => {
  const { player, loading } = usePlayerContext();
  const [prevRep, setPrevRep] = useState(0);

  useEffect(() => {
    if (player?.reputation) {
      setPrevRep(player.reputation);
    }
  }, [player?.reputation]);

  if (loading) {
    return (
      <div className="p-6 bg-black/40 backdrop-blur rounded-lg border border-purple-500/20">
        <div className="flex items-center gap-3">
          <motion.div
            animate={{ rotate: 360 }}
            transition={{ repeat: Infinity, duration: 1, ease: "linear" }}
          >
            <Sparkles className="w-6 h-6 text-purple-400" />
          </motion.div>
          <span className="text-purple-300">Loading player data...</span>
        </div>
      </div>
    );
  }

  if (!player) return null;

  // Get current rank
  const currentRankIndex = RANKS.findIndex(
    (rank, index) =>
      player.reputation >= rank.minRep &&
      (index === RANKS.length - 1 || player.reputation < RANKS[index + 1].minRep)
  );
  const currentRank = RANKS[currentRankIndex];
  const nextRank = RANKS[currentRankIndex + 1];

  // Calculate progress to next rank
  const progressPercent = nextRank
    ? ((player.reputation - currentRank.minRep) / (nextRank.minRep - currentRank.minRep)) * 100
    : 100;

  const repGained = player.reputation - prevRep;

  return (
    <motion.div
      initial={{ opacity: 0, y: -20 }}
      animate={{ opacity: 1, y: 0 }}
      className="p-6 bg-gradient-to-br from-black/50 to-purple-900/20 backdrop-blur rounded-xl border border-purple-500/30 shadow-2xl relative overflow-hidden"
    >
      {/* Animated background gradient */}
      <motion.div
        className="absolute inset-0 bg-gradient-to-r from-purple-500/10 via-pink-500/10 to-purple-500/10"
        animate={{
          x: ["-100%", "100%"],
        }}
        transition={{
          duration: 3,
          repeat: Infinity,
          ease: "linear",
        }}
      />

      {/* Floating particles */}
      <div className="absolute inset-0 overflow-hidden pointer-events-none">
        {[...Array(6)].map((_, i) => (
          <motion.div
            key={i}
            className="absolute w-1 h-1 bg-purple-400/40 rounded-full"
            initial={{ x: Math.random() * 100 + "%", y: "100%" }}
            animate={{
              y: "-10%",
              opacity: [0, 1, 0],
            }}
            transition={{
              duration: 4 + Math.random() * 2,
              repeat: Infinity,
              delay: Math.random() * 2,
            }}
          />
        ))}
      </div>

      <div className="relative z-10">
        <div className="flex items-start justify-between mb-4">
          {/* Rank Section */}
          <div className="flex items-center gap-4">
            <motion.div
              whileHover={{ scale: 1.1, rotate: 5 }}
              className={`w-16 h-16 rounded-full bg-gradient-to-br ${currentRank.color} flex items-center justify-center text-3xl shadow-lg shadow-purple-500/50`}
            >
              {currentRank.icon}
            </motion.div>
            <div>
              <div className="flex items-center gap-2 mb-1">
                <Crown className="w-5 h-5 text-yellow-400" />
                <span className="text-purple-300 text-sm font-semibold">Rank:</span>
                <span className={`text-lg font-bold bg-gradient-to-r ${currentRank.color} bg-clip-text text-transparent`}>
                  {currentRank.name}
                </span>
              </div>

              {/* Reputation progress */}
              {nextRank && (
                <div className="space-y-1">
                  <div className="flex items-center gap-2 text-xs">
                    <TrendingUp className="w-3 h-3 text-blue-400" />
                    <span className="text-purple-400">
                      {player.reputation}/{nextRank.minRep} to {nextRank.name}
                    </span>
                  </div>
                  <div className="w-48 h-2 bg-black/30 rounded-full overflow-hidden">
                    <motion.div
                      className={`h-full bg-gradient-to-r ${nextRank.color}`}
                      initial={{ width: 0 }}
                      animate={{ width: `${progressPercent}%` }}
                      transition={{ duration: 1, ease: "easeOut" }}
                    />
                  </div>
                </div>
              )}

              {/* Max rank indicator */}
              {!nextRank && (
                <div className="flex items-center gap-2 mt-1">
                  <Zap className="w-4 h-4 text-yellow-400" />
                  <span className="text-yellow-300 text-sm font-semibold">
                    Maximum Rank Achieved!
                  </span>
                </div>
              )}
            </div>
          </div>

          {/* Stats */}
          <div className="flex gap-3">
            {/* Gold */}
            <motion.div
              key={player.gold} // Re-animate on change
              initial={{ scale: 1.2 }}
              animate={{ scale: 1 }}
              whileHover={{ scale: 1.05, y: -2 }}
              className="px-4 py-2 bg-yellow-500/10 rounded-lg border border-yellow-500/30 flex items-center gap-2"
            >
              <motion.div
                animate={{ rotate: [0, 360] }}
                transition={{ duration: 3, repeat: Infinity, ease: "linear" }}
              >
                <Coins className="w-5 h-5 text-yellow-400" />
              </motion.div>
              <div className="text-left">
                <p className="text-xs text-yellow-400/70 font-semibold">Gold</p>
                <p className="text-lg font-bold text-yellow-300">{player.gold}</p>
              </div>
            </motion.div>

            {/* Reputation */}
            <motion.div
              key={player.reputation} // Re-animate on change
              initial={{ scale: 1.2 }}
              animate={{ scale: 1 }}
              whileHover={{ scale: 1.05, y: -2 }}
              className="px-4 py-2 bg-blue-500/10 rounded-lg border border-blue-500/30 flex items-center gap-2"
            >
              <TrendingUp className="w-5 h-5 text-blue-400" />
              <div className="text-left">
                <p className="text-xs text-blue-400/70 font-semibold">Reputation</p>
                <div className="flex items-center gap-2">
                  <p className="text-lg font-bold text-blue-300">{player.reputation}</p>
                  {repGained > 0 && (
                    <motion.span
                      initial={{ opacity: 0, y: -10, scale: 0.5 }}
                      animate={{ opacity: 1, y: 0, scale: 1 }}
                      exit={{ opacity: 0, y: -20 }}
                      className="text-xs text-green-400 font-bold"
                    >
                      +{repGained}
                    </motion.span>
                  )}
                </div>
              </div>
            </motion.div>
          </div>
        </div>
      </div>
    </motion.div>
  );
};