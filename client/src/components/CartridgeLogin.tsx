import { useDojoContext } from "../contexts/DojoContext";
import { Sparkles, Wallet } from "lucide-react";

export const CartridgeLogin = () => {
  const { account, isInitialized, burnerManager } = useDojoContext();

  const handleLogin = async () => {
    try {
      if (burnerManager) {
        await burnerManager.create();
      }
    } catch (error) {
      console.error("Failed to create burner account:", error);
    }
  };

  if (!isInitialized) {
    return (
      <div className="flex min-h-screen items-center justify-center bg-gradient-to-b from-purple-900 via-purple-800 to-indigo-900">
        <div className="p-8 bg-black/40 backdrop-blur rounded-lg border border-purple-500/20">
          <p className="text-white text-lg">Initializing Dojo...</p>
        </div>
      </div>
    );
  }

  if (!account) {
    return (
      <div className="flex min-h-screen items-center justify-center bg-gradient-to-b from-purple-900 via-purple-800 to-indigo-900">
        <div className="p-12 bg-black/40 backdrop-blur rounded-lg border border-purple-500/20 max-w-md text-center">
          <Sparkles className="w-16 h-16 mx-auto mb-6 text-purple-400" />
          <h1 className="text-4xl font-bold text-white mb-4">
            Potion Master's Guild
          </h1>
          <p className="text-purple-200 mb-8">
            Enter the mystical world of alchemy. Brew potions, serve customers, and become a legendary Potion Master!
          </p>
          <button 
            onClick={handleLogin}
            className="w-full px-6 py-3 bg-purple-600 hover:bg-purple-700 text-white rounded-lg font-semibold transition-colors flex items-center justify-center gap-2"
          >
            <Wallet className="h-5 w-5" />
            Enter the Guild
          </button>
        </div>
      </div>
    );
  }

  return null;
};
