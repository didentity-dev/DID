// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts-upgradeable/token/ERC20/ERC20Upgradeable.sol";
import "@openzeppelin/contracts-upgradeable/token/ERC20/extensions/ERC20BurnableUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/access/AccessControlUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";

contract DIDToken is
    Initializable,
    ERC20Upgradeable,
    ERC20BurnableUpgradeable,
    AccessControlUpgradeable,
    UUPSUpgradeable
{
    /// @custom:oz-upgrades-unsafe-allow constructor
    constructor() {
        _disableInitializers();
    }

    uint256 public constant MAX_SUPPLY = 210000000 * 10 ** 18;
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");

    uint256 public canMintAmount;

    function initialize() initializer public {
        __ERC20_init("Digital ID Token", "DID");
        __ERC20Burnable_init();
        __AccessControl_init();
        __UUPSUpgradeable_init();

        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        _grantRole(MINTER_ROLE, msg.sender);
    }

    function mint(address to, uint256 amount) external onlyRole(MINTER_ROLE) {
        require(totalSupply() + amount <= MAX_SUPPLY, "DID: Exceeds max supply");
        require(canMintAmount >= amount, "DID: Exceeds can mint amount");
        _mint(to, amount);
        canMintAmount -= amount;
    }

    function batchMint(address[] calldata recipients, uint256[] calldata amounts) external onlyRole(MINTER_ROLE) {
        require(recipients.length == amounts.length, "DID: Arrays length mismatch");
        uint256 totalAmount = 0;
        for (uint256 i = 0; i < amounts.length; i++) {
            totalAmount += amounts[i];
        }
        require(totalSupply() + totalAmount <= MAX_SUPPLY, "DID: Exceeds max supply");
        require(canMintAmount >= totalAmount, "DID: Exceeds can mint amount");
        canMintAmount -= totalAmount;
        for (uint256 i = 0; i < recipients.length; i++) {
            _mint(recipients[i], amounts[i]);
        }
    }

    function _authorizeUpgrade(address newImplementation)
        internal
        override
        onlyRole(DEFAULT_ADMIN_ROLE)
    {}

    function grantMinterRole(address account) external onlyRole(DEFAULT_ADMIN_ROLE) {
        grantRole(MINTER_ROLE, account);
    }

    function revokeMinterRole(address account) external onlyRole(DEFAULT_ADMIN_ROLE) {
        revokeRole(MINTER_ROLE, account);
    }

    function setCanMintAmount(uint256 amount) external onlyRole(DEFAULT_ADMIN_ROLE) {
        canMintAmount = amount;
    }

    function increaseCanMintAmount(uint256 amount) external onlyRole(DEFAULT_ADMIN_ROLE) {
        canMintAmount += amount;
    }

    function maxSupply() public pure returns (uint256) {
        return MAX_SUPPLY;
    }

    uint256[50] private __gap;
}
