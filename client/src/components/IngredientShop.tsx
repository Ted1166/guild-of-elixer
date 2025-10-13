import { useBrewing } from "../hooks/useBrewing";
import { ShoppingCart, Sparkles, Package, Coins, Loader2, TrendingUp } from "lucide-react";
import { motion, AnimatePresence } from "framer-motion";
import { useState } from "react";

const RARITY_COLORS: Record<number, string> = {
  1: "from-gray-400 to-gray-600",
  2: "from-blue-400 to-blue-600",
  3: "from-purple-400 to-pink-600",
};

const RARITY_NAMES: Record<number, string> = {
  1: "Common",
  2: "Rare",
  3: "Epic",
};

const RARITY_BORDER: Record<number, string> = {
  1: "border-gray-500/30",
  2: "border-blue-500/40",
  3: "border-purple-500/50",
};

const RARITY_GLOW: Record<number, string> = {
  1: "shadow-gray-500/20",
  2: "shadow-blue-500/40",
  3: "shadow-purple-500/60",
};

// Ingredient emojis
const INGREDIENT_ICONS: Record<string, string> = {
  "Moonflower": "🌙",
  "Dragon Scale": "🐉",
  "Crystal Dew": "💎",
  "Phoenix Feather": "🔥",
  "Starlight Essence": "⭐",
  "Ancient Root": "🌿",
};

