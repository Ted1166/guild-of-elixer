import { useState, useEffect } from "react";
import { useDojoContext } from "../contexts/DojoContext";
import type { Player } from "../../dojoConfig";

export const usePlayer = () => {
  const { account, address, isConnected } = useDojoContext();
  const [player, setPlayer] = useState<Player | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    // If not connected, keep loading
    if (!isConnected || !address) {
      setLoading(true);
      return;
    }

    // Simulate fetching player data
    const fetchPlayer = async () => {
      try {
        setLoading(true);
        
        // Simulate network delay
        await new Promise(resolve => setTimeout(resolve, 500));
        
        // Return mock data with connected address
        setPlayer({
          player: address,
          gold: 100,
          reputation: 0,
          guild_rank: 1,
        });
      } catch (error) {
        console.error("Failed to fetch player:", error);
      } finally {
        setLoading(false);
      }
    };

    fetchPlayer();
  }, [address, isConnected]);

  const initializePlayer = async () => {
    if (!address) return;

    try {
      console.log("Initializing player...");
      setPlayer({
        player: address,
        gold: 100,
        reputation: 0,
        guild_rank: 1,
      });
    } catch (error) {
      console.error("Failed to initialize player:", error);
    }
  };

  return {
    player,
    loading,
    initializePlayer,
  };
};