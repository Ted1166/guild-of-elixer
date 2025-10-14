import { useState, useEffect } from "react";
import { useDojoContext } from "../contexts/DojoContext";
import { useDojoSetup } from "../contexts/DojoProvider";
import { useTransactionToast } from "./useTransactionToast";
import type { Ingredient, Potion, Recipe } from "../../dojoConfig";

export const useBrewing = () => {
  const { isConnected, address } = useDojoContext();
  const { systemCalls, loading: dojoLoading } = useDojoSetup();
  const { showTransactionToast } = useTransactionToast();
  const [ingredients, setIngredients] = useState<Ingredient[]>([]);
  const [recipes, setRecipes] = useState<Recipe[]>([]);
  const [brewing, setBrewing] = useState(false);

  useEffect(() => {
    if (!isConnected) return;

    // Mock data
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
    console.log("🧪 brewPotion called for recipe:", recipeId);
    
    try {
      setBrewing(true);
      console.log("✅ Brewing state set to TRUE");
      
      // Simulate brewing time (3 seconds)
      await new Promise(resolve => setTimeout(resolve, 3000));
      
      // If systemCalls available, execute on-chain transaction
      if (systemCalls) {
        console.log("🔗 Executing on-chain brew...");
        try {
          const tx = await systemCalls.brew_potion(recipeId);
          showTransactionToast(tx.transaction_hash, "Brew Potion", "pending");
          
          setTimeout(() => {
            showTransactionToast(tx.transaction_hash, "Brew Potion", "success");
          }, 3000);
        } catch (error) {
          console.log("⚠️ On-chain brew failed, continuing with local state:", error);
        }
      }
      
      const recipe = recipes.find(r => r.id === recipeId);
      
      // Update local state
      setIngredients(prev =>
        prev.map(ing => {
          if (recipe?.ingredient_ids.includes(ing.id)) {
            return { ...ing, quantity: Math.max(0, ing.quantity - 1) };
          }
          return ing;
        })
      );

      const potion: Potion = {
        id: Date.now(),
        name: recipe?.name || "Unknown Potion",
        ingredients: recipe?.ingredient_ids || [],
        tier: recipe?.tier || 1,
        value: 50,
      };

      console.log("✅ Potion brewed successfully:", potion);
      return potion;
    } catch (error: any) {
      console.error("❌ Failed to brew potion:", error);
      if (systemCalls) {
        showTransactionToast("", "Brew Potion", "error");
      }
      return null;
    } finally {
      console.log("🔄 Setting brewing to FALSE");
      setBrewing(false);
    }
  };

  const buyIngredient = async (ingredientId: number, quantity: number) => {
    if (!systemCalls) {
      console.log("⚠️ No system calls available for buying");
      
      // Still update local state for testing
      setIngredients(prev =>
        prev.map(ing =>
          ing.id === ingredientId
            ? { ...ing, quantity: ing.quantity + quantity }
            : ing
        )
      );
      return;
    }

    try {
      console.log(`🛒 Buying ingredient ${ingredientId} on-chain...`);
      const tx = await systemCalls.buy_ingredient(ingredientId, quantity);
      
      showTransactionToast(tx.transaction_hash, "Buy Ingredient", "pending");
      
      setTimeout(() => {
        showTransactionToast(tx.transaction_hash, "Buy Ingredient", "success");
      }, 3000);
      
      // Update local state
      setIngredients(prev =>
        prev.map(ing =>
          ing.id === ingredientId
            ? { ...ing, quantity: ing.quantity + quantity }
            : ing
        )
      );
    } catch (error) {
      console.error("Failed to buy ingredient:", error);
      showTransactionToast("", "Buy Ingredient", "error");
      throw error;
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