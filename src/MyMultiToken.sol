// SPDX-License-Identifier: MIT

pragma solidity 0.8.21;

import {ERC1155} from "./ERC1155.sol";

contract MyMultiToken is ERC1155 {
    function mint(uint256 _tokenId, uint256 _amount, bytes memory _data) external {
        _mint(msg.sender, _tokenId, _amount, _data);
    }

    function batchMint(uint256[] calldata _tokenIds, uint256[] calldata _amount, bytes calldata _data) external {
        _batchMint(msg.sender, _tokenIds, _amount, _data);
    }

    function burn(uint256 _tokenId, uint256 _amount) external {
        _burn(msg.sender, _tokenId, _amount);
    }

    function batchBurn(uint256[] calldata _tokenIds, uint256[] calldata _amounts) external {
        _batchBurn(msg.sender, _tokenIds, _amounts);
    }
}
