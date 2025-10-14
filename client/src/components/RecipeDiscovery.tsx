import { useState } from "react";
import { motion } from "framer-motion";
import { Sparkles, Beaker, Lock, CheckCircle } from "lucide-react";
import { useBrewing } from "../hooks/useBrewing";
import { usePlayerContext } from "../contexts/PlayerContext";
import ConfettiExplosion from "react-confetti-explosion";

export const RecipeDiscovery = () => {
  const { recipes, discoverRecipe } = useBrewing();
  const { player, spendGold, updateReputation } = usePlayerContext();
  const [discovering, setDiscovering] = useState(false);
  const [showSuccess, setShowSuccess] = useState(false);
  const [discoveredRecipe, setDiscoveredRecipe] = useState<string>("");

  const lockedRecipes = recipes.filter(r => !r.discovered);

  const handleDiscover = async (recipeId: number) => {
    const recipe = recipes.find(r => r.id === recipeId);
    if (!recipe) return;

    const cost = recipe.tier * 100; // Tier 1 = 100 gold, Tier 2 = 200, etc.

    if (!spendGold(cost)) {
      alert("Not enough gold!");
      return;
    }

    setDiscovering(true);

    // Simulate discovery process
    await new Promise(resolve => setTimeout(resolve, 2000));

    discoverRecipe(recipeId);
    updateReputation(recipe.tier * 20); // Bonus reputation
    
    setDiscoveredRecipe(recipe.name);
    setShowSuccess(true);
    setDiscovering(false);

    setTimeout(() => {
      setShowSuccess(false);
      setDiscoveredRecipe("");
    }, 3000);
  };

  return (
    <div className="p-6 bg-black/40 backdrop-blur rounded-lg border border-purple-500/20 relative overflow-hidden">
      {showSuccess && (
        <div className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 z-50">
          <ConfettiExplosion
            force={0.6}
            duration={3000}
            particleCount={80}
            width={800}
          />
        </div>
      )}

      <div className="relative z-10">
        <h2 className="text-2xl font-bold text-white mb-6 flex items-center gap-2">
          <Beaker className="w-6 h-6" />
          Recipe Discovery Lab
        </h2>

        {showSuccess && (
          <motion.div
            initial={{ opacity: 0, scale: 0.8 }}
            animate={{ opacity: 1, scale: 1 }}
            exit={{ opacity: 0 }}
            className="mb-6 p-6 bg-gradient-to-r from-green-900/50 to-emerald-900/50 rounded-xl border border-green-500/30 text-center"
          >
            <CheckCircle className="w-12 h-12 text-green-400 mx-auto mb-3" />
            <h3 className="text-2xl font-bold text-white mb-2">
              Recipe Discovered!
            </h3>
            <p className="text-green-300">
              You've learned how to brew <span className="font-bold">{discoveredRecipe}</span>!
            </p>
          </motion.div>
        )}

        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          {lockedRecipes.length === 0 ? (
            <div className="col-span-2 text-center py-12">
              <Sparkles className="w-16 h-16 text-purple-400 mx-auto mb-4" />
              <p className="text-purple-300 text-lg">
                All recipes discovered! You're a true master!
              </p>
            </div>
          ) : (
            lockedRecipes.map((recipe, index) => {
              const cost = recipe.tier * 100;
              const canAfford = player && player.gold >= cost;

              return (
                <motion.div
                  key={recipe.id}
                  initial={{ opacity: 0, y: 20 }}
                  animate={{ opacity: 1, y: 0 }}
                  transition={{ delay: index * 0.1 }}
                  className="p-5 bg-black/30 rounded-xl border border-purple-500/20 relative overflow-hidden"
                >
                  <div className="absolute inset-0 bg-gradient-to-br from-purple-500/10 to-pink-500/10" />
                  
                  <div className="relative z-10">
                    <div className="flex items-center gap-3 mb-4">
                      <Lock className="w-8 h-8 text-gray-400" />
                      <div>
                        <h3 className="text-xl font-bold text-gray-400">
                          ??? Mysterious Recipe ???
                        </h3>
                        <div className="inline-block mt-1 text-xs px-3 py-1 rounded-full bg-gradient-to-r from-purple-600 to-pink-600 text-white font-semibold">
                          Tier {recipe.tier}
                        </div>
                      </div>
                    </div>

                    <p className="text-purple-300 text-sm mb-4">
                      Unlock this {recipe.tier === 1 ? "basic" : recipe.tier === 2 ? "advanced" : "legendary"} recipe to expand your brewing capabilities!
                    </p>

                    <div className="flex items-center justify-between">
                      <div className="flex items-center gap-2 text-yellow-300">
                        <Sparkles className="w-5 h-5" />
                        <span className="font-bold">{cost} Gold</span>
                      </div>

                      <motion.button
                        whileHover={canAfford ? { scale: 1.05 } : {}}
                        whileTap={canAfford ? { scale: 0.95 } : {}}
                        onClick={() => handleDiscover(recipe.id)}
                        disabled={!canAfford || discovering}
                        className={`px-4 py-2 rounded-lg font-bold transition-all ${
                          canAfford && !discovering
                            ? "bg-gradient-to-r from-purple-600 to-pink-600 hover:from-purple-700 hover:to-pink-700 text-white"
                            : "bg-gray-700 text-gray-400 cursor-not-allowed"
                        }`}
                      >
                        {discovering ? "Discovering..." : "Discover"}
                      </motion.button>
                    </div>
                  </div>
                </motion.div>
              );
            })
          )}
        </div>
      </div>
    </div>
  );
};