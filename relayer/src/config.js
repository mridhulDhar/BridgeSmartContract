import dotenv from 'dotenv';

dotenv.config();

export const config = {
  chain1: {
    rpcUrl: process.env.CHAIN1_RPC_URL,
    bridgeAddress: process.env.BRIDGE_ETH_ADDRESS,
    chainId: parseInt(process.env.CHAIN1_ID),
    name: 'Ethereum'
  },
  chain2: {
    rpcUrl: process.env.CHAIN2_RPC_URL,
    bridgeAddress: process.env.BRIDGE_BASE_ADDRESS,
    chainId: parseInt(process.env.CHAIN2_ID),
    name: 'Base/Polygon'
  },
  relayer: {
    privateKey: process.env.RELAYER_PRIVATE_KEY
  },
  server: {
    port: process.env.PORT || 3000
  }
};
