import { useState, useEffect } from "react";
import { useDojoContext } from "../contexts/DojoContext";
import type { Player } from "../../dojoConfig";
import { type ClassValue, clsx } from "clsx";
import {twMerge} from "tailwind-merge";

export function cn(...inputs: ClassValue[]) {
    return twMerge(clsx(inputs));
}

export const usePlayer = () => {
  const { account, isInitialized } = useDojoContext();
  const [player, setPlayer] = useState<Player | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    if (!isInitialized || !account) return;

    const fetchPlayer = async () => {
      try {
        setLoading(true);
        // TODO: Implement actual Dojo query
        // For now, return mock data
        setPlayer({
          player: account.address,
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
  }, [account, isInitialized]);

  const initializePlayer = async () => {
    if (!account) return;

    try {
      // TODO: Call spawn/initialize contract function
      console.log("Initializing player...");
      setPlayer({
        player: account.address,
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
