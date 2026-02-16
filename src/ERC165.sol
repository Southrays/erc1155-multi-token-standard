// SPDX-License-Identifier: MIT

pragma solidity 0.8.21;

contract ERC165 {
    function supportsInterface(bytes4 interfaceID) external pure returns (bool) {
        return interfaceID == 0x01ffc9a7 || interfaceID == 0x4e2312e0;
    }
}
