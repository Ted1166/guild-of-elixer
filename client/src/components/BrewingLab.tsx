import { useBrewing } from "../hooks/useBrewing";
import { Beaker, Loader2, Lock, Sparkles, Flame, Droplet, ShoppingCart, AlertCircle } from "lucide-react";
import { motion, AnimatePresence } from "framer-motion";
import { useState } from "react";
import ConfettiExplosion from "react-confetti-explosion";

interface BrewingLabProps {
  onSwitchToMarket?: () => void; // Optional callback to switch tabs
}

export const BrewingLab = ({ onSwitchToMarket }: BrewingLabProps) => {
  const { recipes, ingredients, brewing, brewPotion } = useBrewing();
  const [selectedRecipe, setSelectedRecipe] = useState<number | null>(null);
  const [showSuccess, setShowSuccess] = useState(false);
  const [brewingRecipeId, setBrewingRecipeId] = useState<number | null>(null);

  const handleBrew = async (recipeId: number) => {
    setBrewingRecipeId(recipeId);
    setSelectedRecipe(recipeId);
    
    const result = await brewPotion(recipeId);
    
    if (result) {
      setShowSuccess(true);
      setTimeout(() => {
        setShowSuccess(false);
        setBrewingRecipeId(null);
        setSelectedRecipe(null);
      }, 3000);
    } else {
      setBrewingRecipeId(null);
      setSelectedRecipe(null);
    }
  };

  const hasIngredients = (ingredientIds: number[]) => {
    return ingredientIds.every(id => {
      const ingredient = ingredients.find(ing => ing.id === id);
      return ingredient && ingredient.quantity > 0;
    });
  };

  const getMissingIngredients = (ingredientIds: number[]) => {
    return ingredientIds.filter(id => {
      const ingredient = ingredients.find(ing => ing.id === id);
      return !ingredient || ingredient.quantity === 0;
    });
  };

  const getRecipeTierColor = (tier: number) => {
    switch (tier) {
      case 1: return "from-gray-400 to-gray-600";
      case 2: return "from-blue-400 to-blue-600";
      case 3: return "from-purple-400 to-purple-600";
      default: return "from-gray-400 to-gray-600";
    }
  };

  const getRecipeTierGlow = (tier: number) => {
    switch (tier) {
      case 1: return "shadow-gray-500/50";
      case 2: return "shadow-blue-500/50";
      case 3: return "shadow-purple-500/50";
      default: return "shadow-gray-500/50";
    }
  };

  const isCurrentlyBrewing = brewingRecipeId !== null;

  return (
    <div className="p-6 bg-black/40 backdrop-blur rounded-lg border border-purple-500/20 relative overflow-hidden">
      {/* Animated background particles */}
      <div className="absolute inset-0 overflow-hidden pointer-events-none">
        {[...Array(10)].map((_, i) => (
          <motion.div
            key={i}
            className="absolute w-1 h-1 bg-purple-400 rounded-full"
            initial={{ x: Math.random() * 100 + "%", y: "100%" }}
            animate={{
              y: "-10%",
              opacity: [0, 1, 0],
            }}
            transition={{
              duration: 3 + Math.random() * 2,
              repeat: Infinity,
              delay: Math.random() * 2,
            }}
          />
        ))}
      </div>

      <div className="relative z-10">
        <h2 className="text-2xl font-bold text-white mb-6 flex items-center gap-2">
          <Beaker className="w-6 h-6" />
          Brewing Laboratory
        </h2>

        {/* Brewing Animation Area */}
        <AnimatePresence>
          {isCurrentlyBrewing && (
            <motion.div
              initial={{ opacity: 0, scale: 0.8 }}
              animate={{ opacity: 1, scale: 1 }}
              exit={{ opacity: 0, scale: 0.8 }}
              className="mb-6 p-6 bg-gradient-to-br from-purple-900/50 to-pink-900/50 rounded-xl border border-purple-500/30 relative overflow-hidden"
            >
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

              <div className="relative">
                <div className="absolute -top-4 left-1/2 -translate-x-1/2 w-32 h-32">
                  {[...Array(5)].map((_, i) => (
                    <motion.div
                      key={i}
                      className="absolute bottom-0 left-1/2 -translate-x-1/2 w-16 h-16 bg-purple-300/20 rounded-full blur-xl"
                      animate={{
                        y: [-40, -80],
                        x: [0, (i - 2) * 10],
                        opacity: [0.5, 0],
                        scale: [1, 1.5],
                      }}
                      transition={{
                        duration: 2,
                        repeat: Infinity,
                        delay: i * 0.3,
                        ease: "easeOut",
                      }}
                    />
                  ))}
                </div>

                <div className="relative mx-auto w-48 h-48 flex items-center justify-center">
                  <div className="absolute -bottom-4 left-1/2 -translate-x-1/2 flex gap-2">
                    {[...Array(5)].map((_, i) => (
                      <motion.div
                        key={i}
                        animate={{
                          scale: [1, 1.2, 1],
                          opacity: [0.7, 1, 0.7],
                        }}
                        transition={{
                          duration: 0.5,
                          repeat: Infinity,
                          delay: i * 0.1,
                        }}
                      >
                        <Flame className="w-6 h-6 text-orange-500" />
                      </motion.div>
                    ))}
                  </div>

                  <motion.div
                    animate={{ rotate: [0, -2, 2, 0] }}
                    transition={{ duration: 2, repeat: Infinity }}
                    className="relative w-40 h-40 bg-gradient-to-br from-gray-700 to-gray-900 rounded-full border-4 border-gray-800 shadow-2xl overflow-hidden"
                  >
                    <motion.div
                      animate={{ y: [0, -5, 0] }}
                      transition={{ duration: 1.5, repeat: Infinity }}
                      className="absolute bottom-0 w-full h-3/4 bg-gradient-to-t from-purple-600 to-pink-500"
                    />

                    {[...Array(8)].map((_, i) => (
                      <motion.div
                        key={i}
                        className="absolute bottom-0 w-3 h-3 bg-white/40 rounded-full"
                        style={{ left: `${20 + i * 10}%` }}
                        animate={{
                          y: [0, -100],
                          opacity: [1, 0],
                        }}
                        transition={{
                          duration: 2,
                          repeat: Infinity,
                          delay: i * 0.3,
                        }}
                      />
                    ))}

                    <div className="absolute top-4 left-1/2 -translate-x-1/2">
                      <motion.div
                        animate={{ rotate: 360 }}
                        transition={{ duration: 4, repeat: Infinity, ease: "linear" }}
                      >
                        <Sparkles className="w-8 h-8 text-yellow-300" />
                      </motion.div>
                    </div>
                  </motion.div>
                </div>

                <motion.div
                  initial={{ opacity: 0 }}
                  animate={{ opacity: 1 }}
                  className="text-center mt-8"
                >
                  {!showSuccess ? (
                    <>
                      <div className="flex items-center justify-center gap-2 text-purple-300 mb-2">
                        <Loader2 className="w-5 h-5 animate-spin" />
                        <span className="font-semibold">Brewing in progress...</span>
                      </div>
                      <p className="text-sm text-purple-400">
                        The magical essence is combining...
                      </p>
                    </>
                  ) : (
                    <motion.div
                      initial={{ scale: 0 }}
                      animate={{ scale: 1 }}
                      className="space-y-2"
                    >
                      <div className="text-2xl font-bold text-transparent bg-gradient-to-r from-yellow-400 to-pink-400 bg-clip-text">
                        ✨ SUCCESS! ✨
                      </div>
                      <p className="text-purple-300">
                        Your potion has been brewed!
                      </p>
                    </motion.div>
                  )}
                </motion.div>
              </div>
            </motion.div>
          )}
        </AnimatePresence>

        {/* Recipe Cards */}
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          {recipes.map((recipe, index) => {
            const canBrew = hasIngredients(recipe.ingredient_ids);
            const isLocked = !recipe.discovered;
            const isThisRecipeBrewing = brewingRecipeId === recipe.id;
            const missingIngredientIds = getMissingIngredients(recipe.ingredient_ids);

            return (
              <motion.div
                key={recipe.id}
                initial={{ opacity: 0, y: 20 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ delay: index * 0.1 }}
                whileHover={recipe.discovered ? { scale: 1.02, y: -4 } : {}}
                className={`relative p-5 rounded-xl border backdrop-blur overflow-hidden ${
                  recipe.discovered
                    ? "bg-black/30 border-purple-500/20 shadow-lg"
                    : "bg-black/20 border-gray-500/10"
                } ${selectedRecipe === recipe.id ? "ring-2 ring-purple-500" : ""}`}
              >
                {recipe.discovered && (
                  <div className={`absolute inset-0 bg-gradient-to-br ${getRecipeTierColor(recipe.tier)} opacity-5`} />
                )}

                <div className="relative z-10">
                  <div className="flex items-start justify-between mb-3">
                    <div className="flex items-center gap-2">
                      {isLocked ? (
                        <Lock className="w-5 h-5 text-gray-500" />
                      ) : (
                        <motion.div
                          animate={{ rotate: [0, 10, -10, 0] }}
                          transition={{ duration: 2, repeat: Infinity }}
                        >
                          <Beaker className="w-5 h-5 text-purple-400" />
                        </motion.div>
                      )}
                      <div>
                        <div className="flex items-center gap-2">
                          <span className={`font-bold text-lg ${recipe.discovered ? "text-white" : "text-gray-500"}`}>
                            {recipe.discovered ? recipe.name : "??? Mysterious Recipe ???"}
                          </span>
                        </div>
                        <div className={`inline-block mt-1 text-xs px-3 py-1 rounded-full font-semibold ${
                          recipe.tier === 1
                            ? "bg-gradient-to-r from-gray-600 to-gray-700 text-white"
                            : recipe.tier === 2
                            ? "bg-gradient-to-r from-blue-600 to-blue-700 text-white"
                            : "bg-gradient-to-r from-purple-600 to-pink-600 text-white"
                        } shadow-lg ${getRecipeTierGlow(recipe.tier)}`}>
                          Tier {recipe.tier}
                        </div>
                      </div>
                    </div>
                  </div>

                  {recipe.discovered && (
                    <>
                      <div className="mb-4 p-3 bg-black/30 rounded-lg">
                        <p className="text-xs text-purple-300 mb-2 font-semibold">Required Ingredients:</p>
                        <div className="flex flex-wrap gap-2">
                          {recipe.ingredient_ids.map((id: number) => {
                            const ingredient = ingredients.find(ing => ing.id === id);
                            const hasEnough = ingredient && ingredient.quantity > 0;
                            return (
                              <div
                                key={id}
                                className={`flex items-center gap-1 px-2 py-1 rounded-md text-xs ${
                                  hasEnough
                                    ? "bg-green-500/20 text-green-300 border border-green-500/30"
                                    : "bg-red-500/20 text-red-300 border border-red-500/30"
                                }`}
                              >
                                <Droplet className="w-3 h-3" />
                                <span>{ingredient?.name || "Unknown"} ({ingredient?.quantity || 0})</span>
                              </div>
                            );
                          })}
                        </div>
                      </div>

                      {/* Missing Ingredients Alert */}
                      {!canBrew && missingIngredientIds.length > 0 && onSwitchToMarket && (
                        <div className="mb-3 p-3 bg-orange-500/10 border border-orange-500/30 rounded-lg">
                          <div className="flex items-start gap-2">
                            <AlertCircle className="w-4 h-4 text-orange-400 mt-0.5" />
                            <div className="flex-1">
                              <p className="text-xs text-orange-300 mb-2">
                                You need more ingredients to brew this potion
                              </p>
                              <motion.button
                                whileHover={{ scale: 1.05 }}
                                whileTap={{ scale: 0.95 }}
                                onClick={onSwitchToMarket}
                                className="flex items-center gap-1 px-3 py-1 bg-orange-600 hover:bg-orange-700 rounded-md text-xs text-white font-semibold"
                              >
                                <ShoppingCart className="w-3 h-3" />
                                Go to Market
                              </motion.button>
                            </div>
                          </div>
                        </div>
                      )}

                      {/* Brew Button */}
                      <motion.button
                        whileHover={canBrew && !brewing && !isCurrentlyBrewing ? { scale: 1.05 } : {}}
                        whileTap={canBrew && !brewing && !isCurrentlyBrewing ? { scale: 0.95 } : {}}
                        onClick={() => handleBrew(recipe.id)}
                        disabled={brewing || !canBrew || isCurrentlyBrewing}
                        className={`w-full px-4 py-3 rounded-lg font-bold transition-all flex items-center justify-center gap-2 ${
                          canBrew && !brewing && !isCurrentlyBrewing
                            ? "bg-gradient-to-r from-purple-600 to-pink-600 hover:from-purple-700 hover:to-pink-700 text-white shadow-lg shadow-purple-500/50"
                            : "bg-gray-700 text-gray-400 cursor-not-allowed"
                        }`}
                      >
                        {isThisRecipeBrewing ? (
                          <>
                            <Loader2 className="h-5 w-5 animate-spin" />
                            Brewing...
                          </>
                        ) : !canBrew ? (
                          <>
                            <Lock className="h-5 w-5" />
                            Missing Ingredients
                          </>
                        ) : (
                          <>
                            <Sparkles className="h-5 w-5" />
                            Brew Potion
                          </>
                        )}
                      </motion.button>
                    </>
                  )}

                  {!recipe.discovered && (
                    <div className="text-center py-6">
                      <Lock className="w-12 h-12 text-gray-500 mx-auto mb-2" />
                      <p className="text-gray-500 text-sm mb-3">
                        Discover this recipe through experimentation
                      </p>
                      {onSwitchToMarket && (
                        <motion.button
                          whileHover={{ scale: 1.05 }}
                          whileTap={{ scale: 0.95 }}
                          onClick={() => {
                            // Switch to discovery tab
                            const discoveryTab = document.querySelector('[data-tab="discovery"]') as HTMLElement;
                            if (discoveryTab) discoveryTab.click();
                          }}
                          className="px-4 py-2 bg-purple-600 hover:bg-purple-700 rounded-lg text-white text-sm font-semibold"
                        >
                          <Sparkles className="w-4 h-4 inline mr-2" />
                          Visit Discovery Lab
                        </motion.button>
                      )}
                    </div>
                  )}
                </div>
              </motion.div>
            );
          })}
        </div>

        {recipes.length === 0 && (
          <motion.div
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            className="text-center py-12"
          >
            <Beaker className="w-16 h-16 text-purple-400/50 mx-auto mb-4" />
            <p className="text-purple-300 text-lg">
              No recipes available yet. Visit the market to buy ingredients!
            </p>
          </motion.div>
        )}
      </div>
    </div>
  );
};