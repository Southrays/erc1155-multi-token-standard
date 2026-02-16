// SPDX-License-Identifier: MIT

pragma solidity 0.8.21;

import {IERC1155} from "./IERC1155.sol";
import {ERC165} from "./ERC165.sol";
import {IERC1155TokenReceiver} from "./IERC1155TokenReceiver.sol";

contract ERC1155 is IERC1155 {
    ///////////////////////////
    /////     Errors     /////
    /////////////////////////
    error ERC1155__InvalidAddress();
    error ERC1155__TransactionIsNotApproved();
    error ERC1155__InvalidReceiverAddress();
    error ERC1155__InvalidSenderAddress();
    error ERC1155__UnsafeTransfer();
    error ERC1155__TokenIdsLengthAndAmountLengthMustBeTheSame();
    error ERC1155__OwnersLengthAndTokenIdsLengthMustBeTheSame();
    error ERC1155__InsufficientBalance();

    //////////////////////////////
    /////     Variables     /////
    ////////////////////////////
    mapping(address owner => mapping(uint256 tokenId => uint256 tokenBalance)) public balanceOf;
    mapping(address owner => mapping(address operator => bool isAllowed)) public isApprovedForAll;

    ///////////////////////////////////////
    /////     External Functions     /////
    /////////////////////////////////////
    function safeTransferFrom(address _from, address _to, uint256 _tokenId, uint256 _amount, bytes calldata _data)
        external
    {
        uint256 senderBalance = balanceOf[_from][_tokenId];
        if (msg.sender != _from || !isApprovedForAll[_from][msg.sender]) revert ERC1155__TransactionIsNotApproved();
        if (senderBalance < _amount) revert ERC1155__InsufficientBalance();
        if (_to == address(0)) revert ERC1155__InvalidReceiverAddress();

        balanceOf[_from][_tokenId] -= _amount;
        balanceOf[_to][_tokenId] += _amount;

        emit TransferSingle(msg.sender, _from, _to, _tokenId, _amount);

        if (_to.code.length >= 0) {
            if (
                IERC1155TokenReceiver(_to).onERC1155Received(msg.sender, _from, _tokenId, _amount, _data)
                    != IERC1155TokenReceiver.onERC1155Received.selector
            ) revert ERC1155__UnsafeTransfer();
        }
    }

    function safeBatchTransferFrom(
        address _from,
        address _to,
        uint256[] calldata _tokenIds,
        uint256[] calldata _amounts,
        bytes calldata _data
    ) external {
        if (msg.sender != _from || !isApprovedForAll[_from][msg.sender]) revert ERC1155__TransactionIsNotApproved();
        if (_tokenIds.length != _amounts.length) revert ERC1155__TokenIdsLengthAndAmountLengthMustBeTheSame();
        if (_to == address(0)) revert ERC1155__InvalidReceiverAddress();

        for (uint256 i = 0; i < _tokenIds.length; i++) {
            uint256 senderBalance = balanceOf[_from][_tokenIds[i]];
            if (senderBalance < _amounts[i]) revert ERC1155__InsufficientBalance();

            balanceOf[_from][_tokenIds[i]] -= _amounts[i];
            balanceOf[_to][_tokenIds[i]] += _amounts[i];

            emit TransferSingle(msg.sender, _from, _to, _tokenIds[i], _amounts[i]);
        }

        if (_to.code.length >= 0) {
            if (
                IERC1155TokenReceiver(_to).onERC1155BatchReceived(msg.sender, _from, _tokenIds, _amounts, _data)
                    != IERC1155TokenReceiver.onERC1155BatchReceived.selector
            ) revert ERC1155__UnsafeTransfer();
        }
    }

    function setApprovalForAll(address _operator, bool _approved) external {
        if (_operator == address(0)) revert ERC1155__InvalidAddress();
        isApprovedForAll[msg.sender][_operator] = _approved;

        emit ApprovalForAll(msg.sender, _operator, _approved);
    }

    ///////////////////////////////////////
    /////     Internal Functions     /////
    /////////////////////////////////////
    function _mint(address _to, uint256 _tokenId, uint256 _amount, bytes memory _data) internal {
        if (_to == address(0)) revert ERC1155__InvalidReceiverAddress();

        balanceOf[_to][_tokenId] += _amount;

        emit TransferSingle(msg.sender, address(0), _to, _tokenId, _amount);

        if (_to.code.length >= 0) {
            if (
                IERC1155TokenReceiver(_to).onERC1155Received(msg.sender, address(0), _tokenId, _amount, _data)
                    != IERC1155TokenReceiver.onERC1155Received.selector
            ) revert ERC1155__UnsafeTransfer();
        }
    }

    function _batchMint(address _to, uint256[] calldata _tokenIds, uint256[] calldata _amounts, bytes calldata _data)
        internal
    {
        if (_to == address(0)) revert ERC1155__InvalidReceiverAddress();
        if (_tokenIds.length != _amounts.length) revert ERC1155__TokenIdsLengthAndAmountLengthMustBeTheSame();

        for (uint256 i = 0; i < _tokenIds.length; i++) {
            balanceOf[_to][_tokenIds[i]] += _amounts[i];

            emit TransferSingle(msg.sender, address(0), _to, _tokenIds[i], _amounts[i]);
        }

        if (_to.code.length >= 0) {
            if (
                IERC1155TokenReceiver(_to).onERC1155BatchReceived(msg.sender, address(0), _tokenIds, _amounts, _data)
                    != IERC1155TokenReceiver.onERC1155BatchReceived.selector
            ) revert ERC1155__UnsafeTransfer();
        }
    }

    function _burn(address _from, uint256 _tokenId, uint256 _amount) internal {
        if (_from == address(0)) revert ERC1155__InvalidSenderAddress();
        if (balanceOf[_from][_tokenId] < _amount) revert ERC1155__InsufficientBalance();
        balanceOf[_from][_tokenId] -= _amount;

        emit TransferSingle(msg.sender, _from, address(0), _tokenId, _amount);
    }

    function _batchBurn(address _from, uint256[] calldata _tokenIds, uint256[] calldata _amounts) internal {
        if (_from == address(0)) revert ERC1155__InvalidSenderAddress();
        if (_tokenIds.length != _amounts.length) revert ERC1155__TokenIdsLengthAndAmountLengthMustBeTheSame();

        for (uint256 i = 0; i < _tokenIds.length; i++) {
            balanceOf[_from][_tokenIds[i]] -= _amounts[i];

            emit TransferSingle(msg.sender, _from, address(0), _tokenIds[i], _amounts[i]);
        }
    }

    ///////////////////////////////////////////////////
    /////     External Pure & View Functions     /////
    /////////////////////////////////////////////////
    function balanceOfBatch(address[] calldata _owners, uint256[] calldata _tokenIds)
        external
        view
        returns (uint256[] memory balances)
    {
        if (_owners.length != _tokenIds.length) revert ERC1155__OwnersLengthAndTokenIdsLengthMustBeTheSame();
        balances = new uint256[](_owners.length);

        for (uint256 i = 0; i < _owners.length; i++) {
            balances[i] = balanceOf[_owners[i]][_tokenIds[i]];
        }
        return balances;
    }

    function uri(uint256 _tokenId) external view returns (string memory) {}
}
