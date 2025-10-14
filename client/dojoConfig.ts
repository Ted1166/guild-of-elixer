import { createDojoConfig } from "@dojoengine/core";

// Dojo configuration with all game models
export const dojoConfig = createDojoConfig({
  manifest: {
    models: [
      "Player",
      "Ingredient",
      "IngredientInventory",
      "Potion",
      "Recipe",
      "DiscoveredRecipe",
      "Laboratory",
      "Order",
      "MarketPrice",
      "BrewingSession",
    ],
  },
});

// ============================================
// CORE GAME MODELS
// ============================================

/**
 * Player - Main player state
 */
export interface Player {
  player: string;          // ContractAddress as hex string
  gold: number;            // Player's gold balance (u64)
  reputation: number;      // Reputation points (u64)
  guild_rank: number;      // Current rank (u8: 1-5)
}

/**
 * Ingredient - Base ingredient definition
 */
export interface Ingredient {
  id: number;              // Unique ingredient ID (u32)
  name: string;            // Ingredient name (felt252)
  rarity: number;          // Rarity tier: 1=Common, 2=Rare, 3=Epic (u8)
  base_price: number;      // Base price in gold (u64)
}

/**
 * IngredientInventory - Player's ingredient quantities
 */
export interface IngredientInventory {
  player: string;          // ContractAddress as hex string
  ingredient_id: number;   // Reference to Ingredient.id (u32)
  quantity: number;        // Amount owned (u32)
}

/**
 * Combined Ingredient (for frontend use)
 * Merges Ingredient + IngredientInventory
 */
export interface IngredientWithQuantity {
  id: number;
  name: string;
  rarity: number;
  quantity: number;        // From IngredientInventory
  base_price?: number;     // From Ingredient
}

/**
 * Potion - Brewed potion item
 */
export interface Potion {
  id: number;              // Unique potion ID (u32)
  name: string;            // Potion name (felt252)
  recipe_id: number;       // Recipe used to brew (u32)
  tier: number;            // Potion tier: 1-3 (u8)
  value: number;           // Sell value in gold (u64)
  brewed_by: string;       // Player who brewed it (ContractAddress)
  brewed_at: number;       // Timestamp (u64)
}

/**
 * Recipe - Potion recipe definition
 */
export interface Recipe {
  id: number;              // Unique recipe ID (u32)
  name: string;            // Recipe name (felt252)
  tier: number;            // Recipe tier: 1=Novice, 2=Adept, 3=Master (u8)
  ingredient_1: number;    // First required ingredient ID (u32)
  ingredient_2: number;    // Second required ingredient ID (u32)
  required_rank: number;   // Minimum guild rank needed (u8)
}

/**
 * Combined Recipe (for frontend use)
 * Recipe with additional display properties
 */
export interface RecipeWithDetails {
  id: number;
  name: string;
  tier: number;
  ingredient_ids: number[];  // [ingredient_1, ingredient_2]
  discovered: boolean;       // From DiscoveredRecipe
  required_rank?: number;
}

/**
 * DiscoveredRecipe - Tracks which recipes player knows
 */
export interface DiscoveredRecipe {
  player: string;          // ContractAddress as hex string
  recipe_id: number;       // Reference to Recipe.id (u32)
  discovered: boolean;     // Whether player has discovered it (bool)
  discovered_at: number;   // Timestamp when discovered (u64)
}

/**
 * Laboratory - Player's lab upgrades
 */
export interface Laboratory {
  player: string;          // ContractAddress as hex string
  level: number;           // Lab level: 1-5 (u8)
  success_rate: number;    // Brewing success rate bonus: 0-100 (u8)
  brewing_slots: number;   // Number of concurrent brewing slots: 1-5 (u8)
  quality_bonus: number;   // Quality improvement bonus: 0-50 (u8)
}

/**
 * Order - Customer order/request
 */
export interface Order {
  id: number;              // Unique order ID (u32)
  customer_name: string;   // Customer name (felt252)
  customer_tier: number;   // Customer tier: 1=Common, 2=Noble, 3=Royal (u8)
  recipe_id: number;       // Required recipe ID (u32)
  reward_gold: number;     // Gold reward (u64)
  reward_reputation: number; // Reputation reward (u64)
  expires_at: number;      // Expiration timestamp (u64)
  claimed_by: string | null; // Player who claimed it (ContractAddress or null)
  completed: boolean;      // Whether order is completed (bool)
}

/**
 * MarketPrice - Dynamic ingredient pricing
 */
export interface MarketPrice {
  ingredient_id: number;   // Reference to Ingredient.id (u32)
  current_price: number;   // Current market price (u64)
  demand: number;          // Demand level: affects price (u32)
  last_restock: number;    // Last restock timestamp (u64)
}

/**
 * BrewingSession - Active brewing process
 */
export interface BrewingSession {
  player: string;          // ContractAddress as hex string
  recipe_id: number;       // Recipe being brewed (u32)
  started_at: number;      // Start timestamp (u64)
  completes_at: number;    // Completion timestamp (u64)
  slot_index: number;      // Which lab slot: 0-4 (u8)
}

