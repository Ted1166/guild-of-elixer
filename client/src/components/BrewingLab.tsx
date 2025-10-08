import { useBrewing } from "../hooks/useBrewing";
import { Beaker, Loader2, Lock } from "lucide-react";

export const BrewingLab = () => {
  const { recipes, ingredients, brewing, brewPotion } = useBrewing();

  const handleBrew = async (recipeId: number) => {
    await brewPotion(recipeId);
  };

  const hasIngredients = (ingredientIds: number[]) => {
    return ingredientIds.every(id => {
      const ingredient = ingredients.find(ing => ing.id === id);
      return ingredient && ingredient.quantity > 0;
    });
  };

  return (
    <div className="p-6 bg-black/40 backdrop-blur rounded-lg border border-purple-500/20">
      <h2 className="text-2xl font-bold text-white mb-4 flex items-center gap-2">
        <Beaker className="w-6 h-6" />
        Brewing Laboratory
      </h2>
      <div className="space-y-3">
        {recipes.map((recipe) => (
          <div
            key={recipe.id}
            className={`p-4 rounded-lg border ${
              recipe.discovered
                ? "bg-black/30 border-purple-500/10"
                : "bg-black/20 border-gray-500/10"
            }`}
          >
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-3">
                {recipe.discovered ? (
                  <Beaker className="w-5 h-5 text-purple-400" />
                ) : (
                  <Lock className="w-5 h-5 text-gray-500" />
                )}
                <div>
                  <div className="flex items-center gap-2">
                    <span className={`font-semibold ${recipe.discovered ? "text-white" : "text-gray-500"}`}>
                      {recipe.discovered ? recipe.name : "??? Unknown Recipe ???"}
                    </span>
                    <span className={`text-xs px-2 py-1 rounded-full ${
                      recipe.tier === 1 ? "bg-gray-600" : recipe.tier === 2 ? "bg-blue-600" : "bg-red-600"
                    } text-white`}>
                      Tier {recipe.tier}
                    </span>
                  </div>
                  {recipe.discovered && (
                    <p className="text-sm text-purple-200 mt-1">
                      Required: {recipe.ingredient_ids.map((id: any) => 
                        ingredients.find(ing => ing.id === id)?.name || "Unknown"
                      ).join(", ")}
                    </p>
                  )}
                </div>
              </div>
              {recipe.discovered && (
                <button
                  onClick={() => handleBrew(recipe.id)}
                  disabled={brewing || !hasIngredients(recipe.ingredient_ids)}
                  className="px-4 py-2 bg-purple-600 hover:bg-purple-700 disabled:opacity-50 disabled:cursor-not-allowed text-white text-sm rounded-lg font-semibold transition-colors flex items-center gap-2"
                >
                  {brewing ? (
                    <>
                      <Loader2 className="h-4 w-4 animate-spin" />
                      Brewing...
                    </>
                  ) : (
                    "Brew"
                  )}
                </button>
              )}
            </div>
          </div>
        ))}
      </div>
    </div>
  );
};