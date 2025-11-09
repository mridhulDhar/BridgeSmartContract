# Bridge Relayer

A simple express-based relayer service that listens to bridge events and relays them between two blockchains.

## How It Works

### The Bridge Flow

**Chain 1 → Chain 2 (Lock & Mint)**
1. User locks tokens on Chain 1 (BridgeETH)
2. `Deposit` event is emitted
3. Relayer catches the event
4. Relayer calls `depositHappenedOnOtherSide()` on Chain 2
5. User can now withdraw wrapped tokens on Chain 2

**Chain 2 → Chain 1 (Burn & Unlock)**
1. User burns wrapped tokens on Chain 2 (BridgeBase)
2. `Burn` event is emitted
3. Relayer catches the event
4. Relayer calls `burnedOnOtherSide()` on Chain 1
5. User can now unlock original tokens on Chain 1

## Setup

### 1. Install Dependencies
```bash
cd relayer
npm install
```

### 2. Configure Environment
Copy `.env.example` to `.env`:
```bash
cp .env.example .env
```

Edit `.env` and fill in:
- Your RPC URLs (Alchemy, Infura, etc.)
- Your deployed bridge contract addresses
- Your relayer wallet private key (needs ETH on both chains for gas)

### 3. Run the Relayer
```bash
npm start
```

For development with auto-restart:
```bash
npm run dev
```

## Security Features

### Nonce Protection
Both bridge contracts now use nonces to prevent replay attacks:

- Each cross-chain transaction has a unique nonce
- The relayer passes this nonce when calling the destination chain
- The destination contract checks if the nonce was already processed
- If yes, the transaction is rejected (prevents double-spending)

### How Nonces Work

**Example Flow:**
```
User locks 100 tokens on Chain 1
  → Emits: Deposit(user, 100, nonce=1)

Relayer calls Chain 2
  → depositHappenedOnOtherSide(user, 100, nonce=1)

Chain 2 checks: Has nonce 1 been processed?
  → No: Process and mark nonce 1 as used
  → Yes: Reject transaction
```

