import { constants } from "starknet";
import type { ControllerOptions } from "@cartridge/controller";

export const getCartridgeOptions = (worldAddress: string): ControllerOptions => {
  const rpcUrl = import.meta.env.VITE_PUBLIC_NODE_URL || "http://localhost:5050";
  
  return {
    chains: [
      {
        rpcUrl: "https://api.cartridge.gg/x/starknet/sepolia",
      },
      {
        rpcUrl: "https://api.cartridge.gg/x/starknet/mainnet",
      },
      {
        rpcUrl: rpcUrl, // Local Katana
      },
    ],
    defaultChainId: constants.StarknetChainId.SN_SEPOLIA,
    namespace: "potion_masters_guild",
    policies: {
      contracts: {
        [worldAddress]: {
          methods: [
            // Player system
            { entrypoint: "register_player" },
            
            // Ingredient system
            { entrypoint: "buy_ingredient" },
            { entrypoint: "sell_ingredient" },
            { entrypoint: "restock_market" },
            
            // Brewing system
            { entrypoint: "start_brewing" },
            { entrypoint: "complete_brewing" },
            { entrypoint: "cancel_brewing" },
            
            // Recipe system
            { entrypoint: "learn_recipe" },
            { entrypoint: "purchase_recipe" },
            
            // Order system
            { entrypoint: "claim_order" },
            { entrypoint: "fulfill_order" },
            { entrypoint: "generate_daily_orders" },
            
            // Laboratory system
            { entrypoint: "upgrade_lab" },
            { entrypoint: "purchase_equipment" },
          ],
        },
      },
    },
  };
};