// SPDX-License-Identifier: Unlicense
pragma solidity ^0.8.13;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

interface IWUSDC is IERC20 {
    function mint(address _to, uint256 _amount) external;
    function burn(address _from, uint256 _amount) external;
}

contract BridgeBase is Ownable{
    uint256 public balance;
    address public tokenAddress;
    uint256 public nonce;

    mapping(address => uint256) public pendingBalance;
    mapping(uint256 => bool) public processedNonces;

    event Burn(address indexed burner, uint256 amount, uint256 indexed nonce);
    event Withdraw(address indexed user, uint256 amount, uint256 indexed nonce);

    constructor(address _tokenAddress) Ownable(msg.sender){
        tokenAddress = _tokenAddress;
    }

    function withdraw(IWUSDC _tokenAddress, uint256 _amount) public {
        require(address(_tokenAddress) == tokenAddress, "Invalid token address");
        require(_amount > 0, "Amount must be greater than 0");
        require(pendingBalance[msg.sender] >= _amount, "Insufficient pending balance");

        pendingBalance[msg.sender] -= _amount;
        _tokenAddress.mint(msg.sender, _amount);

        nonce++;
        emit Withdraw(msg.sender, _amount, nonce);
    }

    function burn(IWUSDC _tokenAddress, uint256 _amount) public {
        require(address(_tokenAddress) == tokenAddress, "Invalid token address");
        require(_amount > 0, "Amount must be greater than 0");

        _tokenAddress.burn(msg.sender, _amount);

        nonce++;
        emit Burn(msg.sender, _amount, nonce);
    }

    function depositHappenedOnOtherSide(address userAccount, uint256 _amount, uint256 _nonce) public onlyOwner {
        require(!processedNonces[_nonce], "Nonce already processed");
        require(_amount > 0, "Amount must be greater than 0");

        processedNonces[_nonce] = true;
        pendingBalance[userAccount] += _amount;
    }
}