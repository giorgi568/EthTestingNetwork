// SPDX-License-Identifier: GPL-3.0
pragma solidity 0.8.26;

import {Test} from "forge-std/Test.sol";
import {Faucet} from "../src/faucet.sol";

contract FaucetTest is Test {
    Faucet public faucet;
    address alice = makeAddr("alice");
    address payable recipient = payable(makeAddr("recipient"));

    function setUp() public {
        faucet = new Faucet();
        vm.deal(alice, 10 ether);
    }

    function test_DeployerIsOwner() public view {
        assertEq(faucet.owner(), address(this));
    }

    function test_DepositAccumulatesAndEmits() public {
        vm.startPrank(alice);
        vm.expectEmit(address(faucet));
        emit Faucet.Deposited(alice, 1 ether);
        faucet.deposit{value: 1 ether}();
        faucet.deposit{value: 2 ether}();
        vm.stopPrank();

        assertEq(faucet.deposits(alice), 3 ether);
        assertEq(address(faucet).balance, 3 ether);
    }

    function test_OwnerCanDrain() public {
        vm.prank(alice);
        faucet.deposit{value: 1 ether}();

        faucet.drain(recipient);

        assertEq(recipient.balance, 1 ether);
        assertEq(address(faucet).balance, 0);
    }

    function test_RevertWhen_NonOwnerDrains() public {
        vm.prank(alice);
        vm.expectRevert(abi.encodeWithSelector(Faucet.NotOwner.selector, alice));
        faucet.drain(recipient);
    }

    function test_AnyoneCanStillWithdrawUpToLimit() public {
        vm.startPrank(alice);
        faucet.deposit{value: 1 ether}();
        faucet.withdraw(1000000000000, recipient);
        assertEq(recipient.balance, 1000000000000);

        vm.expectRevert();
        faucet.withdraw(1000000000001, recipient);
        vm.stopPrank();
    }
}
