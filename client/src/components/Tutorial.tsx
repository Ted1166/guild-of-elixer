import { useState } from "react";
import { motion, AnimatePresence } from "framer-motion";
import { X, ArrowRight, Beaker, ShoppingCart, ScrollText, Sparkles, Target, Coins, TrendingUp } from "lucide-react";

interface TutorialProps {
  onClose: () => void;
}

const TUTORIAL_STEPS = [
  {
    title: "Welcome, Alchemist! 🧙‍♂️",
    content: "Welcome to the Potion Master's Guild! You're a novice alchemist starting your journey to become a legendary potion master.",
    icon: Sparkles,
    image: "✨",
  },
  {
    title: "Your Goal 🎯",
    content: "Brew potions for NPCs (customers), earn gold and reputation, unlock recipes, and climb the ranks from Novice to Master Alchemist!",
    icon: Target,
    image: "👑",
  },
  {
    title: "Step 1: Buy Ingredients 🛒",
    content: "Visit the Market tab to purchase ingredients. Each ingredient has a rarity (Common, Rare, Epic) and costs gold. Click cards to see details!",
    icon: ShoppingCart,
    image: "🌙",
  },
  {
    title: "Step 2: Brew Potions 🧪",
    content: "Go to the Brewing Lab and select a recipe. If you have the required ingredients, click 'Brew Potion' and watch the magic happen! Your ingredients will be consumed.",
    icon: Beaker,
    image: "⚗️",
  },
  {
    title: "Step 3: Complete Orders 📜",
    content: "NPCs appear on the Order Board with requests. They offer gold and reputation as rewards. Complete orders before time runs out! The timer shows urgency.",
    icon: ScrollText,
    image: "👴",
  },
  {
    title: "Reputation & Ranks 📈",
    content: "Earn reputation by fulfilling orders. Higher reputation unlocks new ranks (Novice → Apprentice → Adept → Expert → Master), better recipes, and prestige!",
    icon: TrendingUp,
    image: "⭐",
  },
  {
    title: "Discover New Recipes 🔮",
    content: "Visit the Discovery Lab to unlock mysterious recipes! Spend gold to discover new Tier 2 and Tier 3 potions. Each discovery also grants bonus reputation!",
    icon: Sparkles,
    image: "🔓",
  },
  {
    title: "NPCs (Customers) 👥",
    content: "Three types of NPCs visit your shop:\n\n👴 Common (Village folk) - Easy orders, 50 gold\n⚔️ Noble (Knights) - Medium difficulty, 150 gold\n🧙‍♂️ Royal (Wizards) - Rare potions, 500 gold!",
    icon: ScrollText,
    image: "🎭",
  },
  {
    title: "Time Management ⏰",
    content: "Orders have timers! Green = plenty of time, Orange = hurry up, Red = critical! Plan your brewing carefully. Buy ingredients, brew potions, fulfill orders!",
    icon: ScrollText,
    image: "⏰",
  },
  {
    title: "Ready to Begin! 🚀",
    content: "You start with 100 gold. Buy some ingredients from the Market, brew your first potion in the Brewing Lab, and serve your first customer. Good luck, Alchemist!",
    icon: Sparkles,
    image: "🎉",
  },
];

