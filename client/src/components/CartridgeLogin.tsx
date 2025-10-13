import { useDojoContext } from "../contexts/DojoContext";
import { Sparkles, Wallet, LogOut, Crown, Shield } from "lucide-react";
import { motion } from "framer-motion";
import { useConnect } from "@starknet-react/core";

export const CartridgeLogin = () => {
  const { account, address, isConnected, isConnecting, disconnect } = useDojoContext();
  const { connect, connectors } = useConnect();

  if (isConnecting) {
    return (
      <div className="flex min-h-screen items-center justify-center bg-gradient-to-b from-purple-900 via-purple-800 to-indigo-900">
        <motion.div
          initial={{ opacity: 0, scale: 0.9 }}
          animate={{ opacity: 1, scale: 1 }}
          className="p-8 bg-black/40 backdrop-blur rounded-lg border border-purple-500/20"
        >
          <div className="flex items-center gap-3">
            <motion.div
              animate={{ rotate: 360 }}
              transition={{ repeat: Infinity, duration: 1, ease: "linear" }}
            >
              <Sparkles className="w-6 h-6 text-purple-400" />
            </motion.div>
            <p className="text-white text-lg">Connecting wallet...</p>
          </div>
        </motion.div>
      </div>
    );
  }

  if (!isConnected) {
    // Get connector info
    const cartridgeConnector = connectors[0]; // Cartridge (Primary)
    const argentConnector = connectors[1];    // Argent
    const braavosConnector = connectors[2];   // Braavos

    return (
      <div className="flex min-h-screen items-center justify-center bg-gradient-to-b from-purple-900 via-purple-800 to-indigo-900 relative overflow-hidden">
        {/* Animated background elements */}
        <div className="absolute inset-0">
          <motion.div
            animate={{
              scale: [1, 1.2, 1],
              opacity: [0.3, 0.5, 0.3],
            }}
            transition={{
              repeat: Infinity,
              duration: 4,
              ease: "easeInOut",
            }}
            className="absolute top-1/4 left-1/4 w-64 h-64 bg-purple-500/20 rounded-full blur-3xl"
          />
          <motion.div
            animate={{
              scale: [1, 1.3, 1],
              opacity: [0.2, 0.4, 0.2],
            }}
            transition={{
              repeat: Infinity,
              duration: 5,
              ease: "easeInOut",
              delay: 1,
            }}
            className="absolute bottom-1/4 right-1/4 w-96 h-96 bg-pink-500/20 rounded-full blur-3xl"
          />
        </div>

        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.6 }}
          className="relative z-10 p-12 bg-black/40 backdrop-blur-xl rounded-2xl border border-purple-500/20 max-w-md w-full text-center shadow-2xl"
        >
          {/* Logo/Icon */}
          <motion.div
            animate={{
              rotate: [0, 5, -5, 0],
              scale: [1, 1.05, 1],
            }}
            transition={{
              repeat: Infinity,
              duration: 3,
              ease: "easeInOut",
            }}
            className="mb-6"
          >
            <div className="w-20 h-20 mx-auto bg-gradient-to-br from-purple-500 to-pink-500 rounded-2xl flex items-center justify-center shadow-lg shadow-purple-500/50">
              <Sparkles className="w-10 h-10 text-white" />
            </div>
          </motion.div>

          {/* Title */}
          <motion.h1
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            transition={{ delay: 0.2 }}
            className="text-4xl font-bold text-white mb-3 bg-gradient-to-r from-purple-400 to-pink-400 bg-clip-text text-transparent"
          >
            Potion Master's Guild
          </motion.h1>

          {/* Subtitle */}
          <motion.p
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            transition={{ delay: 0.3 }}
            className="text-purple-200 mb-8 text-lg"
          >
            Choose your wallet to enter the mystical world of alchemy
          </motion.p>

          {/* Wallet Options */}
          <div className="space-y-3 mb-6">
            {/* Cartridge - Primary/Recommended */}
            <motion.button
              initial={{ opacity: 0, x: -20 }}
              animate={{ opacity: 1, x: 0 }}
              transition={{ delay: 0.4 }}
              whileHover={{ scale: 1.02 }}
              whileTap={{ scale: 0.98 }}
              onClick={() => connect({ connector: cartridgeConnector })}
              className="w-full px-6 py-4 bg-gradient-to-r from-purple-600 to-pink-600 hover:from-purple-700 hover:to-pink-700 text-white rounded-xl font-semibold text-lg transition-all flex items-center justify-between gap-3 shadow-lg shadow-purple-500/50 border-2 border-purple-400/50"
            >
              <div className="flex items-center gap-3">
                <Crown className="h-6 w-6" />
                <div className="text-left">
                  <div className="font-bold">Cartridge Controller</div>
                  <div className="text-xs text-purple-200">Recommended • No setup needed</div>
                </div>
              </div>
              <Sparkles className="h-5 w-5" />
            </motion.button>

            {/* Argent */}
            <motion.button
              initial={{ opacity: 0, x: -20 }}
              animate={{ opacity: 1, x: 0 }}
              transition={{ delay: 0.5 }}
              whileHover={{ scale: 1.02 }}
              whileTap={{ scale: 0.98 }}
              onClick={() => connect({ connector: argentConnector })}
              className="w-full px-6 py-4 bg-black/30 hover:bg-black/50 text-white rounded-xl font-semibold transition-all flex items-center justify-between gap-3 border border-purple-500/20 hover:border-purple-500/40"
            >
              <div className="flex items-center gap-3">
                <Shield className="h-5 w-5 text-orange-400" />
                <span>Argent Wallet</span>
              </div>
              <div className="text-xs text-purple-300">Sepolia</div>
            </motion.button>

            {/* Braavos */}
            <motion.button
              initial={{ opacity: 0, x: -20 }}
              animate={{ opacity: 1, x: 0 }}
              transition={{ delay: 0.6 }}
              whileHover={{ scale: 1.02 }}
              whileTap={{ scale: 0.98 }}
              onClick={() => connect({ connector: braavosConnector })}
              className="w-full px-6 py-4 bg-black/30 hover:bg-black/50 text-white rounded-xl font-semibold transition-all flex items-center justify-between gap-3 border border-purple-500/20 hover:border-purple-500/40"
            >
              <div className="flex items-center gap-3">
                <Wallet className="h-5 w-5 text-blue-400" />
                <span>Braavos Wallet</span>
              </div>
              <div className="text-xs text-purple-300">Sepolia</div>
            </motion.button>
          </div>

          {/* Features */}
          <motion.div
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            transition={{ delay: 0.7 }}
            className="mb-6 space-y-2 text-left"
          >
            {[
              "🧪 Brew legendary potions",
              "📜 Discover rare recipes",
              "👑 Serve noble customers",
              "⭐ Build your reputation",
            ].map((feature, index) => (
              <motion.div
                key={index}
                initial={{ x: -20, opacity: 0 }}
                animate={{ x: 0, opacity: 1 }}
                transition={{ delay: 0.8 + index * 0.1 }}
                className="flex items-center gap-2 text-purple-200 text-sm"
              >
                <div className="w-1.5 h-1.5 bg-purple-400 rounded-full" />
                <span>{feature}</span>
              </motion.div>
            ))}
          </motion.div>

          {/* Info text */}
          <motion.p
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            transition={{ delay: 1.2 }}
            className="text-xs text-purple-300"
          >
            Playing on Starknet Sepolia Testnet
          </motion.p>
        </motion.div>
      </div>
    );
  }

  // Connected state - show in top right corner
  return (
    <motion.div
      initial={{ opacity: 0, y: -20 }}
      animate={{ opacity: 1, y: 0 }}
      className="fixed top-4 right-4 z-50"
    >
      <div className="flex items-center gap-3 px-4 py-2 bg-black/40 backdrop-blur rounded-lg border border-purple-500/20">
        <div className="flex items-center gap-2">
          <div className="w-2 h-2 bg-green-400 rounded-full animate-pulse" />
          <span className="text-purple-200 text-sm">
            {address?.slice(0, 6)}...{address?.slice(-4)}
          </span>
        </div>
        <motion.button
          whileHover={{ scale: 1.1 }}
          whileTap={{ scale: 0.9 }}
          onClick={disconnect}
          className="p-1.5 hover:bg-purple-500/20 rounded-md transition-colors"
          title="Disconnect"
        >
          <LogOut className="w-4 h-4 text-purple-400" />
        </motion.button>
      </div>
    </motion.div>
  );
};