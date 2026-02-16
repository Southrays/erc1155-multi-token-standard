// SPDX-License-Identifier: MIT

pragma solidity 0.8.21;

import {Script} from "forge-std/Script.sol";
import {console} from "forge-std/console.sol";
import {MyMultiToken} from "../src/MyMultiToken.sol";

contract DeployMyMultiToken is Script {
    uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

    function run() external {
        vm.startBroadcast(deployerPrivateKey);
        MyMultiToken myMultiToken = new MyMultiToken();
        vm.stopBroadcast();

        console.log("Contract address:", address(myMultiToken));
    }
}
