import { CartridgeLogin } from "../components/CartridgeLogin";
import { PlayerInfo } from "../components/PlayerInfo";
import { IngredientShop } from "../components/IngredientShop";
import { BrewingLab } from "../components/BrewingLab";
import { OrderBoard } from "../components/OrderBoard";
import { DojoProvider, useDojoContext } from "../contexts/DojoContext";
import { Beaker, ShoppingCart, ScrollText } from "lucide-react";
import { useState } from "react";

const GameContent = () => {
  const { account } = useDojoContext();
  const [activeTab, setActiveTab] = useState("brewing");

  if (!account) {
    return <CartridgeLogin />;
  }

  return (
    <div className="min-h-screen bg-gradient-to-b from-purple-900 via-purple-800 to-indigo-900 p-6">
      <div className="max-w-7xl mx-auto space-y-6">
        <div className="text-center mb-8">
          <h1 className="text-5xl font-bold text-white mb-2">
            🧪 Potion Master's Guild
          </h1>
          <p className="text-purple-200 text-lg">
            Brew legendary potions and build your reputation
          </p>
        </div>

        <PlayerInfo />

        <div className="w-full">
          <div className="grid w-full grid-cols-3 gap-2 p-1 bg-black/40 backdrop-blur rounded-lg border border-purple-500/20 mb-6">
            <button
              onClick={() => setActiveTab("brewing")}
              className={`flex items-center justify-center gap-2 px-4 py-2 rounded-md font-medium transition-colors ${
                activeTab === "brewing"
                  ? "bg-purple-600 text-white"
                  : "text-purple-200 hover:text-white"
              }`}
            >
              <Beaker className="w-4 h-4" />
              Brewing Lab
            </button>
            <button
              onClick={() => setActiveTab("shop")}
              className={`flex items-center justify-center gap-2 px-4 py-2 rounded-md font-medium transition-colors ${
                activeTab === "shop"
                  ? "bg-purple-600 text-white"
                  : "text-purple-200 hover:text-white"
              }`}
            >
              <ShoppingCart className="w-4 h-4" />
              Market
            </button>
            <button
              onClick={() => setActiveTab("orders")}
              className={`flex items-center justify-center gap-2 px-4 py-2 rounded-md font-medium transition-colors ${
                activeTab === "orders"
                  ? "bg-purple-600 text-white"
                  : "text-purple-200 hover:text-white"
              }`}
            >
              <ScrollText className="w-4 h-4" />
              Orders
            </button>
          </div>

          <div>
            {activeTab === "brewing" && <BrewingLab />}
            {activeTab === "shop" && <IngredientShop />}
            {activeTab === "orders" && <OrderBoard />}
          </div>
        </div>
      </div>
    </div>
  );
};

const Index = () => {
  return (
    <DojoProvider>
      <GameContent />
    </DojoProvider>
  );
};

export default Index;
