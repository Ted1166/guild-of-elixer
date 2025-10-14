import { createContext, useContext, type ReactNode } from "react";
import { usePlayer } from "../hooks/usePlayer";

interface PlayerContextType {
  player: ReturnType<typeof usePlayer>['player'];
  loading: boolean;
  updateGold: (amount: number) => void;
  updateReputation: (amount: number) => void;
  spendGold: (amount: number) => boolean;
  initializePlayer: () => Promise<void>;
}

const PlayerContext = createContext<PlayerContextType | null>(null);

export const usePlayerContext = () => {
  const context = useContext(PlayerContext);
  if (!context) {
    throw new Error("usePlayerContext must be used within PlayerProvider");
  }
  return context;
};

export const PlayerProvider = ({ children }: { children: ReactNode }) => {
  const playerHook = usePlayer();

  return (
    <PlayerContext.Provider value={playerHook}>
      {children}
    </PlayerContext.Provider>
  );
};