// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import "@openzeppelin/contracts/security/Pausable.sol";

/**
 * @title WRXPreSale
 * @dev Pre-sale contract for WRX tokens
 * @notice Handles the pre-sale of WRX tokens with whitelist and vesting
 */
contract WRXPreSale is Ownable, ReentrancyGuard, Pausable {
    using SafeERC20 for IERC20;
    
    IERC20 public immutable wrxToken;
    
    // Sale parameters
    uint256 public rate; // tokens per MATIC
    uint256 public cap; // max tokens to sell
    uint256 public sold; // tokens sold
    uint256 public minContribution; // minimum MATIC contribution
    uint256 public maxContribution; // maximum MATIC contribution
    
    // Sale timing
    uint256 public startTime;
    uint256 public endTime;
    
    // Whitelist
    mapping(address => bool) public whitelist;
    mapping(address => uint256) public contributions;
    mapping(address => uint256) public purchased;
    
    // Vesting
    mapping(address => uint256) public claimed;
    uint256 public vestingStart;
    uint256 public vestingDuration = 180 days; // 6 months
    uint256 public cliffDuration = 30 days; // 1 month cliff
    
    event TokensPurchased(address indexed buyer, uint256 amount, uint256 tokens);
    event TokensClaimed(address indexed buyer, uint256 amount);
    event WhitelistAdded(address indexed account);
    event WhitelistRemoved(address indexed account);
    event RateUpdated(uint256 newRate);
    event SaleTimesUpdated(uint256 startTime, uint256 endTime);
    
    modifier onlyWhitelisted() {
        require(whitelist[msg.sender], "WRXPreSale: not whitelisted");
        _;
    }
    
    modifier saleActive() {
        require(
            block.timestamp >= startTime && block.timestamp <= endTime,
            "WRXPreSale: sale not active"
        );
        _;
    }
    
    constructor(
        address _wrxToken,
        uint256 _rate,
        uint256 _cap,
        uint256 _minContribution,
        uint256 _maxContribution
    ) {
        require(_wrxToken != address(0), "WRXPreSale: invalid token address");
        require(_rate > 0, "WRXPreSale: rate must be greater than 0");
        require(_cap > 0, "WRXPreSale: cap must be greater than 0");
        
        wrxToken = IERC20(_wrxToken);
        rate = _rate;
        cap = _cap;
        minContribution = _minContribution;
        maxContribution = _maxContribution;
    }
    
    /**
     * @dev Purchase tokens with MATIC
     */
    function buyTokens() external payable nonReentrant whenNotPaused onlyWhitelisted saleActive {
        require(msg.value >= minContribution, "WRXPreSale: contribution below minimum");
        require(
            contributions[msg.sender] + msg.value <= maxContribution,
            "WRXPreSale: contribution above maximum"
        );
        
        uint256 tokens = msg.value * rate;
        require(sold + tokens <= cap, "WRXPreSale: cap exceeded");
        
        contributions[msg.sender] += msg.value;
        purchased[msg.sender] += tokens;
        sold += tokens;
        
        emit TokensPurchased(msg.sender, msg.value, tokens);
    }
    
    /**
     * @dev Claim vested tokens
     */
    function claimTokens() external nonReentrant {
        require(vestingStart > 0, "WRXPreSale: vesting not started");
        require(purchased[msg.sender] > 0, "WRXPreSale: no tokens purchased");
        
        uint256 claimable = getClaimableAmount(msg.sender);
        require(claimable > 0, "WRXPreSale: no tokens to claim");
        
        claimed[msg.sender] += claimable;
        wrxToken.safeTransfer(msg.sender, claimable);
        
        emit TokensClaimed(msg.sender, claimable);
    }
    
    /**
     * @dev Get claimable token amount for an address
     * @param account Address to check
     * @return Claimable token amount
     */
    function getClaimableAmount(address account) public view returns (uint256) {
        if (vestingStart == 0 || purchased[account] == 0) {
            return 0;
        }
        
        if (block.timestamp < vestingStart + cliffDuration) {
            return 0;
        }
        
        uint256 totalVestable = purchased[account];
        uint256 timeElapsed = block.timestamp - vestingStart;
        
        if (timeElapsed >= vestingDuration) {
            return totalVestable - claimed[account];
        }
        
        uint256 vestedAmount = (totalVestable * timeElapsed) / vestingDuration;
        return vestedAmount - claimed[account];
    }
    
    /**
     * @dev Add address to whitelist
     * @param account Address to whitelist
     */
    function addToWhitelist(address account) external onlyOwner {
        whitelist[account] = true;
        emit WhitelistAdded(account);
    }
    
    /**
     * @dev Add multiple addresses to whitelist
     * @param accounts Addresses to whitelist
     */
    function addToWhitelistBatch(address[] calldata accounts) external onlyOwner {
        for (uint256 i = 0; i < accounts.length; i++) {
            whitelist[accounts[i]] = true;
            emit WhitelistAdded(accounts[i]);
        }
    }
    
    /**
     * @dev Remove address from whitelist
     * @param account Address to remove
     */
    function removeFromWhitelist(address account) external onlyOwner {
        whitelist[account] = false;
        emit WhitelistRemoved(account);
    }
    
    /**
     * @dev Update sale rate
     * @param _rate New rate
     */
    function updateRate(uint256 _rate) external onlyOwner {
        require(_rate > 0, "WRXPreSale: rate must be greater than 0");
        rate = _rate;
        emit RateUpdated(_rate);
    }
    
    /**
     * @dev Set sale times
     * @param _startTime Sale start time
     * @param _endTime Sale end time
     */
    function setSaleTimes(uint256 _startTime, uint256 _endTime) external onlyOwner {
        require(_startTime < _endTime, "WRXPreSale: invalid times");
        startTime = _startTime;
        endTime = _endTime;
        emit SaleTimesUpdated(_startTime, _endTime);
    }
    
    /**
     * @dev Start vesting period
     */
    function startVesting() external onlyOwner {
        require(vestingStart == 0, "WRXPreSale: vesting already started");
        vestingStart = block.timestamp;
    }
    
    /**
     * @dev Withdraw MATIC funds
     */
    function withdrawFunds() external onlyOwner {
        payable(owner()).transfer(address(this).balance);
    }
    
    /**
     * @dev Emergency token withdrawal
     * @param amount Amount to withdraw
     */
    function emergencyWithdraw(uint256 amount) external onlyOwner {
        wrxToken.safeTransfer(owner(), amount);
    }
    
    /**
     * @dev Pause the pre-sale
     */
    function pause() external onlyOwner {
        _pause();
    }
    
    /**
     * @dev Unpause the pre-sale
     */
    function unpause() external onlyOwner {
        _unpause();
    }
}
