use dep::aztec::macros::aztec;

#[aztec]
pub contract ShadowSplit {
    use dep::aztec::macros::{
        functions::{initializer, private, public, utility},
        storage::storage,
    };

    use dep::aztec::{
        protocol_types::address::AztecAddress,
        state_vars::{Map, PublicMutable},
    };

    use dep::easy_private_state::EasyPrivateUint;

    #[storage]
    struct Storage<Context> {
        owner: PublicMutable<AztecAddress, Context>,
        balances: Map<AztecAddress, EasyPrivateUint<Context>, Context>,
    }

    // Constructor
    #[public]
    #[initializer]
    fn constructor(admin: AztecAddress) {
        let mut s = Storage::init(&mut context);
        assert(!admin.is_zero(), "invalid admin");
        s.owner.write(admin);
    }

    // Public getters
    #[public]
    fn get_owner() -> pub AztecAddress {
        let s = Storage::init(&mut context);
        s.owner.read()
    }

    #[public]
    fn is_owner(maybe: AztecAddress) -> pub bool {
        let s = Storage::init(&mut context);
        s.owner.read() == maybe
    }

    // Public ownership assertion for private flows to enqueue
    #[public]
    fn assert_is_owner(maybe_owner: AztecAddress) {
        let s = Storage::init(&mut context);
        assert_eq(maybe_owner, s.owner.read(), "not owner");
    }

    // Split payment (owner-gated via enqueued public assert)
    #[private]
    fn split_payment(
        recipients: [AztecAddress; 8],
        amounts: [u64; 8],
        incoming_amount: u64,
    ) {
        // Validate ownership in public
        ShadowSplit::at(context.this_address())
            .assert_is_owner(context.msg_sender())
            .enqueue(&mut context);

        let mut s = Storage::init(&mut context);

        // Sum check
        let mut total: u64 = 0;
        for i in 0..recipients.len() {
            total += amounts[i];
        }
        assert(total <= incoming_amount, "sum exceeds incoming");

        // Distribute private notes
        for i in 0..recipients.len() {
            let amt = amounts[i];
            if amt > 0 {
                s.balances.at(recipients[i]).add(amt, recipients[i]);
            }
        }
    }

    // Withdraw private: spend sender notes; optionally reissue to another address
    #[private]
    fn withdraw_private(to: AztecAddress, amount: u64, reissue: bool) {
        let mut s = Storage::init(&mut context);
        let sender = context.msg_sender();

        // Spend notes from sender
        s.balances.at(sender).sub(amount, sender);

        // Optionally re-issue to recipient
        if reissue & (amount > 0) {
            s.balances.at(to).add(amount, to);
        }
    }

         
    // Keep as a stub to compile cleanly; your dapp should fetch notes and sum in the wallet.
    #[utility]
    unconstrained fn balance_sum(_owner: AztecAddress) -> u64 {
        0
    }
}

mod lib;

#[test]
fn test_split_returns_input() {
    let result = lib::split([10, 20]);
    assert(result[0] == 10);
    assert(result[1] == 20);
}

#[test]
fn test_validate_split_passes() {
    let shares = [10, 20, 0, 0, 0, 0, 0, 0];
    let result = lib::validate_split(30, shares);
    assert(result);
}

#[test]
fn test_validate_split_fails() {
    let shares = [15, 20, 0, 0, 0, 0, 0, 0];
    let result = lib::validate_split(30, shares);
    assert(!result);
}

