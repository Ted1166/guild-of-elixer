import { createContext, useContext, useEffect, useState, type ReactNode } from "react";
import { setupDojo, type DojoSetup, WORLD_ADDRESS } from "../dojo/setup";
import { createSystemCalls } from "../dojo/createSystemCalls";
import { useDojoContext } from "./DojoContext";

interface DojoProviderContextType {
  setup: DojoSetup | null;
  systemCalls: ReturnType<typeof createSystemCalls> | null;
  loading: boolean;
}

const DojoProviderContext = createContext<DojoProviderContextType>({
  setup: null,
  systemCalls: null,
  loading: true,
});

export const useDojoSetup = () => {
  const context = useContext(DojoProviderContext);
  if (!context) {
    throw new Error("useDojoSetup must be used within DojoProviderWrapper");
  }
  return context;
};

interface DojoProviderWrapperProps {
  children: ReactNode;
}

export const DojoProviderWrapper = ({ children }: DojoProviderWrapperProps) => {
  const [setup, setSetup] = useState<DojoSetup | null>(null);
  const [systemCalls, setSystemCalls] = useState<ReturnType<typeof createSystemCalls> | null>(null);
  const [loading, setLoading] = useState(true);
  const { account } = useDojoContext();

  useEffect(() => {
    const initDojo = async () => {
      try {
        setLoading(true);
        console.log("Initializing Dojo setup...");

        // Initialize Dojo with your existing setup
        const dojoSetup = await setupDojo();
        setSetup(dojoSetup);

        // Create system calls with the connected account (Cartridge/Argent/Braavos)
        // or fallback to burner account
        const accountToUse = account || dojoSetup.burnerManager.getActiveAccount();
        
        if (accountToUse && WORLD_ADDRESS) {
          const calls = createSystemCalls(accountToUse, WORLD_ADDRESS);
          setSystemCalls(calls);
          console.log("System calls initialized with account:", accountToUse.address);
          console.log("World address:", WORLD_ADDRESS);
        } else {
          console.warn("World address not configured. Please set VITE_PUBLIC_WORLD_ADDRESS in .env");
        }

        console.log("Dojo setup complete!");
      } catch (error) {
        console.error("Failed to initialize Dojo:", error);
      } finally {
        setLoading(false);
      }
    };

    initDojo();
  }, [account]);

  return (
    <DojoProviderContext.Provider value={{ setup, systemCalls, loading }}>
      {children}
    </DojoProviderContext.Provider>
  );
};