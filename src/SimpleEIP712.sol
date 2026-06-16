// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import "@openzeppelin/contracts/utils/cryptography/EIP712.sol";

contract SimpleEIP712 is EIP712 {
    using ECDSA for bytes32;

    struct Transfer {
        address from;
        address to;
        uint256 amount;
        uint256 nonce;
    }

    bytes32 private constant TRANSFER_TYPEHASH = keccak256("Transfer(address from,address to,uint256 amount,uint256 nonce)");

    mapping(address => uint256) public nonces;

    event TokensTransferred(address indexed from, address indexed to, uint256 amount);

    constructor() EIP712("SimpleEIP712", "1") {}

    function executeTransfer(
        address from,
        address to,
        uint256 amount,
        uint256 nonce,
        bytes memory signature
    ) external {
        require(nonce == nonces[from], "Invalid nonce");

        bytes32 structHash = keccak256(
            abi.encode(
                TRANSFER_TYPEHASH,
                from,
                to,
                amount,
                nonce
            )
        );

        bytes32 digest = _hashTypedDataV4(structHash);
        address signer = digest.recover(signature);
        require(signer == from, "Invalid signature");

        nonces[from]++;

        emit TokensTransferred(from, to, amount);
    }

    function getDigest(
        address from,
        address to,
        uint256 amount,
        uint256 nonce
    ) external view returns (bytes32) {
        bytes32 structHash = keccak256(
            abi.encode(
                TRANSFER_TYPEHASH,
                from,
                to,
                amount,
                nonce
            )
        );
        return _hashTypedDataV4(structHash);
    }
}