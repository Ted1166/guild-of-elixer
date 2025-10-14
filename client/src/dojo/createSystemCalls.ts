import type { Account } from "starknet";

export function createSystemCalls(account: Account, worldAddress: string) {
  const executeAction = async (actionName: string, calldata: any[] = []) => {
    try {
      const tx = await account.execute({
        contractAddress: worldAddress,
        entrypoint: actionName,
        calldata,
      });

      console.log(`${actionName} transaction:`, tx.transaction_hash);
      
      await account.waitForTransaction(tx.transaction_hash);
      
      return tx;
    } catch (error) {
      console.error(`Error executing ${actionName}:`, error);
      throw error;
    }
  };

  return {
    // ============================================
    // PLAYER SYSTEM
    // ============================================
    register_player: async () => {
      console.log("Registering player...");
      return executeAction("register_player", []);
    },

    // ============================================
    // INGREDIENT SYSTEM
    // ============================================
    buy_ingredient: async (ingredientId: number, quantity: number) => {
      console.log(`Buying ingredient ${ingredientId}, quantity: ${quantity}`);
      return executeAction("buy_ingredient", [ingredientId, quantity]);
    },

    sell_ingredient: async (ingredientId: number, quantity: number) => {
      console.log(`Selling ingredient ${ingredientId}, quantity: ${quantity}`);
      return executeAction("sell_ingredient", [ingredientId, quantity]);
    },

    restock_market: async () => {
      console.log("Restocking market...");
      return executeAction("restock_market", []);
    },

    // ============================================
    // BREWING SYSTEM
    // ============================================
    brew_potion: async (recipeId: number) => {
      console.log(`Brewing potion with recipe ${recipeId}`);
      return executeAction("brew_potion", [recipeId]);
    },

    // ============================================
    // RECIPE SYSTEM
    // ============================================
    learn_recipe: async (recipeId: number) => {
      console.log(`Learning recipe ${recipeId}`);
      return executeAction("learn_recipe", [recipeId]);
    },

    discover_recipe: async (ingredient1: number, ingredient2: number) => {
      console.log(`Discovering recipe with ingredients ${ingredient1} and ${ingredient2}`);
      return executeAction("discover_recipe", [ingredient1, ingredient2]);
    },

    // ============================================
    // ORDER SYSTEM
    // ============================================
    claim_order: async (orderId: number) => {
      console.log(`Claiming order ${orderId}`);
      return executeAction("claim_order", [orderId]);
    },

    complete_order: async (orderId: number, potionId: number) => {
      console.log(`Completing order ${orderId} with potion ${potionId}`);
      return executeAction("complete_order", [orderId, potionId]);
    },

    generate_daily_orders: async () => {
      console.log("Generating daily orders...");
      return executeAction("generate_daily_orders", []);
    },

    // ============================================
    // LABORATORY SYSTEM
    // ============================================
    upgrade_lab: async () => {
      console.log("Upgrading laboratory...");
      return executeAction("upgrade_lab", []);
    },

    purchase_equipment: async (equipmentId: number) => {
      console.log(`Purchasing equipment ${equipmentId}`);
      return executeAction("purchase_equipment", [equipmentId]);
    },
  };
}