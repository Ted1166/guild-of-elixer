use starknet::ContractAddress;

/// Convert felt252 to string (simplified)
pub fn felt_to_string(value: felt252) -> felt252 {
    value
}

/// Calculate percentage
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

/// Clamp value between min and max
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

/// Safe subtraction that returns 0 if result would be negative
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

/// Calculate time elapsed in hours
pub fn hours_elapsed(start: u64, end: u64) -> u32 {
    if end <= start {
        return 0;
    }
    let seconds = end - start;
    (seconds / 3600).try_into().unwrap()
}

/// Calculate time elapsed in days
pub fn days_elapsed(start: u64, end: u64) -> u32 {
    if end <= start {
        return 0;
    }
    let seconds = end - start;
    (seconds / 86400).try_into().unwrap()
}

/// Check if address is zero (null)
pub fn is_zero_address(address: ContractAddress) -> bool {
    address.is_zero()
}

/// Calculate average of array of u8 values
pub fn average_u8(values: Span<u8>) -> u8 {
    if values.len() == 0 {
        return 0;
    }
    
    let mut sum: u32 = 0;
    let mut i = 0;
    
    loop {
        if i >= values.len() { break; }
        sum += (*values.at(i)).into();
        i += 1;
    };
    
    (sum / values.len()).try_into().unwrap()
}

/// Calculate weighted average
pub fn weighted_average(values: Span<u32>, weights: Span<u32>) -> u32 {
    assert(values.len() == weights.len(), 'Length mismatch');
    
    if values.len() == 0 {
        return 0;
    }
    
    let mut weighted_sum: u64 = 0;
    let mut total_weight: u64 = 0;
    let mut i = 0;
    
    loop {
        if i >= values.len() { break; }
        
        let value: u64 = (*values.at(i)).into();
        let weight: u64 = (*weights.at(i)).into();
        
        weighted_sum += value * weight;
        total_weight += weight;
        
        i += 1;
    };
    
    if total_weight == 0 {
        return 0;
    }
    
    (weighted_sum / total_weight).try_into().unwrap()
}

/// Linear interpolation between two values
pub fn lerp(start: u32, end: u32, factor: u8) -> u32 {
    assert(factor <= 100, 'Factor must be 0-100');
    
    let start_u64: u64 = start.into();
    let end_u64: u64 = end.into();
    let factor_u64: u64 = factor.into();
    
    let result = start_u64 + ((end_u64 - start_u64) * factor_u64) / 100;
    result.try_into().unwrap()
}

/// Get minimum of two u32 values
pub fn min_u32(a: u32, b: u32) -> u32 {
    if a < b { a } else { b }
}

/// Get maximum of two u32 values
pub fn max_u32(a: u32, b: u32) -> u32 {
    if a > b { a } else { b }
}

/// Get minimum of two u64 values
pub fn min_u64(a: u64, b: u64) -> u64 {
    if a < b { a } else { b }
}

/// Get maximum of two u64 values
pub fn max_u64(a: u64, b: u64) -> u64 {
    if a > b { a } else { b }
}