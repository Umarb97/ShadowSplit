pub fn split(amounts: [u32; 2]) -> [u32; 2] {
    amounts
}

pub fn validate_split(amount: u64, shares: [u64; 8]) -> bool {
    let mut total = 0;
    for i in 0..shares.len() {
        total += shares[i];
    }
    total <= amount
}

