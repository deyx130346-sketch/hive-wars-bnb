# Hive Wars (蜂巢之战)

A 16-bit pixel-art bee strategy and breeding Web3 browser game built on **BNB Smart Chain (BSC)** and compatible with EVM networks, powered by the deflationary token **$BEEBII**.

## Technology Stack

- **Blockchain**: BNB Smart Chain (BSC) + EVM-compatible chains
- **Smart Contracts**: Solidity ^0.8.28, OpenZeppelin Contracts ^5.6
- **Frontend**: React 19 + TypeScript + Vite + viem
- **Development**: solc, EthereumJS VM tests, OpenZeppelin libraries, Cloudflare Workers & D1

## Supported Networks

- **BNB Smart Chain Mainnet** (Chain ID: 56)
- **BNB Smart Chain Testnet** (Chain ID: 97)

## Contract Addresses

| Network | Burn / Core Address | Token Contract ($BEEBII) | Explorer / Launchpad |
|---------|---------------------|--------------------------|----------------------|
| BNB Mainnet | `0x000000000000000000000000000000000000dEaD` (100% Burn-to-Hatch) | `0x9b99ff418818fc5cecf560f38d57f806c318ffff` | [BscScan](https://bscscan.com/token/0x9b99ff418818fc5cecf560f38d57f806c318ffff) · [Four.meme](https://four.meme/token/0x9b99ff418818fc5cecf560f38d57f806c318ffff) |
| BNB Testnet | Planned (`HiveBeeNFT` / `HiveMarket` in `/contracts`) | Testnet `TestBEEBII` | [Testnet BscScan](https://testnet.bscscan.com) |

## Features

- **100% On-Chain Burn-to-Hatch on BNB Smart Chain**: Every paid pupa hatch and bee unbind sends `$BEEBII` directly to `0x000000000000000000000000000000000000dEaD`, verifiable in real time on BscScan.
- **5,145 Live Pixel-Aligned Gear Combos**: 3 bee roles (Worker, Scout, Guard) × 5 rarities × 3 visual equipment slots (Stinger, Wings, Antennae) across 6 tiers from Iron to Darkgold, rendered in real time.
- **0-Gas Browser Onboarding & Holder Perks**: Instant Web3 wallet sign-in (MetaMask, OKX, Binance Web3 Wallet, Trust Wallet) on desktop and mobile, plus daily free bound hatches for `$BEEBII` holders.
- **Deep Strategy Gameplay Loop**: Foraging expeditions, Honey Vat crafting, 120-stage Blossom Expedition (Normal & Hard), Daily 3-Lane PvP Elo Ladder, and Player Marketplace—with World Boss, 13-Hex Territory Wars, and Hive Alliances on the roadmap.
- **Security & Fair Randomness Design**: Built with OpenZeppelin `ReentrancyGuard`, `SafeERC20`, and `+3` block Commit-Reveal hatching architecture in `/contracts`.

## Official Links

- **Play Now**: https://hivewars.fun
- **Documentation & Tokenomics**: https://hivewars.fun/en/guide.html
- **X (Twitter)**: https://x.com/HiveWarsBNB
- **Telegram Community**: https://t.me/HiveWarsBNB
