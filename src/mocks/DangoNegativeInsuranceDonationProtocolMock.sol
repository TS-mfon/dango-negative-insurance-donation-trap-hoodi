// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IMockToken {
    function mint(address to, uint256 amount) external;
    function balanceOf(address owner) external view returns (uint256);
}

contract DangoNegativeInsuranceDonationProtocolMock {
    address public owner;
    address public emergencyModule;
    address public token;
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

    error NotOwner();
    error NotEmergencyModule();
    error ProtocolPaused();

    constructor(address token_) {
        owner = msg.sender;
        token = token_;
    }

    function setEmergencyModule(address emergencyModule_) external {
        _claimOwnerIfNeeded();
        if (msg.sender != owner) revert NotOwner();
        emergencyModule = emergencyModule_;
    }

    function setToken(address token_) external {
        _claimOwnerIfNeeded();
        if (msg.sender != owner) revert NotOwner();
        token = token_;
    }

    function seedHealthy(address attacker_) external {
        _claimOwnerIfNeeded();
        if (msg.sender != owner) revert NotOwner();
        attacker = attacker_;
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

    function stageNegativeInsuranceDonation() external {
        if (paused) revert ProtocolPaused();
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
        if (paused) revert ProtocolPaused();
        require(staged, "EXPLOIT_NOT_STAGED");
        IMockToken(token).mint(attacker, 100e18);
    }

    function emergencyPause() external {
        if (msg.sender != emergencyModule) revert NotEmergencyModule();
        paused = true;
    }

    function attackerBalance() external view returns (uint256) {
        return IMockToken(token).balanceOf(attacker);
    }

    function getMetrics() external view returns (uint256, uint256, uint256, int256, uint256, uint256, uint256, uint256, uint256, bool) {
        return (insuranceUsdcBalance, vaultUsdcBalance, protocolUsdcBalance, cumulativeDonationAccounting, totalWithdrawableCollateral, totalSettlementCredit, solvencyBuffer, pendingBridgeWithdrawals, block.number, paused);
    }

    function _claimOwnerIfNeeded() internal {
        if (owner == address(0)) owner = msg.sender;
    }
}
