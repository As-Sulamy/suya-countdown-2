// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test, Actor} from "@goodbuild/Test.sol";
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

interface PaymentObserver { function onFixturePayment() external; }

contract CallbackDollar is ERC20 {
    PaymentObserver private observer;
    uint256 public callbacks;

    constructor() ERC20("Test Dollar", "TEST") {}
    function mint(address to, uint256 amount) external { _mint(to, amount); }
    function observe(PaymentObserver next) external { observer = next; }

    function _update(address from, address to, uint256 amount) internal override {
        super._update(from, to, amount);
        PaymentObserver next = observer;
        if (address(next) != address(0)) {
            delete observer;
            ++callbacks;
            next.onFixturePayment();
        }
    }
}

import {SuyaCountdown936e} from "../SuyaCountdown936e.sol";

contract SuyaCountdown936eTest is Test, PaymentObserver {
    CallbackDollar private gd;
    SuyaCountdown936e private app;
    Actor private guest;
    Actor private another;
    bool private nestedBlocked;

    function setUp() public {
        gd = new CallbackDollar();
        app = new SuyaCountdown936e(gd, address(this));
        guest = newActor();
        another = newActor();
        gd.mint(address(this), 10000 ether);
        gd.mint(address(guest), 10000 ether);
        gd.approve(address(app), 10000 ether);
        app.setNight("Album", block.timestamp + 1 hours);
        guest.exec(address(app), abi.encodeCall(app.lightStar, ("Loud", 1)));
    }

    function testExploitUnauthorizedCall() public {
        expectRevert(guest, address(app), abi.encodeCall(app.setNight, ("Mine", block.timestamp + 1 days)), "only the host sets the night");
        expectRevert(guest, address(app), abi.encodeCall(app.sendSpark, (1)), "no sparks to yourself");
        assertEq(app.held(), 0, "nothing is kept here");
    }

    function testExploitReentrancy() public {
        gd.observe(this);
        app.sendSpark(1);
        assertEq(gd.callbacks(), 1, "ERC20 observer ran during payment");
        assertTrue(nestedBlocked, "the nested operation was blocked");
        assertEq(app.sparks(), 1, "one spark");
        assertEq(gd.balanceOf(address(guest)), 10005 ether, "the writer got it");
    }

    function onFixturePayment() external {
        require(msg.sender == address(gd));
        try app.sendSpark(1) {} catch { nestedBlocked = true; }
    }

    function testOwnerIsTheWalletPassedIn() public {
        assertEq(app.publisher(), address(this), "the wallet passed in is the publisher");
    }

    
}
