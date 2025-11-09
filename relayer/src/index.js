import express from 'express';
import { config } from './config.js';
import { startRelayer } from './eventListeners.js';

// Create Express server
const app = express();
app.use(express.json());

// Start the server
app.listen(config.server.port, async () => {
  console.log(`📡 Express server running on port ${config.server.port}\n`);

  // Start listening to blockchain events
  try {
    await startRelayer();
  } catch (error) {
    console.error('❌ Failed to start relayer:', error);
    process.exit(1);
  }
});
