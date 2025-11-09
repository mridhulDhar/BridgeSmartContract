import { ethers } from 'ethers';
import { BridgeETH_ABI, BridgeBase_ABI } from './abis.js';
import { config } from './config.js';

//Connect to both blockchains
const provider1 = new ethers.JsonRpcProvider(config.chain1.rpcUrl);
const provider2 = new ethers.JsonRpcProvider(config.chain2.rpcUrl);

//Create wallet for the relayer (same wallet works on both chains)
const wallet1 = new ethers.Wallet(config.relayer.privateKey, provider1);
const wallet2 = new ethers.Wallet(config.relayer.privateKey, provider2);

//Connect to the bridge contracts
const bridgeETH = new ethers.Contract(config.chain1.bridgeAddress, BridgeETH_ABI, wallet1);
const bridgeBase = new ethers.Contract(config.chain2.bridgeAddress, BridgeBase_ABI, wallet2);

//Listen to "Deposit" events on Chain 1
export function listenToDeposits() {
  console.log("Listening for Deposit events on Chain 1...\n");

  //When someone deposits tokens on Chain 1
  bridgeETH.on('Deposit', async (depositor, amount, nonce) => {
    console.log("Someone deposited tokens!");
    console.log(`Who: ${depositor}`);
    console.log(`Amount: ${amount.toString()}`);
    console.log(`Nonce: ${nonce.toString()}`);

    try {
      // Tell Chain 2 that this deposit happened
      console.log("Telling Chain 2 about this deposit...");
      const tx = await bridgeBase.depositHappenedOnOtherSide(depositor, amount, nonce);

      // Wait for the transaction to be mined
      await tx.wait();

      console.log("Chain 2 notified! User can now withdraw.\n");
    } catch (error) {
      console.log("Error: ${error.message}\n");
    }
  });
}

// Listen to "Burn" events on Chain 2
export function listenToBurns() {
  console.log("Listening for Burn events on Chain 2...\n");

  // When someone burns tokens on Chain 2
  bridgeBase.on('Burn', async (burner, amount, nonce) => {
    console.log("\n Someone burned tokens!");
    console.log(`Who: ${burner}`);
    console.log(`Amount: ${amount.toString()}`);
    console.log(`Nonce: ${nonce.toString()}`);

    try {
      // Tell Chain 1 that tokens were burned
      console.log("Telling Chain 1 about this burn...");
      const tx = await bridgeETH.burnedOnOtherSide(burner, amount, nonce);

      // Wait for the transaction to be mined
      await tx.wait();

      console.log("Chain 1 notified! User can now unlock.\n");
    } catch (error) {
      console.log("Error: ${error.message}\n");
    }
  });
}

// Start the relayer
export async function startRelayer() {
  // Check connection to both chains
  console.log("Checking connections...");
  const network1 = await provider1.getNetwork();
  const network2 = await provider2.getNetwork();
  console.log(`Connected to Chain 1 (ID: ${network1.chainId})`);
  console.log(`Connected to Chain 2 (ID: ${network2.chainId})\n`);

  listenToDeposits();
  listenToBurns();

  console.log("Relayer is running!\n");
}
