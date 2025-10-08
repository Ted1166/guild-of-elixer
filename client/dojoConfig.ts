import { createDojoConfig } from "@dojoengine/core";

export const dojoConfig = createDojoConfig({
  manifest: {
    models: [
      "Player",
      "Ingredient",
      "Potion",
      "Recipe",
      "Laboratory",
      "Order",
      "Reputation",
    ],
  },
});

export interface Player {
  player: string;
  gold: number;
  reputation: number;
  guild_rank: number;
}

export interface Ingredient {
  id: number;
  name: string;
  rarity: number;
  quantity: number;
}

export interface Potion {
  id: number;
  name: string;
  ingredients: number[];
  tier: number;
  value: number;
}

export interface Recipe {
  id: number;
  name: string;
  ingredient_ids: number[];
  discovered: boolean;
  tier: number;
}

export interface Laboratory {
  player: string;
  level: number;
  success_rate: number;
  brewing_slots: number;
}

export interface Order {
  id: number;
  customer_name: string;
  customer_tier: number;
  potion_id: number;
  reward_gold: number;
  reward_reputation: number;
  expires_at: number;
}

export interface Reputation {
  player: string;
  points: number;
  rank: string;
}
