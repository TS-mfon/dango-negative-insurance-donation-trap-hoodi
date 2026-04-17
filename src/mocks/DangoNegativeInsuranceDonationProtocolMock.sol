// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IMockToken {
    function mint(address to, uint256 amount) external;
    function balanceOf(address owner) external view returns (uint256);
}

contract DangoNegativeInsuranceDonationProtocolMock {
    address public constant DEFAULT_TOKEN = address(0x0000000000000000000000000000000000002002);
    address public token = DEFAULT_TOKEN;
    address public attacker;
    bool public paused;
    bool public staged;
    uint256 public insuranceUsdcBalance;
    uint256 public vaultUsdcBalance;
    uint256 public protocolUsdcBalance;
    int256 public cumulativeDonationAccounting;
    uint256 public totalWithdrawableCollateral;
    uint256 public totalSettlementCredit;
    uint256 public solvencyBuffer;
    uint256 public pendingBridgeWithdrawals;

    function seedHealthy(address attacker_) external {
        attacker = attacker_;
        if (token == address(0)) token = DEFAULT_TOKEN;
        paused = false;
        staged = false;
        insuranceUsdcBalance = 500_000e18;
        vaultUsdcBalance = 1_000_000e18;
        protocolUsdcBalance = 1_500_000e18;
        cumulativeDonationAccounting = int256(0);
        totalWithdrawableCollateral = 100_000e18;
        totalSettlementCredit = 0;
        solvencyBuffer = 900_000e18;
        pendingBridgeWithdrawals = 0;
    }

    function setToken(address token_) external {
        token = token_;
    }

    function stageNegativeInsuranceDonation() external {
        insuranceUsdcBalance = 100_000e18;
        vaultUsdcBalance = 1_000_000e18;
        protocolUsdcBalance = 1_100_000e18;
        cumulativeDonationAccounting = int256(400_000e18);
        totalWithdrawableCollateral = 500_000e18;
        totalSettlementCredit = 400_000e18;
        solvencyBuffer = 100_000e18;
        pendingBridgeWithdrawals = 400_000e18;
        staged = true;
    }

    function bridgeWithdraw() external {
        require(!paused, "PROTOCOL_PAUSED");
        require(staged, "EXPLOIT_NOT_STAGED");
        IMockToken(token).mint(attacker, 100e18);
    }

    function pauseAll() external {
        paused = true;
    }

    function attackerBalance() external view returns (uint256) {
        return IMockToken(token).balanceOf(attacker);
    }

    function getMetrics() external view returns (uint256, uint256, uint256, int256, uint256, uint256, uint256, uint256, uint256, bool) {
        return (insuranceUsdcBalance, vaultUsdcBalance, protocolUsdcBalance, cumulativeDonationAccounting, totalWithdrawableCollateral, totalSettlementCredit, solvencyBuffer, pendingBridgeWithdrawals, block.number, paused);
    }
}
