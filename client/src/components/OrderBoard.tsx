import { useOrders } from "../hooks/useOrders";
import { ScrollText, Coins, TrendingUp, Clock, User } from "lucide-react";
import { useEffect, useState } from "react";

const TIER_COLORS: Record<number, string> = {
  1: "bg-gray-500",
  2: "bg-blue-500",
  3: "bg-purple-500",
};

const TIER_NAMES: Record<number, string> = {
  1: "Common",
  2: "Noble",
  3: "Royal",
};

export const OrderBoard = () => {
  const { orders, completingOrder, completeOrder } = useOrders();
  const [timeRemaining, setTimeRemaining] = useState<Record<number, number>>({});

  useEffect(() => {
    const interval = setInterval(() => {
      const newTimes: Record<number, number> = {};
      orders.forEach(order => {
        const remaining = Math.max(0, order.expires_at - Date.now());
        newTimes[order.id] = remaining;
      });
      setTimeRemaining(newTimes);
    }, 1000);

    return () => clearInterval(interval);
  }, [orders]);

  const formatTime = (ms: number) => {
    const minutes = Math.floor(ms / 60000);
    const seconds = Math.floor((ms % 60000) / 1000);
    return `${minutes}:${seconds.toString().padStart(2, "0")}`;
  };

  const handleComplete = async (orderId: number) => {
    await completeOrder(orderId, 1);
  };

  return (
    <div className="p-6 bg-black/40 backdrop-blur rounded-lg border border-purple-500/20">
      <h2 className="text-2xl font-bold text-white mb-4 flex items-center gap-2">
        <ScrollText className="w-6 h-6" />
        Order Board
      </h2>
      <div className="space-y-3">
        {orders.length === 0 ? (
          <p className="text-purple-200 text-center py-8">
            No orders available. Check back later!
          </p>
        ) : (
          orders.map((order) => (
            <div
              key={order.id}
              className="p-4 bg-black/30 rounded-lg border border-purple-500/10"
            >
              <div className="flex items-start justify-between mb-3">
                <div className="flex items-center gap-3">
                  <User className="w-5 h-5 text-purple-400" />
                  <div>
                    <div className="flex items-center gap-2">
                      <span className="text-white font-semibold">{order.customer_name}</span>
                      <span className={`${TIER_COLORS[order.customer_tier]} text-white text-xs px-2 py-1 rounded-full`}>
                        {TIER_NAMES[order.customer_tier]}
                      </span>
                    </div>
                    <div className="flex items-center gap-2 text-sm text-purple-200 mt-1">
                      <Clock className="w-4 h-4" />
                      <span>{formatTime(timeRemaining[order.id] || 0)} remaining</span>
                    </div>
                  </div>
                </div>
              </div>
              <div className="flex items-center justify-between">
                <div className="flex gap-4 text-sm">
                  <div className="flex items-center gap-1 text-yellow-400">
                    <Coins className="w-4 h-4" />
                    <span>{order.reward_gold} gold</span>
                  </div>
                  <div className="flex items-center gap-1 text-blue-400">
                    <TrendingUp className="w-4 h-4" />
                    <span>{order.reward_reputation} rep</span>
                  </div>
                </div>
                <button
                  onClick={() => handleComplete(order.id)}
                  disabled={completingOrder}
                  className="px-4 py-2 bg-purple-600 hover:bg-purple-700 disabled:opacity-50 disabled:cursor-not-allowed text-white text-sm rounded-lg font-semibold transition-colors"
                >
                  Complete
                </button>
              </div>
            </div>
          ))
        )}
      </div>
    </div>
  );
};
