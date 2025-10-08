import { Account, RpcProvider, Signer } from "starknet";
import { BurnerManager } from "@dojoengine/create-burner";
import { dojoConfig } from "../../dojoConfig";

export interface DojoSetup {
  provider: RpcProvider;
  burnerManager: BurnerManager;
  masterAccount: Account;
}

export async function setupDojo(): Promise<DojoSetup> {
  // Initialize RPC provider
  const provider = new RpcProvider({
    nodeUrl: import.meta.env.VITE_PUBLIC_NODE_URL || "http://localhost:5050",
  });

  // Create account with correct AccountOptions structure
  const masterAccount = new Account({
    provider: provider, // Pass the provider instance
    address: import.meta.env.VITE_PUBLIC_MASTER_ADDRESS || "",
    signer: new Signer(import.meta.env.VITE_PUBLIC_MASTER_PRIVATE_KEY || ""), // Use Signer class
  });

  // Setup burner manager for wallet-less gameplay
  const burnerManager = new BurnerManager({
    masterAccount,
    accountClassHash: import.meta.env.VITE_PUBLIC_ACCOUNT_CLASS_HASH || "",
    rpcProvider: provider,
    feeTokenAddress: import.meta.env.VITE_PUBLIC_FEE_TOKEN_ADDRESS || "",
  });

  try {
    await burnerManager.init();
  } catch (error) {
    console.log("Burner manager init warning:", error);
  }

  return {
    provider,
    burnerManager,
    masterAccount,
  };
}