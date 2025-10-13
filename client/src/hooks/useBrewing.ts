import { useState, useEffect } from "react";
import { useDojoContext } from "../contexts/DojoContext";
import type { Ingredient, Potion, Recipe } from "../../dojoConfig";

export const useBrewing = () => {
  const { isConnected } = useDojoContext();
  const [ingredients, setIngredients] = useState<Ingredient[]>([]);
  const [recipes, setRecipes] = useState<Recipe[]>([]);
  const [brewing, setBrewing] = useState(false);

  useEffect(() => {
    if (!isConnected) return;

    // Mock data - replace with actual Dojo queries later
    setIngredients([
      { id: 1, name: "Moonflower", rarity: 1, quantity: 5 },
      { id: 2, name: "Dragon Scale", rarity: 3, quantity: 2 },
      { id: 3, name: "Crystal Dew", rarity: 2, quantity: 3 },
    ]);

    setRecipes([
      { id: 1, name: "Healing Potion", ingredient_ids: [1, 3], discovered: true, tier: 1 },
      { id: 2, name: "Strength Elixir", ingredient_ids: [2, 1], discovered: true, tier: 2 },
      { id: 3, name: "Dragon's Breath", ingredient_ids: [2, 3], discovered: false, tier: 3 },
    ]);
  }, [isConnected]);

  const brewPotion = async (recipeId: number): Promise<Potion | null> => {
    try {
      setBrewing(true);
      
      // Simulate brewing time
      await new Promise(resolve => setTimeout(resolve, 3000));
      
      const recipe = recipes.find(r => r.id === recipeId);
      
      const potion: Potion = {
        id: Date.now(),
        name: recipe?.name || "Unknown Potion",
        ingredients: recipe?.ingredient_ids || [],
        tier: recipe?.tier || 1,
        value: 50,
      };

      // Consume ingredients
      setIngredients(prev =>
        prev.map(ing => {
          if (recipe?.ingredient_ids.includes(ing.id)) {
            return { ...ing, quantity: Math.max(0, ing.quantity - 1) };
          }
          return ing;
        })
      );

      return potion;
    } catch (error) {
      console.error("Failed to brew potion:", error);
      return null;
    } finally {
      setBrewing(false);
    }
  };

  const buyIngredient = async (ingredientId: number, quantity: number) => {
    try {
      console.log(`Buying ${quantity}x ingredient ${ingredientId}`);
      
      // Simulate purchase
      await new Promise(resolve => setTimeout(resolve, 500));
      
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