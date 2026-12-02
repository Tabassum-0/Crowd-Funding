// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {Crowdfunding} from "../../src/Crowdfunding.sol";

contract RefundAttacker {
    Crowdfunding public immutable c;
    uint256 public id;
    uint256 public reentries;

    constructor(Crowdfunding _c) {
        c = _c;
    }

    function contribute(uint256 _id) external payable {
        id = _id;
        c.contribute{value: msg.value}(_id);
    }

    function attack() external {
        c.refund(id);
    }

    receive() external payable {
        if (reentries < 3) {
            reentries++;
            try c.refund(id) {} catch {}
        }
    }
}