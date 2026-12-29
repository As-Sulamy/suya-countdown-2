// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

import {GoodBuildContext} from "./goodbuild/GoodBuildContext.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

error AlreadySetUp();
error NotForThisWallet();
error CheckTheDetails();
error NotOpenRightNow();
error AlreadyDone();
error NothingToCollect();

abstract contract StudioApp is ReentrancyGuard, GoodBuildContext {
    using SafeERC20 for IERC20;

    IERC20 public immutable gd;
    /// The person this app belongs to: their own wallet, passed in, because GoodBuild's daily contract deploys it.
    address public publisher;
    /// G$ this app holds for people. Never more than its balance.
    uint256 public held;

    event MoneyIn(address indexed from, uint256 amount);
    event MoneyOut(address indexed to, uint256 amount);

    constructor(IERC20 gd_, address publisher_) {
        gd = gd_;
        if (publisher_ != address(0)) _start(publisher_);
    }

    /// Runs only while a pointer to the master is being created: a contract has no code until its creation ends.
    function setUp(address publisher_) external {
        if (address(this).code.length != 0 || publisher_ == address(0)) revert AlreadySetUp();
        _start(publisher_);
    }

    function _start(address publisher_) private {
        publisher = publisher_;
        _begin();
    }

    function _begin() internal virtual {}

    modifier onlyPublisher() {
        if (_msgSender() != publisher) revert NotForThisWallet();
        _;
    }

    function _take(uint256 amount) internal {
        if (amount == 0) revert CheckTheDetails();
        held += amount;
        emit MoneyIn(_msgSender(), amount);
        gd.safeTransferFrom(_msgSender(), address(this), amount);
    }

    function _give(address to, uint256 amount) internal {
        if (amount == 0) return;
        held -= amount;
        emit MoneyOut(to, amount);
        gd.safeTransfer(to, amount);
    }

    function _words(string calldata text) internal pure {
        if (bytes(text).length == 0 || bytes(text).length > 96) revert CheckTheDetails();
    }

    /// Longer writing: a page, a pitch, a message.
    function _long(string calldata text) internal pure {
        if (bytes(text).length == 0 || bytes(text).length > 280) revert CheckTheDetails();
    }

    /// Which records a page holds, newest first: the place after its newest one, and how many it has.
    function _page(uint256 count, uint256 back, uint256 size) internal pure returns (uint256 top, uint256 shown) {
        top = back > count / size ? 0 : count - back * size;
        shown = _min(top, size);
    }

    function _pages(uint256 count, uint256 size) internal pure returns (uint256) { return count == 0 ? 1 : (count + size - 1) / size; }

    function _min(uint256 a, uint256 b) internal pure returns (uint256) {
        return a < b ? a : b;
    }
}

contract SuyaCountdown936e is StudioApp {
    constructor(IERC20 gd_, address publisher_) StudioApp(gd_, publisher_) {}

    struct Star { uint256 id; address who; string wish; uint8 colour; uint256 sparks; }
    struct Look { uint256 time; string title; uint256 opens; uint256 lit; uint256 sparks; uint256 mine; Star[] stars; }

    uint256 public constant SPARK = 5 ether;
    string public title;
    uint256 public opens;
    uint256 public sparks;
    Star[] private stars;
    mapping(address => uint256) public starOf;

    function setNight(string calldata title_, uint256 opens_) external onlyPublisher {
        _words(title_);
        if (opens != 0 && (block.timestamp >= opens || stars.length != 0)) revert AlreadyDone();
        if (opens_ <= block.timestamp || opens_ > block.timestamp + 90 days) revert CheckTheDetails();
        (title, opens) = (title_, opens_);
    }

    function lightStar(string calldata wish, uint8 colour) external {
        if (opens == 0 || block.timestamp >= opens) revert NotOpenRightNow();
        if (starOf[_msgSender()] != 0) revert AlreadyDone();
        if (colour > 4) revert CheckTheDetails();
        _words(wish);
        stars.push(Star(stars.length + 1, _msgSender(), wish, colour, 0));
        starOf[_msgSender()] = stars.length;
    }

    function sendSpark(uint256 id) external nonReentrant {
        if (id == 0 || id > stars.length || stars[id - 1].who == _msgSender()) revert CheckTheDetails();
        ++stars[id - 1].sparks;
        ++sparks;
        _take(SPARK);
        _give(stars[id - 1].who, SPARK);
    }

    function look(address user) external view returns (Look memory v) {
        uint256 size = _min(stars.length, 40);
        v = Look(block.timestamp, title, opens, stars.length, sparks, starOf[user], new Star[](size));
        for (uint256 i; i < size; ++i) v.stars[i] = stars[stars.length - 1 - i];
    }
}
