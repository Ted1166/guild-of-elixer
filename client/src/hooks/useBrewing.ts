import { useState, useEffect } from "react";
import { useDojoContext } from "../contexts/DojoContext";
import type { Ingredient, Potion, Recipe } from "../../dojoConfig";

export const useBrewing = () => {
  const { account, isInitialized } = useDojoContext();
  const [ingredients, setIngredients] = useState<Ingredient[]>([]);
  const [recipes, setRecipes] = useState<Recipe[]>([]);
  const [brewing, setBrewing] = useState(false);

  useEffect(() => {
    if (!isInitialized || !account) return;

    // Mock data - replace with actual Dojo queries
    setIngredients([
      { id: 1, name: "Moonflower", rarity: 1, quantity: 5 },
      { id: 2, name: "Dragon Scale", rarity: 3, quantity: 2 },
      { id: 3, name: "Crystal Dew", rarity: 2, quantity: 3 },
    ]);

    setRecipes([
      { id: 1, name: "Healing Potion", ingredient_ids: [1, 3], discovered: true, tier: 1 },
      { id: 2, name: "Strength Elixir", ingredient_ids: [2, 1], discovered: false, tier: 2 },
    ]);
  }, [account, isInitialized]);

  const brewPotion = async (recipeId: number): Promise<Potion | null> => {
    if (!account) return null;

    try {
      setBrewing(true);
      // TODO: Call brew contract function
      console.log("Brewing potion with recipe:", recipeId);
      
      await new Promise(resolve => setTimeout(resolve, 2000)); // Simulate brewing time
      
      const potion: Potion = {
        id: Date.now(),
        name: recipes.find(r => r.id === recipeId)?.name || "Unknown Potion",
        ingredients: recipes.find(r => r.id === recipeId)?.ingredient_ids || [],
        tier: recipes.find(r => r.id === recipeId)?.tier || 1,
        value: 50,
      };

      return potion;
    } catch (error) {
      console.error("Failed to brew potion:", error);
      return null;
    } finally {
      setBrewing(false);
    }
  };

  const buyIngredient = async (ingredientId: number, quantity: number) => {
    if (!account) return;

    try {
      // TODO: Call buy_ingredient contract function
      console.log(`Buying ${quantity}x ingredient ${ingredientId}`);
      
      setIngredients(prev =>
        prev.map(ing =>
          ing.id === ingredientId
            ? { ...ing, quantity: ing.quantity + quantity }
            : ing
        )
      );
    } catch (error) {
      console.error("Failed to buy ingredient:", error);
    }
  };

  return {
    ingredients,
    recipes,
    brewing,
    brewPotion,
    buyIngredient,
  };
};
