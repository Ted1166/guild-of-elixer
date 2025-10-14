import { CartridgeLogin } from "../components/CartridgeLogin";
import { PlayerInfo } from "../components/PlayerInfo";
import { IngredientShop } from "../components/IngredientShop";
import { BrewingLab } from "../components/BrewingLab";
import { OrderBoard } from "../components/OrderBoard";
import { RecipeDiscovery } from "../components/RecipeDiscovery";
import { Tutorial } from "../components/Tutorial";
import { useDojoContext } from "../contexts/DojoContext";
import { Beaker, ShoppingCart, ScrollText, HelpCircle, Sparkles } from "lucide-react";
import { useState, useEffect } from "react";
import { motion, AnimatePresence } from "framer-motion";

const GameContent = () => {
  const { isConnected } = useDojoContext();
  const [activeTab, setActiveTab] = useState("brewing");
  const [showTutorial, setShowTutorial] = useState(false);

  // Show tutorial on first visit
  useEffect(() => {
    if (isConnected) {
      const hasSeenTutorial = localStorage.getItem("hasSeenTutorial");
      if (!hasSeenTutorial) {
        setShowTutorial(true);
        localStorage.setItem("hasSeenTutorial", "true");
      }
    }
  }, [isConnected]);

  if (!isConnected) {
    return <CartridgeLogin />;
  }

  return (
    <div className="min-h-screen bg-gradient-to-b from-purple-900 via-purple-800 to-indigo-900 p-6">
      {/* Tutorial Modal */}
      <AnimatePresence>
        {showTutorial && <Tutorial onClose={() => setShowTutorial(false)} />}
      </AnimatePresence>

      {/* Connected wallet indicator */}
      <CartridgeLogin />

      <div className="max-w-7xl mx-auto space-y-6">
        {/* Header with Help button */}
        <motion.div
          initial={{ opacity: 0, y: -20 }}
          animate={{ opacity: 1, y: 0 }}
          className="text-center mb-8"
        >
          <div className="flex items-center justify-center gap-4 mb-2">
            <h1 className="text-5xl font-bold text-white">
              🧪 Potion Master's Guild
            </h1>
            <motion.button
              whileHover={{ scale: 1.1 }}
              whileTap={{ scale: 0.9 }}
              onClick={() => setShowTutorial(true)}
              className="p-2 bg-purple-500/20 hover:bg-purple-500/30 rounded-full border border-purple-500/30 transition-all"
              title="Show Tutorial"
            >
              <HelpCircle className="w-6 h-6 text-purple-300" />
            </motion.button>
          </div>
          <p className="text-purple-200 text-lg">
            Brew legendary potions and build your reputation
          </p>
        </motion.div>

        <PlayerInfo />

        <div className="w-full">
          {/* Tab Navigation - ADD DISCOVERY TAB */}
          <div className="grid w-full grid-cols-4 gap-2 p-1 bg-black/40 backdrop-blur rounded-lg border border-purple-500/20 mb-6">
            {[
              { id: "brewing", icon: Beaker, label: "Brewing Lab" },
              { id: "shop", icon: ShoppingCart, label: "Market" },
              { id: "orders", icon: ScrollText, label: "Orders" },
              { id: "discovery", icon: Sparkles, label: "Discovery" },
            ].map((tab) => (
              <motion.button
                key={tab.id}
                data-tab={tab.id}  // ADD THIS FOR TAB SWITCHING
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

          {/* Tab Content - UPDATE THIS SECTION */}
          <AnimatePresence mode="wait">
            <motion.div
              key={activeTab}
              initial={{ opacity: 0, y: 20 }}
              animate={{ opacity: 1, y: 0 }}
              exit={{ opacity: 0, y: -20 }}
              transition={{ duration: 0.3 }}
            >
              {activeTab === "brewing" && (
                <BrewingLab onSwitchToMarket={() => setActiveTab("shop")} />
              )}
              {activeTab === "shop" && <IngredientShop />}
              {activeTab === "orders" && <OrderBoard />}
              {activeTab === "discovery" && <RecipeDiscovery />}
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