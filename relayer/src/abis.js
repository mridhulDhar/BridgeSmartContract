// BridgeETH ABI - Events and Functions
export const BridgeETH_ABI = [
  // Events
  "event Deposit(address indexed depositor, uint256 amount, uint256 indexed nonce)",
  "event Unlock(address indexed user, uint256 amount, uint256 indexed nonce)",

  // Functions
  "function lock(address _tokenAddress, uint256 _amount) external",
  "function unlock(address _tokenAddress, uint256 _amount) external",
  "function burnedOnOtherSide(address userAccount, uint256 _amount, uint256 _nonce) external",
  "function processedNonces(uint256) view returns (bool)",
  "function nonce() view returns (uint256)"
];

// BridgeBase ABI - Events and Functions
export const BridgeBase_ABI = [
  // Events
  "event Burn(address indexed burner, uint256 amount, uint256 indexed nonce)",
  "event Withdraw(address indexed user, uint256 amount, uint256 indexed nonce)",

  // Functions
  "function withdraw(address _tokenAddress, uint256 _amount) external",
  "function burn(address _tokenAddress, uint256 _amount) external",
  "function depositHappenedOnOtherSide(address userAccount, uint256 _amount, uint256 _nonce) external",
  "function processedNonces(uint256) view returns (bool)",
  "function nonce() view returns (uint256)"
];
