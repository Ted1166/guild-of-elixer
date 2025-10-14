# 🧪 Potion Master's Guild

> *Brew legendary potions, serve noble customers, and build your reputation in the mystical world of alchemy!*

[![Deployed on Starknet](https://img.shields.io/badge/Deployed-Starknet%20Sepolia-blueviolet)](https://sepolia.voyager.online/contract/0x0154728c1704fbf3e7aa62f5a41f3bc7e9614e50c2e6597df78a0f5e85ee223c)
[![Built with Dojo](https://img.shields.io/badge/Built%20with-Dojo-orange)](https://www.dojoengine.org/)
[![Cartridge Integration](https://img.shields.io/badge/Wallet-Cartridge-green)](https://cartridge.gg/)

### [![Play Now](https://img.shields.io/badge/🎮_PLAY_NOW-Live_Demo-success?style=for-the-badge)](https://guild-of-elixer-zbc6.vercel.app)

*✨ Experience the magic of on-chain alchemy! ✨*

</div>

---

## 🎯 **Game Overview**

**Potion Master's Guild** is a fully on-chain alchemist simulation game built on Starknet using the Dojo engine. Players manage their own potion laboratory, gather rare ingredients, discover recipes, brew magical potions, and serve NPCs to earn gold and reputation.

### **🎮 Core Gameplay Loop**

1. **Buy Ingredients** 🛒 - Purchase magical ingredients from the market
2. **Brew Potions** 🧪 - Combine ingredients using discovered recipes
3. **Serve Customers** 👴 - Complete NPC orders before time runs out
4. **Earn Rewards** 💰 - Gain gold and reputation to unlock new content
5. **Rank Up** 👑 - Progress from Novice to Master Alchemist

---

## ✨ **Key Features**

### 🎨 **Beautiful UI/UX**
- Stunning animated brewing cauldron with bubbling effects
- Card flip animations for ingredient inspection
- Real-time customer order timers with urgency indicators
- Confetti celebrations on successful brews
- Smooth transitions and particle effects throughout

### 🔗 **Full Dojo Integration**
- All game state stored on-chain (Starknet Sepolia)
- Deployed World Contract: [`0x0154728c...85ee223c`](https://sepolia.voyager.online/contract/0x0154728c1704fbf3e7aa62f5a41f3bc7e9614e50c2e6597df78a0f5e85ee223c)
- Real-time transaction notifications with Voyager links
- Gas-efficient session keys via Cartridge Controller

### 💳 **Multi-Wallet Support**
- **Cartridge Controller** (Recommended) - Wallet-less onboarding
- **Argent Wallet** - Full Starknet wallet support
- **Braavos Wallet** - Alternative wallet integration

### 🎓 **Player Onboarding**
- Interactive 9-step tutorial system
- Help button accessible anytime
- Clear visual feedback for all actions

### 🎮 **Game Mechanics**
- **3 Ingredient Rarities**: Common, Rare, Epic
- **3 Potion Tiers**: Novice, Adept, Master
- **3 Customer Types**: Village folk, Nobles, Royalty
- **5 Player Ranks**: Novice → Apprentice → Adept → Expert → Master
- **Time-Limited Orders**: Complete before they expire!

---

## 🏗️ **Technical Stack**

### **Smart Contracts**
- **Language**: Cairo
- **Framework**: [Dojo Engine](https://www.dojoengine.org/)
- **Network**: Starknet Sepolia Testnet
- **Deployment**: Sozo CLI

### **Frontend**
- **Framework**: React 18 + TypeScript
- **Build Tool**: Vite
- **Styling**: Tailwind CSS
- **Animations**: Framer Motion
- **UI Components**: shadcn/ui
- **State Management**: React Query
- **Wallet Integration**: Starknet React + Cartridge Connector

### **Infrastructure**
- **RPC Provider**: Cartridge RPC (Sepolia)
- **Block Explorer**: Voyager
- **Indexer**: Torii (Dojo's GraphQL indexer)

---

## 🚀 **Quick Start**

### **Prerequisites**
- Node.js 18+ and npm
- Starknet wallet (Argent, Braavos, or Cartridge account)
- Sepolia testnet ETH (for gas fees)

### **Installation**
```bash
# Clone the repository
git clone https://github.com/Ted1166/guild-of-elixer.git
cd guild-of-elixer

# Install client dependencies
cd client
npm install

# Set up environment variables
cp .env.example .env
# Edit .env with your configuration

# Start the development server
npm run dev
