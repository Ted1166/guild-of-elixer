use core::num::traits::Zero;
use starknet::ContractAddress;

pub fn felt_to_string(value: felt252) -> felt252 {
    value
}

pub fn calculate_percentage(value: u64, total: u64) -> u8 {
    if total == 0 {
        return 0;
    }
    let result = (value * 100) / total;
    if result > 100 {
        100
    } else {
        result.try_into().unwrap()
    }
}

pub fn clamp_u8(value: u8, min: u8, max: u8) -> u8 {
    if value < min {
        min
    } else if value > max {
        max
    } else {
        value
    }
}

pub fn clamp_u32(value: u32, min: u32, max: u32) -> u32 {
    if value < min {
        min
    } else if value > max {
        max
    } else {
        value
    }
}

pub fn clamp_u64(value: u64, min: u64, max: u64) -> u64 {
    if value < min {
        min
    } else if value > max {
        max
    } else {
        value
    }
}

pub fn safe_sub_u8(a: u8, b: u8) -> u8 {
    if a > b {
        a - b
    } else {
        0
    }
}

pub fn safe_sub_u32(a: u32, b: u32) -> u32 {
    if a > b {
        a - b
    } else {
        0
    }
}

pub fn safe_sub_u64(a: u64, b: u64) -> u64 {
    if a > b {
        a - b
    } else {
        0
    }
}

pub fn hours_elapsed(start: u64, end: u64) -> u32 {
    if end <= start {
        return 0;
    }
    let seconds = end - start;
    (seconds / 3600).try_into().unwrap()
}

pub fn days_elapsed(start: u64, end: u64) -> u32 {
    if end <= start {
        return 0;
    }
    let seconds = end - start;
    (seconds / 86400).try_into().unwrap()
}

pub fn is_zero_address(address: ContractAddress) -> bool {
    address.is_zero()
}

pub fn average_u8(values: Span<u8>) -> u8 {
    if values.is_empty(){
        return 0;
    }
    
    let mut sum: u32 = 0;
    let mut i = 0;
    
    while i < values.len() {
    
        sum += (*values.at(i)).into();
    
        i += 1;
    
    }
;
    
    (sum / values.len()).try_into().unwrap()
}

/// Calculate weighted average
pub fn weighted_average(values: Span<u32>, weights: Span<u32>) -> u32 {
    assert(values.len() == weights.len(), 'Length mismatch');
    
    if values.is_empty(){
        return 0;
    }
    
    let mut weighted_sum: u64 = 0;
    let mut total_weight: u64 = 0;
    let mut i = 0;
    
    while i < values.len() {
    
        let value: u64 = (*values.at(i)).into();
    
        let weight: u64 = (*weights.at(i)).into();
    
        weighted_sum += value * weight;
    
        total_weight += weight;
    
        i += 1;
    
    }
;
    
    if total_weight == 0 {
        return 0;
    }
    
    (weighted_sum / total_weight).try_into().unwrap()
}

pub fn lerp(start: u32, end: u32, factor: u8) -> u32 {
    assert(factor <= 100, 'Factor must be 0-100');
    
    let start_u64: u64 = start.into();
    let end_u64: u64 = end.into();
    let factor_u64: u64 = factor.into();
    
    let result = start_u64 + ((end_u64 - start_u64) * factor_u64) / 100;
    result.try_into().unwrap()
}

pub fn min_u32(a: u32, b: u32) -> u32 {
    if a < b { a } else { b }
}

pub fn max_u32(a: u32, b: u32) -> u32 {
    if a > b { a } else { b }
}

pub fn min_u64(a: u64, b: u64) -> u64 {
    if a < b { a } else { b }
}

pub fn max_u64(a: u64, b: u64) -> u64 {
    if a > b { a } else { b }
}