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
      
      // Wait for transaction
      await account.waitForTransaction(tx.transaction_hash);
      
      return tx;
    } catch (error) {
      console.error(`Error executing ${actionName}:`, error);
      throw error;
    }
  };

  return {
    // Register player
    register_player: async () => {
      console.log("Registering player...");
      return executeAction("register_player", []);
    },

    // Buy ingredient
    buy_ingredient: async (ingredientId: number, quantity: number) => {
      console.log(`Buying ingredient ${ingredientId}, quantity: ${quantity}`);
      return executeAction("buy_ingredient", [ingredientId, quantity]);
    },

    // Brew potion
    brew_potion: async (recipeId: number) => {
      console.log(`Brewing potion with recipe ${recipeId}`);
      return executeAction("brew_potion", [recipeId]);
    },

    // Complete order
    complete_order: async (orderId: number, potionId: number) => {
      console.log(`Completing order ${orderId} with potion ${potionId}`);
      return executeAction("complete_order", [orderId, potionId]);
    },

    // Claim order
    claim_order: async (orderId: number) => {
      console.log(`Claiming order ${orderId}`);
      return executeAction("claim_order", [orderId]);
    },

    // Learn recipe
    learn_recipe: async (recipeId: number) => {
      console.log(`Learning recipe ${recipeId}`);
      return executeAction("learn_recipe", [recipeId]);
    },

    // Upgrade lab
    upgrade_lab: async () => {
      console.log("Upgrading laboratory...");
      return executeAction("upgrade_lab", []);
    },
  };
}