// ============================================
// FRONTEND HELPER TYPES
// ============================================

/**
 * Rank definitions with progression requirements
 */
export interface RankInfo {
  name: string;
  minRep: number;
  icon: string;
  color: string;
}

export const RANKS: RankInfo[] = [
  { name: "Novice", minRep: 0, icon: "🧪", color: "from-gray-400 to-gray-600" },
  { name: "Apprentice", minRep: 100, icon: "⚗️", color: "from-blue-400 to-blue-600" },
  { name: "Adept", minRep: 250, icon: "🔮", color: "from-purple-400 to-purple-600" },
  { name: "Expert", minRep: 500, icon: "✨", color: "from-pink-400 to-pink-600" },
  { name: "Master", minRep: 1000, icon: "👑", color: "from-yellow-400 to-orange-600" },
];

/**
 * Rarity definitions with visual properties
 */
export interface RarityInfo {
  name: string;
  value: number;
  color: string;
  glow: string;
}

export const RARITIES: RarityInfo[] = [
  { name: "Common", value: 1, color: "from-gray-400 to-gray-600", glow: "shadow-gray-500/20" },
  { name: "Rare", value: 2, color: "from-blue-400 to-blue-600", glow: "shadow-blue-500/40" },
  { name: "Epic", value: 3, color: "from-purple-400 to-pink-600", glow: "shadow-purple-500/60" },
];

/**
 * Customer tier definitions
 */
export interface CustomerTierInfo {
  name: string;
  value: number;
  color: string;
  icon: string;
}

export const CUSTOMER_TIERS: CustomerTierInfo[] = [
  { name: "Common", value: 1, color: "from-gray-500 to-gray-700", icon: "👴" },
  { name: "Noble", value: 2, color: "from-blue-500 to-blue-700", icon: "⚔️" },
  { name: "Royal", value: 3, color: "from-purple-500 to-pink-600", icon: "🧙‍♂️" },
];

// ============================================
// UTILITY FUNCTIONS
// ============================================

/**
 * Get rank info for a given reputation level
 */
export function getRankForReputation(reputation: number): RankInfo {
  for (let i = RANKS.length - 1; i >= 0; i--) {
    if (reputation >= RANKS[i].minRep) {
      return RANKS[i];
    }
  }
  return RANKS[0];
}

/**
 * Get next rank info
 */
export function getNextRank(currentRank: RankInfo): RankInfo | null {
  const currentIndex = RANKS.findIndex(r => r.name === currentRank.name);
  return currentIndex < RANKS.length - 1 ? RANKS[currentIndex + 1] : null;
}

/**
 * Get rarity info by value
 */
export function getRarityInfo(rarity: number): RarityInfo {
  return RARITIES.find(r => r.value === rarity) || RARITIES[0];
}

/**
 * Get customer tier info by value
 */
export function getCustomerTierInfo(tier: number): CustomerTierInfo {
  return CUSTOMER_TIERS.find(t => t.value === tier) || CUSTOMER_TIERS[0];
}

/**
 * Calculate brewing time based on recipe tier
 */
export function getBrewingTime(tier: number): number {
  const baseTimes = {
    1: 30,   // 30 seconds for Tier 1
    2: 60,   // 1 minute for Tier 2
    3: 120,  // 2 minutes for Tier 3
  };
  return baseTimes[tier as keyof typeof baseTimes] || 30;
}

/**
 * Calculate ingredient price with market modifiers
 */
export function calculatePrice(basePrice: number, demand: number): number {
  const demandMultiplier = 1 + (demand / 100);
  return Math.floor(basePrice * demandMultiplier);
}

/**
 * Format timestamp to readable time
 */
export function formatTimeRemaining(expiresAt: number): string {
  const now = Date.now();
  const remaining = Math.max(0, expiresAt - now);
  const minutes = Math.floor(remaining / 60000);
  const seconds = Math.floor((remaining % 60000) / 1000);
  return `${minutes}:${seconds.toString().padStart(2, '0')}`;
}

/**
 * Get urgency level for orders
 */
export function getOrderUrgency(expiresAt: number): 'normal' | 'urgent' | 'critical' {
  const remaining = expiresAt - Date.now();
  const minutes = remaining / 60000;
  
  if (minutes < 2) return 'critical';
  if (minutes < 5) return 'urgent';
  return 'normal';
}

// ============================================
// TYPE GUARDS
// ============================================

export function isPlayer(obj: any): obj is Player {
  return obj && typeof obj.player === 'string' && typeof obj.gold === 'number';
}

export function isIngredient(obj: any): obj is Ingredient {
  return obj && typeof obj.id === 'number' && typeof obj.name === 'string';
}

export function isRecipe(obj: any): obj is Recipe {
  return obj && typeof obj.id === 'number' && typeof obj.tier === 'number';
}

export function isOrder(obj: any): obj is Order {
  return obj && typeof obj.id === 'number' && typeof obj.customer_name === 'string';
}