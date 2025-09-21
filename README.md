# ShadowSplit 🛡️

Private split payment contract built on Aztec Noir.

## ✨ Features
- Owner-only control for initiating splits
- Private note-based payments (encrypted per recipient)
- Withdraw with optional reissue to another address
- Balance tracking via PXE (privacy-preserving)

## 🚀 Getting Started

```bash
aztec-nargo compile
aztec-postprocess-contract ./target/ShadowSplit-ShadowSplit.json --cache-dir ./target/cache
aztec codegen -o src/artifacts target