export const Tutorial = ({ onClose }: TutorialProps) => {
  const [currentStep, setCurrentStep] = useState(0);
  const step = TUTORIAL_STEPS[currentStep];
  const Icon = step.icon;

  const handleNext = () => {
    if (currentStep < TUTORIAL_STEPS.length - 1) {
      setCurrentStep(currentStep + 1);
    } else {
      onClose();
    }
  };

  const handlePrevious = () => {
    if (currentStep > 0) {
      setCurrentStep(currentStep - 1);
    }
  };

  const handleBackgroundClick = (e: React.MouseEvent<HTMLDivElement>) => {
    // Only close if clicking the backdrop, not the modal content
    if (e.target === e.currentTarget) {
      onClose();
    }
  };

  return (
    <motion.div
      initial={{ opacity: 0 }}
      animate={{ opacity: 1 }}
      exit={{ opacity: 0 }}
      className="fixed inset-0 bg-black/80 backdrop-blur-sm z-50 flex items-center justify-center p-4"
      onClick={handleBackgroundClick}
    >
      <motion.div
        initial={{ scale: 0.9, y: 20 }}
        animate={{ scale: 1, y: 0 }}
        exit={{ scale: 0.9, y: 20 }}
        onClick={(e) => e.stopPropagation()}
        className="relative max-w-2xl w-full bg-gradient-to-br from-purple-900 to-indigo-900 rounded-2xl border border-purple-500/30 shadow-2xl overflow-hidden"
      >
        {/* Animated background */}
        <div className="absolute inset-0 overflow-hidden pointer-events-none">
          {[...Array(10)].map((_, i) => (
            <motion.div
              key={i}
              className="absolute w-1 h-1 bg-purple-400/30 rounded-full"
              initial={{ x: Math.random() * 100 + "%", y: Math.random() * 100 + "%" }}
              animate={{
                y: [null, Math.random() * 100 + "%"],
                opacity: [0.3, 0.7, 0.3],
              }}
              transition={{
                duration: 3 + Math.random() * 2,
                repeat: Infinity,
                repeatType: "reverse",
              }}
            />
          ))}
        </div>

        {/* Close button - FIXED */}
        <motion.button
          whileHover={{ scale: 1.1 }}
          whileTap={{ scale: 0.9 }}
          onClick={onClose}
          className="absolute top-4 right-4 z-10 p-2 hover:bg-white/10 rounded-lg transition-colors"
        >
          <X className="w-6 h-6 text-white" />
        </motion.button>

        {/* Content */}
        <div className="relative z-10 p-8">
          {/* Progress bar */}
          <div className="mb-6">
            <div className="flex items-center justify-between text-sm text-purple-300 mb-2">
              <span>Tutorial Progress</span>
              <span>{currentStep + 1} / {TUTORIAL_STEPS.length}</span>
            </div>
            <div className="h-2 bg-black/30 rounded-full overflow-hidden">
              <motion.div
                className="h-full bg-gradient-to-r from-purple-500 to-pink-500"
                initial={{ width: 0 }}
                animate={{ width: `${((currentStep + 1) / TUTORIAL_STEPS.length) * 100}%` }}
                transition={{ duration: 0.3 }}
              />
            </div>
          </div>

          <AnimatePresence mode="wait">
            <motion.div
              key={currentStep}
              initial={{ opacity: 0, x: 20 }}
              animate={{ opacity: 1, x: 0 }}
              exit={{ opacity: 0, x: -20 }}
              transition={{ duration: 0.3 }}
            >
              {/* Icon */}
              <div className="flex items-center justify-center mb-6">
                <motion.div
                  animate={{
                    scale: [1, 1.1, 1],
                    rotate: [0, 5, -5, 0],
                  }}
                  transition={{
                    duration: 2,
                    repeat: Infinity,
                  }}
                  className="text-7xl"
                >
                  {step.image}
                </motion.div>
              </div>

              {/* Title */}
              <h2 className="text-3xl font-bold text-white text-center mb-4">
                {step.title}
              </h2>

              {/* Content */}
              <div className="bg-black/30 backdrop-blur rounded-xl p-6 mb-6">
                <p className="text-purple-200 text-lg leading-relaxed whitespace-pre-line">
                  {step.content}
                </p>
              </div>

              {/* Icon indicator */}
              <div className="flex justify-center mb-6">
                <div className="p-3 bg-purple-500/20 rounded-full border border-purple-500/30">
                  <Icon className="w-6 h-6 text-purple-400" />
                </div>
              </div>
            </motion.div>
          </AnimatePresence>

          {/* Navigation */}
          <div className="flex items-center justify-between">
            <button
              onClick={handlePrevious}
              disabled={currentStep === 0}
              className="px-6 py-3 bg-purple-500/20 hover:bg-purple-500/30 disabled:opacity-50 disabled:cursor-not-allowed text-white rounded-lg font-semibold transition-all flex items-center gap-2"
            >
              Previous
            </button>

            <div className="flex gap-2">
              {TUTORIAL_STEPS.map((_, index) => (
                <div
                  key={index}
                  className={`w-2 h-2 rounded-full transition-all ${
                    index === currentStep
                      ? "bg-purple-400 w-6"
                      : index < currentStep
                      ? "bg-purple-600"
                      : "bg-gray-600"
                  }`}
                />
              ))}
            </div>

            <motion.button
              whileHover={{ scale: 1.05 }}
              whileTap={{ scale: 0.95 }}
              onClick={handleNext}
              className="px-6 py-3 bg-gradient-to-r from-purple-600 to-pink-600 hover:from-purple-700 hover:to-pink-700 text-white rounded-lg font-semibold transition-all flex items-center gap-2 shadow-lg"
            >
              {currentStep === TUTORIAL_STEPS.length - 1 ? "Start Playing!" : "Next"}
              <ArrowRight className="w-5 h-5" />
            </motion.button>
          </div>

          {/* Skip button */}
          <button
            onClick={onClose}
            className="w-full mt-4 text-sm text-purple-400 hover:text-purple-300 transition-colors"
          >
            Skip Tutorial
          </button>
        </div>
      </motion.div>
    </motion.div>
  );
};