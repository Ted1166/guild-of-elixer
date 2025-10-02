// Time Constants (in seconds)
pub const SECONDS_PER_HOUR: u64 = 3600;
pub const SECONDS_PER_DAY: u64 = 86400;
pub const SEASON_DURATION: u64 = 2592000; 

// Player Starting Values
pub const STARTING_GOLD: u64 = 100;
pub const STARTING_REPUTATION: u32 = 0;
pub const STARTING_LAB_LEVEL: u8 = 1;

// Laboratory Limits
pub const MAX_LAB_LEVEL: u8 = 10;
pub const MAX_BREWING_SLOTS: u8 = 4;
pub const BASE_BREWING_TIME: u32 = 3600; 

// Gold Costs
pub const LAB_UPGRADE_BASE_COST: u64 = 100;
pub const RECIPE_PURCHASE_MULTIPLIER: u64 = 2;
pub const EXPERIMENT_COST: u64 = 20;
pub const APPRENTICE_HIRING_COST: u64 = 100;

// Reputation Thresholds
pub const REP_TIER_1: u32 = 0;    // Common customers
pub const REP_TIER_2: u32 = 25;   // Professional customers
pub const REP_TIER_3: u32 = 50;   // Noble customers
pub const REP_TIER_4: u32 = 100;  // Royal customers
pub const REP_SPECIALIZATION: u32 = 10;

// Quality Thresholds
pub const QUALITY_FLAWED: u8 = 0;
pub const QUALITY_POOR: u8 = 25;
pub const QUALITY_STANDARD: u8 = 50;
pub const QUALITY_SUPERIOR: u8 = 75;
pub const QUALITY_MASTERWORK: u8 = 90;

// Success Rate Modifiers
pub const BASE_EXPERIMENT_CHANCE: u8 = 25;
pub const NOVICE_SUCCESS_RATE: u8 = 90;
pub const APPRENTICE_SUCCESS_RATE: u8 = 75;
pub const JOURNEYMAN_SUCCESS_RATE: u8 = 60;
pub const EXPERT_SUCCESS_RATE: u8 = 45;
pub const MASTER_SUCCESS_RATE: u8 = 30;

// Market Constants
pub const MARKET_RESTOCK_INTERVAL: u64 = 86400; // 24 hours
pub const MARKET_SELL_PRICE_PERCENT: u8 = 70;   // 70% of market value
pub const MIN_PRICE_MODIFIER: u8 = 80;          // 80% of base
pub const MAX_PRICE_MODIFIER: u8 = 120;         // 120% of base

// Order Generation
pub const MIN_DAILY_ORDERS: u32 = 5;
pub const MAX_DAILY_ORDERS: u32 = 8;
pub const ORDER_REFRESH_INTERVAL: u64 = 86400;  // 24 hours

// Guild Constants
pub const GUILD_JOIN_REPUTATION: u32 = 10;
pub const GUILD_MASTER_REPUTATION: u32 = 5000;

// Apprentice Constants
pub const MAX_APPRENTICES: u8 = 3;
pub const MIN_APPRENTICE_LOYALTY: u8 = 20;      
pub const MAX_APPRENTICE_LEVEL: u8 = 10;

// Ingredient Properties Limits
pub const MAX_INGREDIENT_PROPERTY: u8 = 100;
pub const DANGEROUS_VOLATILE: u8 = 70;
pub const DANGEROUS_TOXIC: u8 = 70;

// Potion Shelf Life
pub const BASE_SHELF_LIFE: u64 = 604800; // 1 week
pub const MIN_STABILITY: u8 = 50;
pub const MAX_STABILITY: u8 = 100;

// Payment Modifiers
pub const HIGH_QUALITY_BONUS: u8 = 130;    // +30%
pub const SUPERIOR_QUALITY_BONUS: u8 = 115; // +15%
pub const LOW_QUALITY_PENALTY: u8 = 70;     // -30%
pub const LATE_DELIVERY_PENALTY: u8 = 80;   // -20%
pub const EMERGENCY_COMPLETION_BONUS: u8 = 150; // +50%

// Experience Gains
pub const EXP_PER_BREW: u32 = 10;
pub const EXP_PER_EXPERIMENT: u32 = 20;
pub const EXP_PER_ORDER: u32 = 15;
pub const EXP_LEVEL_MULTIPLIER: u32 = 100;

// Safety Limits
pub const BASE_EXPLOSION_CHANCE: u8 = 10;
pub const EXPLOSION_DAMAGE: u64 = 50;