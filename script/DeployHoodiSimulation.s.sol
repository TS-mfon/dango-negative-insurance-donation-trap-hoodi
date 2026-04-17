// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../src/mocks/MockToken.sol";
import "../src/mocks/DangoNegativeInsuranceDonationProtocolMock.sol";
import "../src/mocks/DangoNegativeInsuranceDonationAttacker.sol";
import "../src/DangoNegativeInsuranceDonationResponse.sol";
import "../src/DangoNegativeInsuranceDonationEnvironmentRegistry.sol";

interface VmScript {
    function startBroadcast() external;
    function stopBroadcast() external;
    function addr(uint256 privateKey) external returns (address);
    function envUint(string calldata key) external returns (uint256);
}

contract DeployHoodiSimulation {
    VmScript internal constant vm = VmScript(address(uint160(uint256(keccak256("hevm cheat code")))));

    struct Deployment {
        address token;
        address protocol;
        address attacker;
        address response;
        address registry;
    }

    function run() external returns (Deployment memory out) {
        uint256 deployerKey = vm.envUint("HOODI_PRIVATE_KEY");
        address deployer = vm.addr(deployerKey);
        vm.startBroadcast();
        MockToken token = new MockToken();
        DangoNegativeInsuranceDonationProtocolMock protocol = new DangoNegativeInsuranceDonationProtocolMock(address(token));
        DangoNegativeInsuranceDonationAttacker attacker = new DangoNegativeInsuranceDonationAttacker(address(protocol));
        DangoNegativeInsuranceDonationEnvironmentRegistry registry = new DangoNegativeInsuranceDonationEnvironmentRegistry(keccak256("dango-negative-insurance-donation-trap-hoodi"), address(protocol), deployer, deployer, true);
        DangoNegativeInsuranceDonationResponse response = new DangoNegativeInsuranceDonationResponse(address(registry));
        protocol.setEmergencyModule(address(response));
        protocol.seedHealthy(address(attacker));
        registry.setConfig(keccak256("dango-negative-insurance-donation-trap-hoodi"), address(protocol), address(response), address(response), true);
        out = Deployment(address(token), address(protocol), address(attacker), address(response), address(registry));
        vm.stopBroadcast();
    }
}
