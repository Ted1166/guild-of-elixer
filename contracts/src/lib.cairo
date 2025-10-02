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
    pub mod player;
    pub mod ingredient;
    pub mod brewing;
    pub mod recipe;
    pub mod order;
    pub mod laboratory;
    pub mod guild;
    pub mod market;
    pub mod experiment;
    pub mod apprentice;
    pub mod init;
    pub mod seasonal;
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