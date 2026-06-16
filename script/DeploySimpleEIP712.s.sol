// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console} from "forge-std/Script.sol";
import {SimpleEIP712} from "../src/SimpleEIP712.sol";

contract DeploySimpleEIP712 is Script {
    function run() external returns (SimpleEIP712) {
        uint256 deployerKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerKey);

        console.log("Deploying SimpleEIP712...");
        console.log("Deployer:", deployer);

        vm.startBroadcast(deployerKey);

        SimpleEIP712 eip712 = new SimpleEIP712();

        vm.stopBroadcast();

        console.log("SimpleEIP712 deployed at:", address(eip712));

        return eip712;
    }
}