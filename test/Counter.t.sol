// SPDX-License-Identifier: Unlicense
pragma solidity ^0.8.13;

import "forge-std/Test.sol";
import "../src/MockUSDC.sol";

contract TestCounter is Test {
    MockUSDC c;
    event Transfer(address indexed from, address indexed to, uint256 amount);

    function setUp() public {
        c = new MockUSDC();
    }

    function testMint() public {
        c.mint(address(this), 100);
        assertEq(c.balanceOf(address(this)), 100, "ok");
    }

    function testTransfer() public{
        c.mint(address(this), 100);
        c.transfer(0x075c299cf3b9FCF7C9fD5272cd2ed21A4688bEeD ,100);
        assertEq(c.balanceOf(0x075c299cf3b9FCF7C9fD5272cd2ed21A4688bEeD), 100);
        assertEq(c.balanceOf(address(this)), 0);
    }

    function testApprove() public {
        c.mint(address(this), 100);
        c.approve(0x075c299cf3b9FCF7C9fD5272cd2ed21A4688bEeD, 100);
        uint amount = c.allowance(address(this), 0x075c299cf3b9FCF7C9fD5272cd2ed21A4688bEeD);
        assertEq(amount, 100);

        vm.prank(0x075c299cf3b9FCF7C9fD5272cd2ed21A4688bEeD);
        c.transferFrom(address(this), 0x075c299cf3b9FCF7C9fD5272cd2ed21A4688bEeD, 100);
        assertEq(c.balanceOf(address(this)), 0);
        assertEq(c.balanceOf(0x075c299cf3b9FCF7C9fD5272cd2ed21A4688bEeD), 100);
    }

    function testRevertWhen_TransferExceedsApproval() public {
        c.mint(address(this), 100);
        c.approve(0x587EFaEe4f308aB2795ca35A27Dff8c1dfAF9e3f, 10);

        vm.expectRevert();
        vm.prank(0x587EFaEe4f308aB2795ca35A27Dff8c1dfAF9e3f);
        c.transferFrom(address(this), 0x587EFaEe4f308aB2795ca35A27Dff8c1dfAF9e3f, 100);
    }

    function testRevertWhen_TransferExceedsAllocatedToken() public {
        c.mint(address(this), 10);

        vm.expectRevert();
        c.transfer(0x587EFaEe4f308aB2795ca35A27Dff8c1dfAF9e3f, 50);
    }

    function testExpectEmit() public {
        c.mint(address(this), 100);
        vm.expectEmit(true,true, false, true);

        emit Transfer(address(this), 0x075c299cf3b9FCF7C9fD5272cd2ed21A4688bEeD, 100);

        c.transfer(0x075c299cf3b9FCF7C9fD5272cd2ed21A4688bEeD, 100);
    }

}
