use core::poseidon::poseidon_hash_span;
use starknet::get_block_timestamp;

pub fn get_pseudo_random(seed: u256, nonce: u256) -> u256 {
    let timestamp: felt252 = get_block_timestamp().into();
    let seed_felt: felt252 = seed.try_into().unwrap();
    let nonce_felt: felt252 = nonce.try_into().unwrap();
    
    let hash = poseidon_hash_span(
        array![seed_felt, nonce_felt, timestamp].span()
    );
    
    hash.into()
}

pub fn get_random_in_range(seed: u256, nonce: u256, min: u32, max: u32) -> u32 {
    assert(max > min, 'Invalid range');
    let random_val = get_pseudo_random(seed, nonce);
    let range = max - min;
    min + (random_val % range.into()).try_into().unwrap()
}

pub fn roll_dice(seed: u256, nonce: u256, sides: u8) -> u8 {
    let random_val = get_pseudo_random(seed, nonce);
    1 + (random_val % sides.into()).try_into().unwrap()
}

pub fn check_chance(seed: u256, nonce: u256, chance_percent: u8) -> bool {
    assert(chance_percent <= 100, 'Invalid percentage');
    let random_val = get_pseudo_random(seed, nonce);
    let roll: u8 = (random_val % 100).try_into().unwrap();
    roll < chance_percent
}
