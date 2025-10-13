import { useOrders } from "../hooks/useOrders";
import { ScrollText, Coins, TrendingUp, Clock, User, Zap, AlertCircle } from "lucide-react";
import { useEffect, useState } from "react";
import { motion, AnimatePresence } from "framer-motion";
import ConfettiExplosion from "react-confetti-explosion";

const TIER_COLORS: Record<number, string> = {
  1: "from-gray-500 to-gray-700",
  2: "from-blue-500 to-blue-700",
  3: "from-purple-500 to-pink-600",
};

const TIER_NAMES: Record<number, string> = {
  1: "Common",
  2: "Noble",
  3: "Royal",
};

const TIER_BORDER: Record<number, string> = {
  1: "border-gray-500/30",
  2: "border-blue-500/30",
  3: "border-purple-500/30",
};

const TIER_GLOW: Record<number, string> = {
  1: "shadow-gray-500/20",
  2: "shadow-blue-500/30",
  3: "shadow-purple-500/50",
};

// Customer avatars using emojis
const CUSTOMER_AVATARS: Record<string, string> = {
  "Village Elder": "👴",
  "Knight Commander": "⚔️",
  "Royal Wizard": "🧙‍♂️",
};

export const OrderBoard = () => {
  const { orders, completingOrder, completeOrder } = useOrders();
  const [timeRemaining, setTimeRemaining] = useState<Record<number, number>>({});
  const [completedOrderId, setCompletedOrderId] = useState<number | null>(null);
  const [showConfetti, setShowConfetti] = useState(false);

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

  const getUrgencyLevel = (ms: number) => {
    const minutes = ms / 60000;
    if (minutes < 2) return "critical";
    if (minutes < 5) return "urgent";
    return "normal";
  };

  const handleComplete = async (orderId: number) => {
    setCompletedOrderId(orderId);
    setShowConfetti(true);
    
    await completeOrder(orderId, 1);
    
    setTimeout(() => {
      setShowConfetti(false);
      setCompletedOrderId(null);
    }, 3000);
  };

  return (
    <div className="p-6 bg-black/40 backdrop-blur rounded-lg border border-purple-500/20 relative overflow-hidden">
      {/* Confetti for completed orders */}
      {showConfetti && (
        <div className="fixed top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 z-50 pointer-events-none">
          <ConfettiExplosion
            force={0.8}
            duration={3000}
            particleCount={150}
            width={1200}
          />
        </div>
      )}

      {/* Background particles */}
      <div className="absolute inset-0 overflow-hidden pointer-events-none">
        {[...Array(8)].map((_, i) => (
          <motion.div
            key={i}
            className="absolute w-2 h-2 bg-purple-400/30 rounded-full"
            initial={{ x: Math.random() * 100 + "%", y: Math.random() * 100 + "%" }}
            animate={{
              x: [null, Math.random() * 100 + "%"],
              y: [null, Math.random() * 100 + "%"],
            }}
            transition={{
              duration: 10 + Math.random() * 10,
              repeat: Infinity,
              repeatType: "reverse",
            }}
          />
        ))}
      </div>

      <div className="relative z-10">
        <div className="flex items-center justify-between mb-6">
          <h2 className="text-2xl font-bold text-white flex items-center gap-2">
            <ScrollText className="w-6 h-6" />
            Order Board
          </h2>
          <div className="px-3 py-1 bg-purple-500/20 rounded-full border border-purple-500/30">
            <span className="text-sm text-purple-300 font-semibold">
              {orders.length} Active {orders.length === 1 ? "Order" : "Orders"}
            </span>
          </div>
        </div>

        <div className="space-y-4">
          <AnimatePresence mode="popLayout">
            {orders.length === 0 ? (
              <motion.div
                initial={{ opacity: 0, scale: 0.9 }}
                animate={{ opacity: 1, scale: 1 }}
                exit={{ opacity: 0, scale: 0.9 }}
                className="text-center py-12"
              >
                <ScrollText className="w-16 h-16 text-purple-400/50 mx-auto mb-4" />
                <p className="text-purple-300 text-lg mb-2">
                  No orders available right now
                </p>
                <p className="text-purple-400/70 text-sm">
                  Check back later for new customers!
                </p>
              </motion.div>
            ) : (
              orders.map((order, index) => {
                const timeLeft = timeRemaining[order.id] || 0;
                const urgency = getUrgencyLevel(timeLeft);
                const isCompleting = completedOrderId === order.id;

                return (
                  <motion.div
                    key={order.id}
                    layout
                    initial={{ opacity: 0, x: -50 }}
                    animate={{ opacity: 1, x: 0 }}
                    exit={{ opacity: 0, x: 50, scale: 0.8 }}
                    transition={{ delay: index * 0.1 }}
                    className={`p-5 rounded-xl border backdrop-blur relative overflow-hidden ${
                      urgency === "critical"
                        ? "bg-red-900/20 border-red-500/50 shadow-lg shadow-red-500/20"
                        : urgency === "urgent"
                        ? "bg-orange-900/20 border-orange-500/40 shadow-lg shadow-orange-500/20"
                        : "bg-black/30 " + TIER_BORDER[order.customer_tier]
                    } ${TIER_GLOW[order.customer_tier]}`}
                  >
                    {/* Tier glow background */}
                    <div className={`absolute inset-0 bg-gradient-to-br ${TIER_COLORS[order.customer_tier]} opacity-5`} />

                    {/* Urgency pulse effect */}
                    {urgency === "critical" && (
                      <motion.div
                        className="absolute inset-0 bg-red-500/10"
                        animate={{ opacity: [0, 0.3, 0] }}
                        transition={{ duration: 1, repeat: Infinity }}
                      />
                    )}

                    <div className="relative z-10">
                      <div className="flex items-start justify-between mb-4">
                        {/* Customer Info */}
                        <div className="flex items-start gap-4">
                          {/* Avatar */}
                          <motion.div
                            whileHover={{ scale: 1.1, rotate: 5 }}
                            className={`w-14 h-14 rounded-full bg-gradient-to-br ${TIER_COLORS[order.customer_tier]} flex items-center justify-center text-2xl shadow-lg`}
                          >
                            {CUSTOMER_AVATARS[order.customer_name] || "👤"}
                          </motion.div>

                          <div className="flex-1">
                            {/* Name and Tier */}
                            <div className="flex items-center gap-2 mb-2">
                              <span className="text-white font-bold text-lg">
                                {order.customer_name}
                              </span>
                              <span className={`text-xs px-3 py-1 rounded-full bg-gradient-to-r ${TIER_COLORS[order.customer_tier]} text-white font-semibold shadow-md`}>
                                {TIER_NAMES[order.customer_tier]}
                              </span>
                            </div>

                            {/* Timer */}
                            <div className="flex items-center gap-2">
                              <motion.div
                                animate={
                                  urgency === "critical"
                                    ? { scale: [1, 1.2, 1] }
                                    : {}
                                }
                                transition={{ duration: 0.5, repeat: Infinity }}
                              >
                                <Clock
                                  className={`w-4 h-4 ${
                                    urgency === "critical"
                                      ? "text-red-400"
                                      : urgency === "urgent"
                                      ? "text-orange-400"
                                      : "text-purple-400"
                                  }`}
                                />
                              </motion.div>
                              <span
                                className={`text-sm font-mono font-semibold ${
                                  urgency === "critical"
                                    ? "text-red-300"
                                    : urgency === "urgent"
                                    ? "text-orange-300"
                                    : "text-purple-300"
                                }`}
                              >
                                {formatTime(timeLeft)} remaining
                              </span>
                              {urgency === "critical" && (
                                <motion.div
                                  animate={{ rotate: [0, 10, -10, 0] }}
                                  transition={{ duration: 0.5, repeat: Infinity }}
                                >
                                  <AlertCircle className="w-4 h-4 text-red-400" />
                                </motion.div>
                              )}
                            </div>

                            {/* Progress bar */}
                            <div className="mt-2 h-1.5 bg-black/30 rounded-full overflow-hidden">
                              <motion.div
                                className={`h-full ${
                                  urgency === "critical"
                                    ? "bg-red-500"
                                    : urgency === "urgent"
                                    ? "bg-orange-500"
                                    : "bg-purple-500"
                                }`}
                                initial={{ width: "100%" }}
                                animate={{
                                  width: `${Math.max(0, (timeLeft / (order.expires_at - (order.expires_at - 900000))) * 100)}%`,
                                }}
                              />
                            </div>
                          </div>
                        </div>
                      </div>

                      {/* Rewards and Action */}
                      <div className="flex items-center justify-between pt-3 border-t border-white/10">
                        {/* Rewards */}
                        <div className="flex gap-4">
                          <motion.div
                            whileHover={{ scale: 1.05 }}
                            className="flex items-center gap-2 px-3 py-2 bg-yellow-500/10 rounded-lg border border-yellow-500/20"
                          >
                            <Coins className="w-5 h-5 text-yellow-400" />
                            <span className="text-yellow-300 font-bold">
                              {order.reward_gold}
                            </span>
                          </motion.div>
                          <motion.div
                            whileHover={{ scale: 1.05 }}
                            className="flex items-center gap-2 px-3 py-2 bg-blue-500/10 rounded-lg border border-blue-500/20"
                          >
                            <TrendingUp className="w-5 h-5 text-blue-400" />
                            <span className="text-blue-300 font-bold">
                              {order.reward_reputation}
                            </span>
                          </motion.div>
                        </div>

                        {/* Complete Button */}
                        <motion.button
                          whileHover={{ scale: 1.05 }}
                          whileTap={{ scale: 0.95 }}
                          onClick={() => handleComplete(order.id)}
                          disabled={completingOrder || isCompleting}
                          className={`px-6 py-3 rounded-lg font-bold transition-all flex items-center gap-2 shadow-lg ${
                            isCompleting
                              ? "bg-green-600 text-white"
                              : urgency === "critical"
                              ? "bg-gradient-to-r from-red-600 to-orange-600 hover:from-red-700 hover:to-orange-700 text-white shadow-red-500/50"
                              : "bg-gradient-to-r from-purple-600 to-pink-600 hover:from-purple-700 hover:to-pink-700 text-white shadow-purple-500/50"
                          } disabled:opacity-50 disabled:cursor-not-allowed`}
                        >
                          {isCompleting ? (
                            <>
                              <Zap className="h-5 w-5" />
                              Completed!
                            </>
                          ) : (
                            <>
                              <Zap className="h-5 w-5" />
                              Complete
                            </>
                          )}
                        </motion.button>
                      </div>

                      {/* Urgent indicator */}
                      {urgency === "critical" && (
                        <motion.div
                          initial={{ opacity: 0, y: 10 }}
                          animate={{ opacity: 1, y: 0 }}
                          className="mt-3 px-3 py-2 bg-red-500/20 border border-red-500/30 rounded-lg flex items-center gap-2"
                        >
                          <AlertCircle className="w-4 h-4 text-red-400" />
                          <span className="text-red-300 text-sm font-semibold">
                            ⚠️ URGENT! This order expires soon!
                          </span>
                        </motion.div>
                      )}
                    </div>
                  </motion.div>
                );
              })
            )}
          </AnimatePresence>
        </div>
      </div>
    </div>
  );
};