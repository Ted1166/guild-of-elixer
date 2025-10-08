import { useBrewing } from "../hooks/useBrewing";
import { ShoppingCart, Sparkles } from "lucide-react";

const INGREDIENT_PRICES: Record<number, number> = {
  1: 10,
  2: 50,
  3: 25,
};

const RARITY_COLORS: Record<number, string> = {
  1: "bg-gray-500",
  2: "bg-blue-500",
  3: "bg-purple-500",
  4: "bg-orange-500",
  5: "bg-red-500",
};

const RARITY_NAMES: Record<number, string> = {
  1: "Common",
  2: "Uncommon",
  3: "Rare",
  4: "Epic",
  5: "Legendary",
};

export const IngredientShop = () => {
  const { ingredients, buyIngredient } = useBrewing();

  const handleBuy = async (ingredientId: number) => {
    await buyIngredient(ingredientId, 1);
  };

  return (
    <div className="p-6 bg-black/40 backdrop-blur rounded-lg border border-purple-500/20">
      <h2 className="text-2xl font-bold text-white mb-4 flex items-center gap-2">
        <ShoppingCart className="w-6 h-6" />
        Ingredient Market
      </h2>
      <div className="space-y-3">
        {ingredients.map((ingredient) => (
          <div
            key={ingredient.id}
            className="flex items-center justify-between p-4 bg-black/30 rounded-lg border border-purple-500/10"
          >
            <div className="flex items-center gap-3">
              <Sparkles className="w-5 h-5 text-purple-400" />
              <div>
                <div className="flex items-center gap-2">
                  <span className="text-white font-semibold">{ingredient.name}</span>
                  <span className={`${RARITY_COLORS[ingredient.rarity]} text-white text-xs px-2 py-1 rounded-full`}>
                    {RARITY_NAMES[ingredient.rarity]}
                  </span>
                </div>
                <p className="text-sm text-purple-200">Owned: {ingredient.quantity}</p>
              </div>
            </div>
            <div className="flex items-center gap-3">
              <span className="text-yellow-400 font-semibold">
                {INGREDIENT_PRICES[ingredient.id] || 10} gold
              </span>
              <button
                onClick={() => handleBuy(ingredient.id)}
                className="px-4 py-2 bg-purple-600 hover:bg-purple-700 text-white text-sm rounded-lg font-semibold transition-colors"
              >
                Buy
              </button>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
};