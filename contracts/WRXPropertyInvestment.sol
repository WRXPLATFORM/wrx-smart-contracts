// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import "@openzeppelin/contracts/security/Pausable.sol";

/**
 * @title WRXPropertyInvestment
 * @dev Property investment platform contract
 * @notice Handles tokenized property investments and yield distribution
 */
contract WRXPropertyInvestment is Ownable, ReentrancyGuard, Pausable {
    using SafeERC20 for IERC20;
    
    IERC20 public immutable wrxToken;
    
    struct Property {
        uint256 id;
        string name;
        string location;
        uint256 totalValue;
        uint256 totalShares;
        uint256 sharesAvailable;
        uint256 pricePerShare;
        uint256 expectedYield;
        bool active;
        address propertyManager;
        uint256 createdAt;
    }
    
    struct Investment {
        uint256 propertyId;
        uint256 shares;
        uint256 investedAmount;
        uint256 claimedYield;
        uint256 investedAt;
    }
    
    // Platform settings
    uint256 public platformFeePercentage; // in basis points (250 = 2.5%)
    uint256 public minInvestmentAmount;
    address public feeCollector;
    
    // Counters
    uint256 public nextPropertyId = 1;
    uint256 public totalProperties;
    uint256 public totalInvestments;
    
    // Storage
    mapping(uint256 => Property) public properties;
    mapping(address => mapping(uint256 => Investment)) public investments;
    mapping(address => uint256[]) public userProperties;
    mapping(uint256 => address[]) public propertyInvestors;
    mapping(uint256 => uint256) public propertyYieldPool;
    
    // Events
    event PropertyListed(
        uint256 indexed propertyId,
        string name,
        uint256 totalValue,
        uint256 totalShares,
        uint256 pricePerShare
    );
    event InvestmentMade(
        address indexed investor,
        uint256 indexed propertyId,
        uint256 shares,
        uint256 amount
    );
    event YieldDistributed(
        uint256 indexed propertyId,
        uint256 totalYield,
        uint256 timestamp
    );
    event YieldClaimed(
        address indexed investor,
        uint256 indexed propertyId,
        uint256 amount
    );
    event PropertyStatusUpdated(uint256 indexed propertyId, bool active);
    
    modifier validProperty(uint256 _propertyId) {
        require(_propertyId > 0 && _propertyId < nextPropertyId, "Invalid property ID");
        require(properties[_propertyId].active, "Property not active");
        _;
    }
    
    modifier onlyPropertyManager(uint256 _propertyId) {
        require(
            msg.sender == properties[_propertyId].propertyManager || msg.sender == owner(),
            "Not authorized"
        );
        _;
    }
    
    constructor(
        address _wrxToken,
        uint256 _platformFeePercentage,
        uint256 _minInvestmentAmount
    ) {
        require(_wrxToken != address(0), "Invalid token address");
        require(_platformFeePercentage <= 1000, "Fee too high"); // Max 10%
        
        wrxToken = IERC20(_wrxToken);
        platformFeePercentage = _platformFeePercentage;
        minInvestmentAmount = _minInvestmentAmount;
        feeCollector = msg.sender;
    }
    
    /**
     * @dev List a new property for investment
     */
    function listProperty(
        string memory _name,
        string memory _location,
        uint256 _totalValue,
        uint256 _totalShares,
        uint256 _expectedYield,
        address _propertyManager
    ) external onlyOwner {
        require(bytes(_name).length > 0, "Name required");
        require(bytes(_location).length > 0, "Location required");
        require(_totalValue > 0, "Invalid total value");
        require(_totalShares > 0, "Invalid total shares");
        require(_propertyManager != address(0), "Invalid manager");
        
        uint256 propertyId = nextPropertyId++;
        uint256 pricePerShare = _totalValue / _totalShares;
        
        properties[propertyId] = Property({
            id: propertyId,
            name: _name,
            location: _location,
            totalValue: _totalValue,
            totalShares: _totalShares,
            sharesAvailable: _totalShares,
            pricePerShare: pricePerShare,
            expectedYield: _expectedYield,
            active: true,
            propertyManager: _propertyManager,
            createdAt: block.timestamp
        });
        
        totalProperties++;
        
        emit PropertyListed(propertyId, _name, _totalValue, _totalShares, pricePerShare);
    }
    
    /**
     * @dev Invest in a property
     */
    function invest(uint256 _propertyId, uint256 _shares) 
        external 
        nonReentrant 
        whenNotPaused 
        validProperty(_propertyId) 
    {
        Property storage property = properties[_propertyId];
        require(_shares > 0, "Invalid shares amount");
        require(_shares <= property.sharesAvailable, "Not enough shares available");
        
        uint256 investmentAmount = _shares * property.pricePerShare;
        require(investmentAmount >= minInvestmentAmount, "Below minimum investment");
        
        // Transfer tokens from investor
        wrxToken.safeTransferFrom(msg.sender, address(this), investmentAmount);
        
        // Calculate platform fee
        uint256 platformFee = (investmentAmount * platformFeePercentage) / 10000;
        uint256 netInvestment = investmentAmount - platformFee;
        
        // Transfer fee to collector
        if (platformFee > 0) {
            wrxToken.safeTransfer(feeCollector, platformFee);
        }
        
        // Update property data
        property.sharesAvailable -= _shares;
        
        // Update or create investment
        Investment storage investment = investments[msg.sender][_propertyId];
        if (investment.shares == 0) {
            // New investment
            investment.propertyId = _propertyId;
            investment.investedAt = block.timestamp;
            userProperties[msg.sender].push(_propertyId);
            propertyInvestors[_propertyId].push(msg.sender);
        }
        
        investment.shares += _shares;
        investment.investedAmount += netInvestment;
        totalInvestments++;
        
        emit InvestmentMade(msg.sender, _propertyId, _shares, investmentAmount);
    }
    
    /**
     * @dev Distribute yield to a property
     */
    function distributeYield(uint256 _propertyId, uint256 _yieldAmount) 
        external 
        nonReentrant 
        onlyPropertyManager(_propertyId) 
    {
        require(_yieldAmount > 0, "Invalid yield amount");
        
        // Transfer yield tokens to contract
        wrxToken.safeTransferFrom(msg.sender, address(this), _yieldAmount);
        
        // Add to property yield pool
        propertyYieldPool[_propertyId] += _yieldAmount;
        
        emit YieldDistributed(_propertyId, _yieldAmount, block.timestamp);
    }
    
    /**
     * @dev Claim yield for a specific property
     */
    function claimYield(uint256 _propertyId) external nonReentrant {
        Investment storage investment = investments[msg.sender][_propertyId];
        require(investment.shares > 0, "No investment found");
        
        uint256 claimableYield = getClaimableYield(msg.sender, _propertyId);
        require(claimableYield > 0, "No yield to claim");
        
        investment.claimedYield += claimableYield;
        propertyYieldPool[_propertyId] -= claimableYield;
        
        wrxToken.safeTransfer(msg.sender, claimableYield);
        
        emit YieldClaimed(msg.sender, _propertyId, claimableYield);
    }
    
    /**
     * @dev Get claimable yield for an investor
     */
    function getClaimableYield(address _investor, uint256 _propertyId) 
        public 
        view 
        returns (uint256) 
    {
        Investment memory investment = investments[_investor][_propertyId];
        if (investment.shares == 0) return 0;
        
        Property memory property = properties[_propertyId];
        uint256 totalShares = property.totalShares - property.sharesAvailable;
        
        if (totalShares == 0) return 0;
        
        uint256 totalYield = propertyYieldPool[_propertyId] + investment.claimedYield;
        uint256 investorShare = (totalYield * investment.shares) / totalShares;
        
        return investorShare - investment.claimedYield;
    }
    
    /**
     * @dev Get user's properties
     */
    function getUserProperties(address _user) external view returns (uint256[] memory) {
        return userProperties[_user];
    }
    
    /**
     * @dev Get property investors
     */
    function getPropertyInvestors(uint256 _propertyId) external view returns (address[] memory) {
        return propertyInvestors[_propertyId];
    }
    
    /**
     * @dev Update property status
     */
    function updatePropertyStatus(uint256 _propertyId, bool _active) 
        external 
        onlyOwner 
    {
        properties[_propertyId].active = _active;
        emit PropertyStatusUpdated(_propertyId, _active);
    }
    
    /**
     * @dev Update platform fee
     */
    function updatePlatformFee(uint256 _newFee) external onlyOwner {
        require(_newFee <= 1000, "Fee too high"); // Max 10%
        platformFeePercentage = _newFee;
    }
    
    /**
     * @dev Update minimum investment amount
     */
    function updateMinInvestment(uint256 _newMin) external onlyOwner {
        minInvestmentAmount = _newMin;
    }
    
    /**
     * @dev Update fee collector
     */
    function updateFeeCollector(address _newCollector) external onlyOwner {
        require(_newCollector != address(0), "Invalid address");
        feeCollector = _newCollector;
    }
    
    /**
     * @dev Emergency withdrawal
     */
    function emergencyWithdraw(address _token, uint256 _amount) external onlyOwner {
        IERC20(_token).safeTransfer(owner(), _amount);
    }
    
    /**
     * @dev Pause the contract
     */
    function pause() external onlyOwner {
        _pause();
    }
    
    /**
     * @dev Unpause the contract
     */
    function unpause() external onlyOwner {
        _unpause();
    }
}
