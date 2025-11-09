# Bridge Project - Complete Summary

## What We Built

### 1. Smart Contracts with Nonce Security

#### BridgeETH.sol (Chain 1 - Lock/Unlock)
**New Security Features:**
- `nonce` - Global counter that increments with each transaction
- `processedNonces` - Mapping to track which nonces have been used
- All events now include the nonce
- `burnedOnOtherSide()` now requires nonce and checks if it was already processed

**Functions:**
- `lock()` - User locks tokens, emits Deposit event with nonce
- `unlock()` - User unlocks tokens, emits Unlock event with nonce
- `burnedOnOtherSide()` - Owner credits pending balance (requires nonce to prevent replay)

#### BridgeBase.sol (Chain 2 - Mint/Burn)
**New Security Features:**
- `nonce` - Global counter that increments with each transaction
- `processedNonces` - Mapping to track which nonces have been used
- All events now include the nonce
- `depositHappenedOnOtherSide()` now requires nonce and checks if it was already processed

**Functions:**
- `withdraw()` - User mints wrapped tokens, emits Withdraw event with nonce
- `burn()` - User burns wrapped tokens, emits Burn event with nonce
- `depositHappenedOnOtherSide()` - Owner credits pending balance (requires nonce to prevent replay)

### 2. Express Relayer

**Location:** `bridge/relayer/`

**What it does:**
- Listens to events on both blockchains
- Automatically relays transactions between chains
- Prevents replay attacks using nonces

**Files Created:**
```
relayer/
├── package.json           # Dependencies
├── .env.example          # Configuration template
├── .gitignore           # Protect sensitive files
├── README.md            # Full documentation
├── SETUP_GUIDE.md       # Step-by-step setup
└── src/
    ├── index.js         # Express server
    ├── config.js        # Configuration loader
    ├── abis.js          # Contract ABIs
    └── eventListeners.js # Event listening logic
```

## How Nonce Security Works

### Problem: Replay Attacks
Without nonces, a malicious relayer could:
1. See that Alice deposited 100 tokens (nonce not tracked)
2. Call `depositHappenedOnOtherSide(Alice, 100)` multiple times
3. Alice gets credited 100 tokens multiple times!

### Solution: Nonce Tracking
With nonces:
1. Alice deposits 100 tokens → emits Deposit(Alice, 100, **nonce=5**)
2. Relayer calls `depositHappenedOnOtherSide(Alice, 100, **5**)`
3. Contract checks: `processedNonces[5]` → false, so process it
4. Contract marks: `processedNonces[5] = true`
5. If relayer tries again with nonce 5 → **REJECTED** "Nonce already processed"

## Complete Bridge Flow

### Chain 1 → Chain 2 (Lock & Mint)

```
User on Chain 1                    Relayer                      Chain 2

1. Approve tokens
   approve(bridge, 100)

2. Lock tokens
   lock(token, 100)

3. Event emitted ─────────────────► Deposit event detected
   Deposit(user, 100, nonce=1)     with nonce=1

                                    Calls Chain 2 ───────────► depositHappenedOnOtherSide
                                                               (user, 100, nonce=1)

                                                               Checks nonce not used ✓
                                                               Marks nonce as used
                                                               Credits pendingBalance

4. Withdraw on Chain 2 ──────────────────────────────────────► withdraw(token, 100)
                                                               Mints 100 wrapped tokens
5. Receive wrapped tokens ◄────────────────────────────────────
```

### Chain 2 → Chain 1 (Burn & Unlock)

```
User on Chain 2                    Relayer                      Chain 1

1. Burn wrapped tokens
   burn(token, 100)

2. Event emitted ─────────────────► Burn event detected
   Burn(user, 100, nonce=1)        with nonce=1

                                    Calls Chain 1 ───────────► burnedOnOtherSide
                                                               (user, 100, nonce=1)

                                                               Checks nonce not used ✓
                                                               Marks nonce as used
                                                               Credits pendingBalance

3. Unlock on Chain 1 ──────────────────────────────────────────► unlock(token, 100)
                                                               Transfers 100 tokens
4. Receive original tokens ◄────────────────────────────────────
```

## Important Notes

### Gas Costs
- User pays gas for: lock/unlock/burn/withdraw on their chain
- Relayer pays gas for: calling the destination chain



