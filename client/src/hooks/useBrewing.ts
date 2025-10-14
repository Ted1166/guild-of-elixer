import { useState, useEffect } from "react";
import { useDojoContext } from "../contexts/DojoContext";
import { useDojoSetup } from "../contexts/DojoProvider";
import { usePlayerContext } from "../contexts/PlayerContext";
import { useTransactionToast } from "./useTransactionToast";
import type { IngredientWithQuantity, RecipeWithDetails, Potion } from "../../dojoConfig";

export const useBrewing = () => {
  const { isConnected } = useDojoContext();
  const { systemCalls } = useDojoSetup();
  const { showTransactionToast } = useTransactionToast();
  const { spendGold } = usePlayerContext();
  
  const [ingredients, setIngredients] = useState<IngredientWithQuantity[]>([]);
  const [recipes, setRecipes] = useState<RecipeWithDetails[]>([]);
  const [brewing, setBrewing] = useState(false);

  useEffect(() => {
    if (!isConnected) return;

    // Load from localStorage
    const savedIngredients = localStorage.getItem('ingredients');
    if (savedIngredients) {
      setIngredients(JSON.parse(savedIngredients));
    } else {
      const defaultIngredients: IngredientWithQuantity[] = [
        { id: 1, name: "Moonflower", rarity: 1, quantity: 5, base_price: 25 },
        { id: 2, name: "Dragon Scale", rarity: 3, quantity: 2, base_price: 75 },
        { id: 3, name: "Crystal Dew", rarity: 2, quantity: 3, base_price: 50 },
      ];
      setIngredients(defaultIngredients);
      localStorage.setItem('ingredients', JSON.stringify(defaultIngredients));
    }

    // Load recipes
    const savedRecipes = localStorage.getItem('recipes');
    if (savedRecipes) {
      setRecipes(JSON.parse(savedRecipes));
    } else {
      const defaultRecipes: RecipeWithDetails[] = [
        { id: 1, name: "Healing Potion", ingredient_ids: [1, 3], discovered: true, tier: 1 },
        { id: 2, name: "Strength Elixir", ingredient_ids: [2, 1], discovered: true, tier: 2 },
        { id: 3, name: "Dragon's Breath", ingredient_ids: [2, 3], discovered: false, tier: 3 },
      ];
      setRecipes(defaultRecipes);
      localStorage.setItem('recipes', JSON.stringify(defaultRecipes));
    }
  }, [isConnected]);

  // Save ingredients whenever they change
  useEffect(() => {
    if (ingredients.length > 0) {
      localStorage.setItem('ingredients', JSON.stringify(ingredients));
    }
  }, [ingredients]);

  // Save recipes whenever they change
  useEffect(() => {
    if (recipes.length > 0) {
      localStorage.setItem('recipes', JSON.stringify(recipes));
    }
  }, [recipes]);

  const brewPotion = async (recipeId: number): Promise<Potion | null> => {
    console.log("🧪 brewPotion called for recipe:", recipeId);
    
    try {
      setBrewing(true);
      
      // Simulate brewing time
      await new Promise(resolve => setTimeout(resolve, 3000));
      
      if (systemCalls) {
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
      
      // Consume ingredients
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
        recipe_id: recipeId,
        tier: recipe?.tier || 1,
        value: (recipe?.tier || 1) * 50,
        brewed_by: "",
        brewed_at: Date.now(),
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
      setBrewing(false);
    }
  };

  const buyIngredient = async (ingredientId: number, quantity: number) => {
    const ingredient = ingredients.find(i => i.id === ingredientId);
    if (!ingredient) return;

    const price = (ingredient.base_price || ingredient.rarity * 25) * quantity;
    
    // Check if player has enough gold
    const success = spendGold(price);
    if (!success) {
      showTransactionToast("", "Insufficient Gold", "error");
      return;
    }

    if (systemCalls) {
      try {
        const tx = await systemCalls.buy_ingredient(ingredientId, quantity);
        showTransactionToast(tx.transaction_hash, "Buy Ingredient", "pending");
        
        setTimeout(() => {
          showTransactionToast(tx.transaction_hash, "Buy Ingredient", "success");
        }, 3000);
      } catch (error) {
        console.log("⚠️ On-chain buy failed:", error);
      }
    }
    
    // Update local state
    setIngredients(prev =>
      prev.map(ing =>
        ing.id === ingredientId
          ? { ...ing, quantity: ing.quantity + quantity }
          : ing
      )
    );
  };

  const discoverRecipe = (recipeId: number) => {
    setRecipes(prev =>
      prev.map(recipe =>
        recipe.id === recipeId
          ? { ...recipe, discovered: true }
          : recipe
      )
    );
  };

  return {
    ingredients,
    recipes,
    brewing,
    brewPotion,
    buyIngredient,
    discoverRecipe,
  };
};