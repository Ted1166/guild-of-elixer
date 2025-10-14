import { useState, useEffect } from "react";
import { useDojoContext } from "../contexts/DojoContext";
import { useDojoSetup } from "../contexts/DojoProvider";
import { usePlayerContext } from "../contexts/PlayerContext";
import type { Order } from "../../dojoConfig";

export const useOrders = () => {
  const { isConnected } = useDojoContext();
  const { systemCalls } = useDojoSetup();
  const { updateGold, updateReputation } = usePlayerContext();
  const [orders, setOrders] = useState<Order[]>([]);
  const [completingOrder, setCompletingOrder] = useState(false);

  useEffect(() => {
    if (!isConnected) return;

    // Load orders from localStorage
    const savedOrders = localStorage.getItem('orders');
    if (savedOrders) {
      setOrders(JSON.parse(savedOrders));
    } else {
      const defaultOrders: Order[] = [
        {
          id: 1,
          customer_name: "Village Elder",
          customer_tier: 1,
          recipe_id: 1,
          reward_gold: 50,
          reward_reputation: 10,
          expires_at: Date.now() + 300000,
          claimed_by: null,
          completed: false,
        },
        {
          id: 2,
          customer_name: "Knight Commander",
          customer_tier: 2,
          recipe_id: 2,
          reward_gold: 150,
          reward_reputation: 30,
          expires_at: Date.now() + 600000,
          claimed_by: null,
          completed: false,
        },
        {
          id: 3,
          customer_name: "Royal Wizard",
          customer_tier: 3,
          recipe_id: 3,
          reward_gold: 500,
          reward_reputation: 100,
          expires_at: Date.now() + 900000,
          claimed_by: null,
          completed: false,
        },
      ];
      setOrders(defaultOrders);
      localStorage.setItem('orders', JSON.stringify(defaultOrders));
    }
  }, [isConnected]);

  // Save orders whenever they change
  useEffect(() => {
    if (orders.length > 0) {
      localStorage.setItem('orders', JSON.stringify(orders));
    }
  }, [orders]);

  const completeOrder = async (orderId: number, potionId: number) => {
    try {
      setCompletingOrder(true);
      
      const order = orders.find(o => o.id === orderId);
      if (!order) return false;

      if (systemCalls) {
        try {
          await systemCalls.complete_order(orderId, potionId);
        } catch (error) {
          console.log("⚠️ On-chain complete failed:", error);
        }
      }
      
      // Update player stats
      updateGold(order.reward_gold);
      updateReputation(order.reward_reputation);
      
      // Remove completed order
      setOrders(prev => prev.filter(o => o.id !== orderId));
      
      return true;
    } catch (error) {
      console.error("Failed to complete order:", error);
      return false;
    } finally {
      setCompletingOrder(false);
    }
  };

  return {
    orders,
    completingOrder,
    completeOrder,
  };
};