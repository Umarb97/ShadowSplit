# ShadowSplit Contract

Aztec-compatible Noir contract for splitting private payments and secure withdrawals.

---

## 🛠️ How to Run (Inside `ShadowSplit` Folder)

```bash
cd ShadowSplit

aztec-nargo compile # generate contract artifacts
aztec-postprocess-contract # transpile contract and generate verification keys
after this two run go play ground deploy and check 

aztec codegen -o src/artifacts target
aztec-nargo test  


📁 Folder Structure

ShadowSplit/
├── src/
│   ├── main.nr
│   ├── lib.nr
│   └── artifacts/ShadowSplit.ts  auto ganrated file
├── Nargo.toml


split_payment: Splits a private incoming payment into multiple recipient shares.

withdraw_private: Allows a user to securely withdraw their private balance.

get_owner: Returns the current contract owner.

assert_is_owner: Verifies that the caller is the owner etc


