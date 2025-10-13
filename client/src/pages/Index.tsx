import { CartridgeLogin } from "../components/CartridgeLogin";
import { PlayerInfo } from "../components/PlayerInfo";
import { IngredientShop } from "../components/IngredientShop";
import { BrewingLab } from "../components/BrewingLab";
import { OrderBoard } from "../components/OrderBoard";
import { useDojoContext } from "../contexts/DojoContext";
import { Beaker, ShoppingCart, ScrollText } from "lucide-react";
import { useState } from "react";
import { motion, AnimatePresence } from "framer-motion";

const GameContent = () => {
  const { isConnected } = useDojoContext();
  const [activeTab, setActiveTab] = useState("brewing");

  if (!isConnected) {
    return <CartridgeLogin />;
  }

  return (
    <div className="min-h-screen bg-gradient-to-b from-purple-900 via-purple-800 to-indigo-900 p-6">
      {/* Show connected wallet in corner */}
      <CartridgeLogin />

      <div className="max-w-7xl mx-auto space-y-6">
        <motion.div
          initial={{ opacity: 0, y: -20 }}
          animate={{ opacity: 1, y: 0 }}
          className="text-center mb-8"
        >
          <h1 className="text-5xl font-bold text-white mb-2">
            🧪 Potion Master's Guild
          </h1>
          <p className="text-purple-200 text-lg">
            Brew legendary potions and build your reputation
          </p>
        </motion.div>

        <PlayerInfo />

        <div className="w-full">
          <div className="grid w-full grid-cols-3 gap-2 p-1 bg-black/40 backdrop-blur rounded-lg border border-purple-500/20 mb-6">
            {[
              { id: "brewing", icon: Beaker, label: "Brewing Lab" },
              { id: "shop", icon: ShoppingCart, label: "Market" },
              { id: "orders", icon: ScrollText, label: "Orders" },
            ].map((tab) => (
              <motion.button
                key={tab.id}
                whileHover={{ scale: 1.02 }}
                whileTap={{ scale: 0.98 }}
                onClick={() => setActiveTab(tab.id)}
                className={`flex items-center justify-center gap-2 px-4 py-2 rounded-md font-medium transition-all ${
                  activeTab === tab.id
                    ? "bg-purple-600 text-white shadow-lg shadow-purple-500/50"
                    : "text-purple-200 hover:text-white hover:bg-purple-500/20"
                }`}
              >
                <tab.icon className="w-4 h-4" />
                {tab.label}
              </motion.button>
            ))}
          </div>

          <AnimatePresence mode="wait">
            <motion.div
              key={activeTab}
              initial={{ opacity: 0, y: 20 }}
              animate={{ opacity: 1, y: 0 }}
              exit={{ opacity: 0, y: -20 }}
              transition={{ duration: 0.3 }}
            >
              {activeTab === "brewing" && <BrewingLab />}
              {activeTab === "shop" && <IngredientShop />}
              {activeTab === "orders" && <OrderBoard />}
            </motion.div>
          </AnimatePresence>
        </div>
      </div>
    </div>
  );
};

const Index = () => {
  return <GameContent />;
};

export default Index;