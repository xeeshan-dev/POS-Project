// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/**
 * @title MerchantRegistry
 * @dev Registry for managing merchant accounts
 */
contract MerchantRegistry {
    
    struct Merchant {
        address walletAddress;
        string businessName;
        string email;
        uint256 registrationDate;
        bool isActive;
        bool isVerified;
    }
    
    // Mapping from merchant address to Merchant details
    mapping(address => Merchant) public merchants;
    
    // Array of all merchant addresses
    address[] public merchantAddresses;
    
    // Admin address
    address public admin;
    
    // Events
    event MerchantRegistered(
        address indexed merchantAddress,
        string businessName,
        uint256 timestamp
    );
    
    event MerchantVerified(
        address indexed merchantAddress,
        uint256 timestamp
    );
    
    event MerchantDeactivated(
        address indexed merchantAddress,
        uint256 timestamp
    );
    
    // Modifiers
    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin can perform this action");
        _;
    }
    
    modifier onlyActiveMerchant() {
        require(
            merchants[msg.sender].isActive,
            "Merchant account is not active"
        );
        _;
    }
    
    constructor() {
        admin = msg.sender;
    }
    
    /**
     * @dev Register a new merchant
     * @param businessName Name of the business
     * @param email Email address
     */
    function registerMerchant(
        string memory businessName,
        string memory email
    ) external {
        require(
            merchants[msg.sender].walletAddress == address(0),
            "Merchant already registered"
        );
        require(bytes(businessName).length > 0, "Business name cannot be empty");
        require(bytes(email).length > 0, "Email cannot be empty");
        
        merchants[msg.sender] = Merchant({
            walletAddress: msg.sender,
            businessName: businessName,
            email: email,
            registrationDate: block.timestamp,
            isActive: true,
            isVerified: false
        });
        
        merchantAddresses.push(msg.sender);
        
        emit MerchantRegistered(msg.sender, businessName, block.timestamp);
    }
    
    /**
     * @dev Verify a merchant (admin only)
     * @param merchantAddress Address of the merchant to verify
     */
    function verifyMerchant(address merchantAddress) external onlyAdmin {
        require(
            merchants[merchantAddress].walletAddress != address(0),
            "Merchant not registered"
        );
        
        merchants[merchantAddress].isVerified = true;
        
        emit MerchantVerified(merchantAddress, block.timestamp);
    }
    
    /**
     * @dev Deactivate a merchant
     * @param merchantAddress Address of the merchant to deactivate
     */
    function deactivateMerchant(address merchantAddress) external onlyAdmin {
        require(
            merchants[merchantAddress].walletAddress != address(0),
            "Merchant not registered"
        );
        
        merchants[merchantAddress].isActive = false;
        
        emit MerchantDeactivated(merchantAddress, block.timestamp);
    }
    
    /**
     * @dev Get merchant details
     * @param merchantAddress Address of the merchant
     * @return Merchant details
     */
    function getMerchantDetails(address merchantAddress)
        external
        view
        returns (
            string memory businessName,
            string memory email,
            uint256 registrationDate,
            bool isActive,
            bool isVerified
        )
    {
        Merchant memory merchant = merchants[merchantAddress];
        return (
            merchant.businessName,
            merchant.email,
            merchant.registrationDate,
            merchant.isActive,
            merchant.isVerified
        );
    }
    
    /**
     * @dev Check if merchant is registered and active
     * @param merchantAddress Address to check
     * @return bool True if merchant is registered and active
     */
    function isMerchantActive(address merchantAddress)
        external
        view
        returns (bool)
    {
        return merchants[merchantAddress].isActive &&
               merchants[merchantAddress].walletAddress != address(0);
    }
    
    /**
     * @dev Get total number of merchants
     * @return uint256 Total merchant count
     */
    function getTotalMerchants() external view returns (uint256) {
        return merchantAddresses.length;
    }
    
    /**
     * @dev Transfer admin rights
     * @param newAdmin Address of the new admin
     */
    function transferAdmin(address newAdmin) external onlyAdmin {
        require(newAdmin != address(0), "Invalid admin address");
        admin = newAdmin;
    }
}
