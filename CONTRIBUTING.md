# Contributing to WRX Smart Contracts

We welcome contributions to the WRX Platform smart contracts! This document provides guidelines for contributing to this project.

## 🚀 Getting Started

1. Fork the repository
2. Clone your fork locally
3. Install dependencies: `npm install`
4. Create a new branch for your feature/fix
5. Make your changes
6. Test your changes
7. Submit a pull request

## 📝 Development Guidelines

### Code Style

- Follow Solidity best practices
- Use clear, descriptive variable and function names
- Add comprehensive comments for complex logic
- Follow the existing code formatting conventions

### Testing

- Write comprehensive tests for new features
- Ensure all existing tests pass
- Aim for high test coverage
- Test edge cases and error conditions

### Security

- Follow security best practices
- Use OpenZeppelin contracts when possible
- Avoid known vulnerabilities
- Consider reentrancy attacks
- Implement proper access controls

## 🔧 Pull Request Process

1. **Update Documentation**: Update README.md and relevant documentation
2. **Add Tests**: Include tests for new functionality
3. **Update Changelog**: Add entry to CHANGELOG.md if applicable
4. **Code Review**: Wait for code review and address feedback
5. **Security Review**: Security-critical changes require additional review

## 🐛 Bug Reports

When filing bug reports, please include:

- Description of the issue
- Steps to reproduce
- Expected behavior
- Actual behavior
- Environment details (Solidity version, network, etc.)

## 💡 Feature Requests

For feature requests, please include:

- Clear description of the feature
- Use case and motivation
- Proposed implementation approach
- Potential impact on existing functionality

## 🛡️ Security Issues

**DO NOT** file public issues for security vulnerabilities. Instead:

1. Email security@wrx-platform.com
2. Include detailed description
3. Wait for acknowledgment before disclosure
4. We will coordinate responsible disclosure

## 📋 Coding Standards

### Solidity

```solidity
// Use explicit visibility
function myFunction() external pure returns (uint256) {
    // Implementation
}

// Use descriptive names
mapping(address => uint256) public userBalances;

// Document complex functions
/**
 * @dev Calculate user rewards based on staking duration
 * @param user Address of the user
 * @param duration Staking duration in seconds
 * @return rewards Calculated reward amount
 */
function calculateRewards(address user, uint256 duration) 
    external 
    view 
    returns (uint256 rewards) 
{
    // Implementation
}
```

### JavaScript/TypeScript

```javascript
// Use camelCase for variables and functions
const userBalance = await contract.balanceOf(userAddress);

// Use descriptive function names
async function deployContractWithParameters(params) {
    // Implementation
}

// Add JSDoc comments
/**
 * Deploy WRX token contract
 * @param {string} name Token name
 * @param {string} symbol Token symbol
 * @returns {Promise<Contract>} Deployed contract instance
 */
async function deployWRXToken(name, symbol) {
    // Implementation
}
```

## 🧪 Testing Guidelines

### Unit Tests

```javascript
describe("WRXToken", function () {
    it("should deploy with correct initial supply", async function () {
        const token = await deployToken();
        const supply = await token.totalSupply();
        expect(supply).to.equal(INITIAL_SUPPLY);
    });
    
    it("should fail when transferring more than balance", async function () {
        const token = await deployToken();
        await expect(
            token.transfer(addr1.address, INITIAL_SUPPLY + 1)
        ).to.be.revertedWith("ERC20: transfer amount exceeds balance");
    });
});
```

### Integration Tests

- Test contract interactions
- Test with realistic scenarios
- Test gas usage
- Test on fork of mainnet

## 📚 Documentation

- Update README.md for new features
- Add inline code comments
- Update API documentation
- Include usage examples

## 🏷️ Commit Messages

Use conventional commit format:

```
feat: add new staking mechanism
fix: resolve token transfer bug
docs: update README with deployment instructions
test: add unit tests for rewards calculation
refactor: optimize gas usage in mint function
```

## 📞 Communication

- Join our [Discord](https://discord.gg/wrx-platform)
- Follow [@WRXPlatform](https://twitter.com/WRXPlatform)
- Email: dev@wrx-platform.com

## 📄 License

By contributing to this project, you agree that your contributions will be licensed under the MIT License.

## 🙏 Recognition

Contributors will be recognized in:
- CONTRIBUTORS.md file
- Project documentation
- Release notes (for significant contributions)

Thank you for contributing to the WRX Platform! 🎉
