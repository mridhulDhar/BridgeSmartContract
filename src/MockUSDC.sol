// SPDX-License-Identifier: Unlicense
pragma solidity ^0.8.13;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

contract MockUSDC is ERC20, Ownable{
    constructor() ERC20("Mock USD Coin", "USDC") Ownable(msg.sender){

    }

    function mint(address _to, uint256 amount) public onlyOwner{
        _mint(_to, amount);
    }
}