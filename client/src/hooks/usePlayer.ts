import { useState, useEffect } from "react";
import { useDojoContext } from "../contexts/DojoContext";
import { useDojoSetup } from "../contexts/DojoProvider";
import type { Player } from "../../dojoConfig";

export const usePlayer = () => {
  const { address, isConnected } = useDojoContext();
  const { setup, systemCalls, loading: dojoLoading } = useDojoSetup();
  const [player, setPlayer] = useState<Player | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    if (!isConnected || !address || !setup) {
      setLoading(true);
      return;
    }

    const fetchPlayer = async () => {
      try {
        setLoading(true);

        // TODO: Query player data from Torii or contract
        // For now, use mock data until Torii is set up
        console.log("Fetching player data for:", address);
        
        // Mock data - replace with actual contract call
        setPlayer({
          player: address,
          gold: 100,
          reputation: 0,
          guild_rank: 1,
        });

      } catch (error) {
        console.error("Failed to fetch player:", error);
        
        // Fallback to mock data
        setPlayer({
          player: address,
          gold: 100,
          reputation: 0,
          guild_rank: 1,
        });
      } finally {
        setLoading(false);
      }
    };

    fetchPlayer();
  }, [address, isConnected, setup]);

  const initializePlayer = async () => {
    if (!systemCalls || !address) {
      console.error("Cannot initialize player: system calls not ready");
      return;
    }

    try {
      console.log("Registering player on-chain...");
      const tx = await systemCalls.register_player();
      console.log("Player registered! Transaction:", tx.transaction_hash);
      
      // Refresh player data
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
    loading: loading || dojoLoading,
    initializePlayer,
  };
};