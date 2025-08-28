// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/security/Pausable.sol";

/**
 * @title WRXToken
 * @dev ERC20 token for WRX Platform
 * @notice Native utility token for the WRX property investment platform
 */
contract WRXToken is ERC20, ERC20Burnable, Ownable, Pausable {
    uint256 public constant MAX_SUPPLY = 1000000000 * 10**18; // 1 billion tokens
    
    // Tokenomics allocation percentages
    uint256 public constant TEAM_ALLOCATION = 15; // 15%
    uint256 public constant ADVISORS_ALLOCATION = 5; // 5%
    uint256 public constant MARKETING_ALLOCATION = 10; // 10%
    uint256 public constant TREASURY_ALLOCATION = 20; // 20%
    uint256 public constant PRESALE_ALLOCATION = 30; // 30%
    uint256 public constant PUBLIC_SALE_ALLOCATION = 20; // 20%
    
    mapping(address => bool) public minters;
    
    event MinterAdded(address indexed minter);
    event MinterRemoved(address indexed minter);
    
    modifier onlyMinter() {
        require(minters[msg.sender] || msg.sender == owner(), "WRXToken: caller is not a minter");
        _;
    }
    
    constructor() ERC20("WRX Platform Token", "WRX") {
        // Initial mint to deployer for distribution
        _mint(msg.sender, MAX_SUPPLY);
    }
    
    /**
     * @dev Add minter address
     * @param _minter Address to add as minter
     */
    function addMinter(address _minter) external onlyOwner {
        require(_minter != address(0), "WRXToken: invalid minter address");
        minters[_minter] = true;
        emit MinterAdded(_minter);
    }
    
    /**
     * @dev Remove minter address
     * @param _minter Address to remove as minter
     */
    function removeMinter(address _minter) external onlyOwner {
        minters[_minter] = false;
        emit MinterRemoved(_minter);
    }
    
    /**
     * @dev Pause token transfers
     */
    function pause() external onlyOwner {
        _pause();
    }
    
    /**
     * @dev Unpause token transfers
     */
    function unpause() external onlyOwner {
        _unpause();
    }
    
    /**
     * @dev Override transfer to include pausable functionality
     */
    function _beforeTokenTransfer(
        address from,
        address to,
        uint256 amount
    ) internal override whenNotPaused {
        super._beforeTokenTransfer(from, to, amount);
    }
    
    /**
     * @dev Emergency function to recover accidentally sent tokens
     * @param token Token address to recover
     * @param amount Amount to recover
     */
    function recoverERC20(address token, uint256 amount) external onlyOwner {
        require(token != address(this), "WRXToken: cannot recover WRX tokens");
        IERC20(token).transfer(owner(), amount);
    }
}
