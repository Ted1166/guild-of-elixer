import { createContext, type ReactNode, useContext, useEffect, useState } from "react";
import { Account, RpcProvider } from "starknet";
import { BurnerManager } from "@dojoengine/create-burner";
import { setupDojo } from "../dojo/setup";

interface DojoContextType {
  provider: RpcProvider | null;
  burnerManager: BurnerManager | null;
  masterAccount: Account | null;
  account: Account | null;
  isInitialized: boolean;
}

const DojoContext = createContext<DojoContextType>({
  provider: null,
  burnerManager: null,
  masterAccount: null,
  account: null,
  isInitialized: false,
});

export const useDojoContext = () => {
  const context = useContext(DojoContext);
  if (!context) {
    throw new Error("useDojoContext must be used within DojoProvider");
  }
  return context;
};

interface DojoProviderProps {
  children: ReactNode;
}

export const DojoProvider = ({ children }: DojoProviderProps) => {
  const [provider, setProvider] = useState<RpcProvider | null>(null);
  const [burnerManager, setBurnerManager] = useState<BurnerManager | null>(null);
  const [masterAccount, setMasterAccount] = useState<Account | null>(null);
  const [account, setAccount] = useState<Account | null>(null);
  const [isInitialized, setIsInitialized] = useState(false);

  useEffect(() => {
    const initDojo = async () => {
      try {
        const setup = await setupDojo();
        setProvider(setup.provider);
        setBurnerManager(setup.burnerManager);
        setMasterAccount(setup.masterAccount);
        
        // Use master account for now
        setAccount(setup.masterAccount);
        
        setIsInitialized(true);
      } catch (error) {
        console.error("Failed to initialize Dojo:", error);
      }
    };

    initDojo();
  }, []);

  return (
    <DojoContext.Provider
      value={{
        provider,
        burnerManager,
        masterAccount,
        account,
        isInitialized,
      }}
    >
      {children}
    </DojoContext.Provider>
  );
};
