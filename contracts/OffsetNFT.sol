// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract OffsetNFT is ERC721, Ownable {
    uint256 public counter;

    constructor() ERC721("Offset Certificate", "OFT") {}

    function mintNFT(address to) external onlyOwner returns (uint256) {
        counter++;
        _mint(to, counter);
        return counter;
    }
}
