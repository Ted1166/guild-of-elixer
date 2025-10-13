import { useState, useEffect } from "react";
import { useDojoContext } from "../contexts/DojoContext";
import type { Order } from "../../dojoConfig";

export const useOrders = () => {
  const { isConnected } = useDojoContext();
  const [orders, setOrders] = useState<Order[]>([]);
  const [completingOrder, setCompletingOrder] = useState(false);

  useEffect(() => {
    if (!isConnected) return;

    // Mock orders
    setOrders([
      {
        id: 1,
        customer_name: "Village Elder",
        customer_tier: 1,
        potion_id: 1,
        reward_gold: 50,
        reward_reputation: 10,
        expires_at: Date.now() + 300000, // 5 minutes
      },
      {
        id: 2,
        customer_name: "Knight Commander",
        customer_tier: 2,
        potion_id: 2,
        reward_gold: 150,
        reward_reputation: 30,
        expires_at: Date.now() + 600000, // 10 minutes
      },
      {
        id: 3,
        customer_name: "Royal Wizard",
        customer_tier: 3,
        potion_id: 3,
        reward_gold: 500,
        reward_reputation: 100,
        expires_at: Date.now() + 900000, // 15 minutes
      },
    ]);
  }, [isConnected]);

  const completeOrder = async (orderId: number, potionId: number) => {
    try {
      setCompletingOrder(true);
      
      console.log(`Completing order ${orderId} with potion ${potionId}`);
      
      // Simulate completion
      await new Promise(resolve => setTimeout(resolve, 1000));
      
      setOrders(prev => prev.filter(order => order.id !== orderId));
      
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