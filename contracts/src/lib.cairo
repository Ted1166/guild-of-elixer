mod models {
    pub mod player;
    pub mod ingredient;
    pub mod recipe;
    pub mod potion;
    pub mod laboratory;
    pub mod customer_order;
    pub mod guild;
    pub mod apprentice;
    pub mod game_state;
    pub mod market;
}

mod systems {
    pub mod player_system;
    pub mod ingredient_system;
    pub mod brewing_system;
    pub mod recipe_system;
    pub mod order_system;
    pub mod laboratory_system;
    pub mod guild_system;
    pub mod market_system;
    pub mod experiment_system;
    pub mod apprentice_system;
    pub mod init_system;
    pub mod seasonal_system;
}

mod utils {
    pub mod constants;
    pub mod chemistry;
    pub mod random;
    pub mod helpers;
}

#[cfg(test)]
mod tests {
    pub mod test_brewing;
    pub mod test_orders;
}