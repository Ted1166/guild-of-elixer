import type { ReactNode } from "react";
import { sepolia } from "@starknet-react/chains";
import { Connector, StarknetConfig, starkscan, argent, braavos } from "@starknet-react/core";
import { RpcProvider, constants } from "starknet";
import ControllerConnector from "@cartridge/connector/controller";
import type { Chain } from "@starknet-react/chains";
import type { ControllerOptions } from "@cartridge/controller";

interface StarknetProviderProps {
  children: ReactNode;
}

export function StarknetProvider({ children }: StarknetProviderProps) {
  // Use a valid contract address - placeholder for now
  const worldAddress = import.meta.env.VITE_PUBLIC_WORLD_ADDRESS || "0x049d36570d4e46f48e99674bd3fcc84644ddd6b96f7c741b1562b82f9e004dc7";
  
  // Define session policies for Cartridge Controller
  const policies = {
    contracts: {
      [worldAddress]: {
        methods: [
          { entrypoint: "register_player" },
          { entrypoint: "buy_ingredient" },
          { entrypoint: "brew_potion" },
          { entrypoint: "complete_order" },
          { entrypoint: "claim_order" },
          { entrypoint: "learn_recipe" },
          { entrypoint: "upgrade_lab" },
          { entrypoint: "start_brewing" },
          { entrypoint: "complete_brewing" },
          { entrypoint: "sell_ingredient" },
          { entrypoint: "fulfill_order" },
        ],
      },
    },
  };

  const namespace = "potion_masters_guild";

  // Cartridge Controller options for Sepolia
  const cartridgeOptions: ControllerOptions = {
    chains: [
      {
        rpcUrl: "https://api.cartridge.gg/x/starknet/sepolia",
      },
    ],
    defaultChainId: constants.StarknetChainId.SN_SEPOLIA,
    namespace,
    policies,
  };

  // Create Cartridge connector (PRIMARY - recommended for new users)
  const cartridgeConnector = new ControllerConnector(cartridgeOptions) as never as Connector;

  // Add Argent and Braavos as alternatives
  const argentConnector = argent();
  const braavosConnector = braavos();

  // Connectors array - Cartridge first (recommended), then alternatives
  const connectors = [
    cartridgeConnector,  // PRIMARY - Best for onboarding
    argentConnector,     // Alternative 1
    braavosConnector,    // Alternative 2
  ];

  // RPC Provider function for Sepolia testnet
  function provider(chain: Chain) {
    return new RpcProvider({
      nodeUrl: "https://api.cartridge.gg/x/starknet/sepolia",
    });
  }

  return (
    <StarknetConfig
      autoConnect
      chains={[sepolia]}
      connectors={connectors}
      explorer={starkscan}
      provider={provider}
    >
      {children}
    </StarknetConfig>
  );
}