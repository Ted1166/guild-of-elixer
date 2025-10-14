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

    // Load player from localStorage if exists
    const savedPlayer = localStorage.getItem(`player_${address}`);
    if (savedPlayer) {
      setPlayer(JSON.parse(savedPlayer));
    } else {
      // New player
      const newPlayer = {
        player: address,
        gold: 100,
        reputation: 0,
        guild_rank: 1,
      };
      setPlayer(newPlayer);
      localStorage.setItem(`player_${address}`, JSON.stringify(newPlayer));
    }
  }, [address, isConnected]);

  // Save player data whenever it changes
  useEffect(() => {
    if (player && address) {
      localStorage.setItem(`player_${address}`, JSON.stringify(player));
    }
  }, [player, address]);

  const updateGold = (amount: number) => {
    setPlayer(prev => {
      if (!prev) return prev;
      return { ...prev, gold: prev.gold + amount };
    });
  };

  const updateReputation = (amount: number) => {
    setPlayer(prev => {
      if (!prev) return prev;
      const newRep = prev.reputation + amount;
      
      // Check for rank up
      let newRank = prev.guild_rank;
      if (newRep >= 1000 && prev.guild_rank < 5) newRank = 5;
      else if (newRep >= 500 && prev.guild_rank < 4) newRank = 4;
      else if (newRep >= 250 && prev.guild_rank < 3) newRank = 3;
      else if (newRep >= 100 && prev.guild_rank < 2) newRank = 2;
      
      return { 
        ...prev, 
        reputation: newRep,
        guild_rank: newRank
      };
    });
  };

  const spendGold = (amount: number): boolean => {
    if (!player || player.gold < amount) return false;
    
    setPlayer(prev => {
      if (!prev) return prev;
      return { ...prev, gold: prev.gold - amount };
    });
    return true;
  };

  const initializePlayer = async () => {
    if (!systemCalls || !address) {
      console.error("Cannot initialize player: system calls not ready");
      return;
    }

    try {
      console.log("Registering player on-chain...");
      const tx = await systemCalls.register_player();
      console.log("Player registered! Transaction:", tx.transaction_hash);
      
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
    loading: false,
    initializePlayer,
    updateGold,
    updateReputation,
    spendGold,
  };
};