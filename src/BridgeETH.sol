// SPDX-License-Identifier: Unlicense
pragma solidity ^0.8.13;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract BridgeETH is Ownable {

    uint256 public balance;
    address public tokenAddress;
    uint256 public nonce;

    mapping(address => uint256) public pendingBlance;
    mapping(uint256 => bool) public processedNonces;

    event Deposit(address indexed depositor, uint256 amount, uint256 indexed nonce);
    event Unlock(address indexed user, uint256 amount, uint256 indexed nonce);

    constructor(address _tokenAddress) Ownable(msg.sender){
        tokenAddress = _tokenAddress;
    }

    function lock(IERC20 _tokenAddress, uint256 _amount) public {
        require(address(_tokenAddress) == tokenAddress, "Invalid token address");
        require(_amount > 0, "Amount must be greater than 0");
        require(_tokenAddress.allowance(msg.sender, address(this)) >= _amount, "Insufficient allowance");
        require(_tokenAddress.transferFrom(msg.sender, address(this), _amount), "Transfer failed");

        nonce++;
        emit Deposit(msg.sender, _amount, nonce);
    }

    function unlock(IERC20 _tokenAddress, uint256 _amount) public {
        require(address(_tokenAddress) == tokenAddress, "Invalid token address");
        require(_amount > 0, "Amount must be greater than 0");
        require(pendingBlance[msg.sender] >= _amount, "Insufficient pending balance");

        pendingBlance[msg.sender] -= _amount;
        require(_tokenAddress.transfer(msg.sender, _amount), "Transfer failed");

        nonce++;
        emit Unlock(msg.sender, _amount, nonce);
    }

    function burnedOnOtherSide(address userAccount, uint256 _amount, uint256 _nonce) public onlyOwner {
        require(!processedNonces[_nonce], "Nonce already processed");
        require(_amount > 0, "Amount must be greater than 0");

        processedNonces[_nonce] = true;
        pendingBlance[userAccount] += _amount;
    }
}