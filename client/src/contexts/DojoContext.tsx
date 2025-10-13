import { createContext, type ReactNode, useContext } from "react";
import { useAccount, useConnect, useDisconnect } from "@starknet-react/core";
import { Account } from "starknet";

interface DojoContextType {
  account: Account | null;
  address: string | undefined;
  isConnected: boolean;
  isConnecting: boolean;
  connect: () => void;
  disconnect: () => void;
}

const DojoContext = createContext<DojoContextType>({
  account: null,
  address: undefined,
  isConnected: false,
  isConnecting: false,
  connect: () => {},
  disconnect: () => {},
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
  const { address, account, isConnected, isConnecting } = useAccount();
  const { connect, connectors } = useConnect();
  const { disconnect } = useDisconnect();

  // Get Cartridge connector (first in list)
  const cartridgeConnector = connectors[0];

  const handleConnect = async () => {
    if (!isConnected && cartridgeConnector) {
      try {
        connect({ connector: cartridgeConnector });
      } catch (error: any) {
        // Silently handle user rejection
        if (error?.code === 4001 || error?.message?.includes('rejected')) {
          console.log('User cancelled wallet connection');
          return;
        }
        console.error('Connection error:', error);
      }
    }
  };

  const handleDisconnect = () => {
    if (isConnected) {
      try {
        disconnect();
      } catch (error) {
        console.error('Disconnect error:', error);
      }
    }
  };

  return (
    <DojoContext.Provider
      value={{
        account: account as Account | null,
        address,
        isConnected,
        isConnecting,
        connect: handleConnect,
        disconnect: handleDisconnect,
      }}
    >
      {children}
    </DojoContext.Provider>
  );
};