export const IngredientShop = () => {
  const { ingredients, buyIngredient } = useBrewing();
  const [buying, setBuying] = useState<number | null>(null);
  const [flipped, setFlipped] = useState<Set<number>>(new Set());
  const [purchaseAmount] = useState(1);

  const handleBuy = async (ingredientId: number) => {
    setBuying(ingredientId);
    await buyIngredient(ingredientId, purchaseAmount);
    
    // Show success animation
    setTimeout(() => {
      setBuying(null);
    }, 1000);
  };

  const toggleFlip = (id: number) => {
    setFlipped(prev => {
      const newSet = new Set(prev);
      if (newSet.has(id)) {
        newSet.delete(id);
      } else {
        newSet.add(id);
      }
      return newSet;
    });
  };

  const getPrice = (rarity: number) => {
    return rarity * 25; // Common: 25, Rare: 50, Epic: 75
  };

  return (
    <div className="p-6 bg-black/40 backdrop-blur rounded-lg border border-purple-500/20 relative overflow-hidden">
      {/* Animated background */}
      <div className="absolute inset-0 overflow-hidden pointer-events-none">
        {[...Array(12)].map((_, i) => (
          <motion.div
            key={i}
            className="absolute w-1 h-1 bg-purple-400/20 rounded-full"
            initial={{ 
              x: Math.random() * 100 + "%", 
              y: Math.random() * 100 + "%" 
            }}
            animate={{
              y: [null, Math.random() * 100 + "%"],
              opacity: [0.2, 0.6, 0.2],
            }}
            transition={{
              duration: 5 + Math.random() * 5,
              repeat: Infinity,
              repeatType: "reverse",
            }}
          />
        ))}
      </div>

      <div className="relative z-10">
        <div className="flex items-center justify-between mb-6">
          <h2 className="text-2xl font-bold text-white flex items-center gap-2">
            <ShoppingCart className="w-6 h-6" />
            Ingredient Market
          </h2>
          <motion.div
            animate={{ rotate: [0, 10, -10, 0] }}
            transition={{ duration: 2, repeat: Infinity }}
          >
            <Package className="w-6 h-6 text-purple-400" />
          </motion.div>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
          {ingredients.map((ingredient, index) => {
            const isFlipped = flipped.has(ingredient.id);
            const isBuying = buying === ingredient.id;
            const price = getPrice(ingredient.rarity);

            return (
              <motion.div
                key={ingredient.id}
                initial={{ opacity: 0, y: 20 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ delay: index * 0.1 }}
                className="perspective-1000"
              >
                <motion.div
                  animate={{ rotateY: isFlipped ? 180 : 0 }}
                  transition={{ duration: 0.6 }}
                  className="relative preserve-3d"
                  style={{ transformStyle: "preserve-3d" }}
                >
                  {/* Front of card */}
                  <motion.div
                    whileHover={{ scale: 1.03, y: -5 }}
                    onClick={() => toggleFlip(ingredient.id)}
                    className={`relative p-5 rounded-xl border backdrop-blur cursor-pointer bg-black/30 ${RARITY_BORDER[ingredient.rarity]} shadow-lg ${RARITY_GLOW[ingredient.rarity]} backface-hidden`}
                    style={{ 
                      backfaceVisibility: "hidden",
                      transform: isFlipped ? "rotateY(180deg)" : "rotateY(0deg)"
                    }}
                  >
                    {/* Rarity glow */}
                    <div className={`absolute inset-0 bg-gradient-to-br ${RARITY_COLORS[ingredient.rarity]} opacity-5 rounded-xl`} />

                    {/* Shine effect on hover */}
                    <motion.div
                      className="absolute inset-0 bg-gradient-to-r from-transparent via-white/10 to-transparent"
                      initial={{ x: "-100%" }}
                      whileHover={{ x: "100%" }}
                      transition={{ duration: 0.6 }}
                    />

                    <div className="relative z-10">
                      {/* Icon and Name */}
                      <div className="flex items-start justify-between mb-4">
                        <div className="flex items-center gap-3">
                          <motion.div
                            animate={{ 
                              rotate: [0, 5, -5, 0],
                              scale: [1, 1.1, 1]
                            }}
                            transition={{ duration: 2, repeat: Infinity }}
                            className={`w-16 h-16 rounded-full bg-gradient-to-br ${RARITY_COLORS[ingredient.rarity]} flex items-center justify-center text-3xl shadow-lg`}
                          >
                            {INGREDIENT_ICONS[ingredient.name] || "🧪"}
                          </motion.div>
                          <div>
                            <h3 className="text-white font-bold text-lg">
                              {ingredient.name}
                            </h3>
                            <div className={`inline-block mt-1 text-xs px-3 py-1 rounded-full bg-gradient-to-r ${RARITY_COLORS[ingredient.rarity]} text-white font-semibold shadow-md`}>
                              {RARITY_NAMES[ingredient.rarity]}
                            </div>
                          </div>
                        </div>

                        {/* Rarity stars */}
                        <div className="flex gap-0.5">
                          {[...Array(ingredient.rarity)].map((_, i) => (
                            <motion.div
                              key={i}
                              initial={{ opacity: 0, scale: 0 }}
                              animate={{ opacity: 1, scale: 1 }}
                              transition={{ delay: 0.1 * i }}
                            >
                              <Sparkles className="w-4 h-4 text-yellow-400" />
                            </motion.div>
                          ))}
                        </div>
                      </div>

                      {/* Stock */}
                      <div className="mb-4 p-3 bg-black/30 rounded-lg">
                        <div className="flex items-center justify-between text-sm">
                          <span className="text-purple-300">In Stock:</span>
                          <span className={`font-bold ${
                            ingredient.quantity > 5 
                              ? "text-green-400" 
                              : ingredient.quantity > 0 
                              ? "text-yellow-400" 
                              : "text-red-400"
                          }`}>
                            {ingredient.quantity > 0 ? `${ingredient.quantity} units` : "Out of Stock"}
                          </span>
                        </div>
                      </div>

                      {/* Price and Buy Button */}
                      <div className="flex items-center gap-2">
                        <div className="flex-1 flex items-center gap-2 px-3 py-2 bg-yellow-500/10 rounded-lg border border-yellow-500/20">
                          <Coins className="w-5 h-5 text-yellow-400" />
                          <span className="text-yellow-300 font-bold text-lg">
                            {price}
                          </span>
                        </div>

                        <motion.button
                          whileHover={{ scale: 1.05 }}
                          whileTap={{ scale: 0.95 }}
                          onClick={(e) => {
                            e.stopPropagation();
                            handleBuy(ingredient.id);
                          }}
                          disabled={isBuying}
                          className={`px-4 py-2 rounded-lg font-bold transition-all flex items-center gap-2 shadow-lg ${
                            isBuying
                              ? "bg-green-600 text-white"
                              : `bg-gradient-to-r ${RARITY_COLORS[ingredient.rarity]} hover:shadow-xl text-white`
                          } disabled:opacity-50`}
                        >
                          {isBuying ? (
                            <>
                              <Loader2 className="h-5 w-5 animate-spin" />
                              Bought!
                            </>
                          ) : (
                            <>
                              <ShoppingCart className="h-5 w-5" />
                              Buy
                            </>
                          )}
                        </motion.button>
                      </div>

                      {/* Click to flip hint */}
                      <p className="text-xs text-purple-400/60 text-center mt-3">
                        Click card for details
                      </p>
                    </div>
                  </motion.div>

                  {/* Back of card */}
                  <motion.div
                    onClick={() => toggleFlip(ingredient.id)}
                    className={`absolute inset-0 p-5 rounded-xl border backdrop-blur cursor-pointer bg-black/40 ${RARITY_BORDER[ingredient.rarity]} shadow-lg ${RARITY_GLOW[ingredient.rarity]} backface-hidden`}
                    style={{ 
                      backfaceVisibility: "hidden",
                      transform: isFlipped ? "rotateY(0deg)" : "rotateY(-180deg)"
                    }}
                  >
                    {/* Rarity glow */}
                    <div className={`absolute inset-0 bg-gradient-to-br ${RARITY_COLORS[ingredient.rarity]} opacity-10 rounded-xl`} />

                    <div className="relative z-10 h-full flex flex-col">
                      <div className="flex items-center gap-2 mb-4">
                        <motion.div
                          animate={{ rotate: 360 }}
                          transition={{ duration: 2, repeat: Infinity, ease: "linear" }}
                        >
                          <Sparkles className="w-5 h-5 text-purple-400" />
                        </motion.div>
                        <h3 className="text-white font-bold text-lg">
                          {ingredient.name}
                        </h3>
                      </div>

                      <div className="space-y-3 flex-1">
                        <div className="p-3 bg-black/30 rounded-lg">
                          <p className="text-xs text-purple-300 mb-1 font-semibold">Description</p>
                          <p className="text-sm text-purple-200">
                            A {RARITY_NAMES[ingredient.rarity].toLowerCase()} ingredient used in potion crafting. Essential for various magical brews.
                          </p>
                        </div>

                        <div className="p-3 bg-black/30 rounded-lg">
                          <p className="text-xs text-purple-300 mb-2 font-semibold">Properties</p>
                          <div className="flex items-center gap-2 text-sm">
                            <TrendingUp className="w-4 h-4 text-blue-400" />
                            <span className="text-purple-200">
                              Quality: {ingredient.rarity * 33}%
                            </span>
                          </div>
                        </div>
                      </div>

                      <p className="text-xs text-purple-400/60 text-center mt-3">
                        Click to flip back
                      </p>
                    </div>
                  </motion.div>
                </motion.div>
              </motion.div>
            );
          })}
        </div>

        {ingredients.length === 0 && (
          <motion.div
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            className="text-center py-12"
          >
            <Package className="w-16 h-16 text-purple-400/50 mx-auto mb-4" />
            <p className="text-purple-300 text-lg">
              The market is restocking...
            </p>
          </motion.div>
        )}
      </div>
    </div>
  );
};