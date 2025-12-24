// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract CarbonCreditToken is ERC20, Ownable {
    address public registry;

    constructor(address _registry) ERC20("Carbon Credit Token", "CCT") {
        registry = _registry;
    }

    modifier onlyRegistry() {
        require(msg.sender == registry, "Not authorized registry");
        _;
    }

    function mint(address to, uint256 amount) external onlyRegistry {
        _mint(to, amount);
    }

    function burn(uint256 amount) external {
        _burn(msg.sender, amount);
    }

    function burnFrom(address account, uint256 amount) external onlyRegistry {
        _burn(account, amount);
    }

    function setRegistry(address _registry) external onlyOwner {
        registry = _registry;
    }
}
