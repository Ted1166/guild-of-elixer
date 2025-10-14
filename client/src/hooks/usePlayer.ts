import { useState, useEffect } from "react";
import { useDojoContext } from "../contexts/DojoContext";
import { useDojoSetup } from "../contexts/DojoProvider";
import type { Player } from "../../dojoConfig";

export const usePlayer = () => {
  const { address, isConnected } = useDojoContext();
  const { systemCalls } = useDojoSetup();
  const [player, setPlayer] = useState<Player | null>(null);

  useEffect(() => {
    if (!isConnected || !address) {
      setPlayer(null);
      return;
    }

    // Immediately set mock player data (no loading state)
    setPlayer({
      player: address,
      gold: 100,
      reputation: 0,
      guild_rank: 1,
    });

    console.log("Player loaded with mock data for:", address);
  }, [address, isConnected]);

  const initializePlayer = async () => {
    if (!systemCalls || !address) {
      console.error("Cannot initialize player: system calls not ready");
      return;
    }

    try {
      console.log("Registering player on-chain...");
      const tx = await systemCalls.register_player();
      console.log("Player registered! Transaction:", tx.transaction_hash);
      
      // Refresh player data after registration
      setTimeout(() => {
        window.location.reload();
      }, 2000);
    } catch (error) {
      console.error("Failed to initialize player:", error);
      throw error;
    }
  };

  return {
    player,
    loading: false, // Never show loading
    initializePlayer,
  };
};