// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/**
 * @title POSPayment
 * @dev Smart contract for processing POS cryptocurrency payments
 */
contract POSPayment {
    
    struct Payment {
        address merchant;
        address customer;
        uint256 amount;
        uint256 timestamp;
        string orderId;
        PaymentStatus status;
    }
    
    enum PaymentStatus {
        Pending,
        Completed,
        Refunded,
        Cancelled
    }
    
    // Mapping from order ID to Payment
    mapping(string => Payment) public payments;
    
    // Mapping from merchant address to their balance
    mapping(address => uint256) public merchantBalances;
    
    // Mapping from merchant address to total revenue
    mapping(address => uint256) public merchantRevenue;
    
    // Events
    event PaymentProcessed(
        string indexed orderId,
        address indexed merchant,
        address indexed customer,
        uint256 amount,
        uint256 timestamp
    );
    
    event PaymentRefunded(
        string indexed orderId,
        address indexed merchant,
        address indexed customer,
        uint256 amount
    );
    
    event FundsWithdrawn(
        address indexed merchant,
        uint256 amount
    );
    
    // Modifiers
    modifier onlyMerchant(string memory orderId) {
        require(
            payments[orderId].merchant == msg.sender,
            "Only merchant can perform this action"
        );
        _;
    }
    
    modifier paymentExists(string memory orderId) {
        require(
            payments[orderId].amount > 0,
            "Payment does not exist"
        );
        _;
    }
    
    /**
     * @dev Process a new payment
     * @param merchantAddress Address of the merchant receiving payment
     * @param orderId Unique order identifier
     */
    function processPayment(
        address merchantAddress,
        string memory orderId
    ) external payable {
        require(msg.value > 0, "Payment amount must be greater than 0");
        require(merchantAddress != address(0), "Invalid merchant address");
        require(bytes(orderId).length > 0, "Order ID cannot be empty");
        require(payments[orderId].amount == 0, "Order ID already exists");
        
        payments[orderId] = Payment({
            merchant: merchantAddress,
            customer: msg.sender,
            amount: msg.value,
            timestamp: block.timestamp,
            orderId: orderId,
            status: PaymentStatus.Completed
        });
        
        merchantBalances[merchantAddress] += msg.value;
        merchantRevenue[merchantAddress] += msg.value;
        
        emit PaymentProcessed(
            orderId,
            merchantAddress,
            msg.sender,
            msg.value,
            block.timestamp
        );
    }
    
    /**
     * @dev Refund a payment
     * @param orderId Order identifier to refund
     */
    function refundPayment(string memory orderId)
        external
        onlyMerchant(orderId)
        paymentExists(orderId)
    {
        Payment storage payment = payments[orderId];
        require(
            payment.status == PaymentStatus.Completed,
            "Payment cannot be refunded"
        );
        require(
            merchantBalances[msg.sender] >= payment.amount,
            "Insufficient merchant balance"
        );
        
        payment.status = PaymentStatus.Refunded;
        merchantBalances[msg.sender] -= payment.amount;
        
        payable(payment.customer).transfer(payment.amount);
        
        emit PaymentRefunded(
            orderId,
            msg.sender,
            payment.customer,
            payment.amount
        );
    }
    
    /**
     * @dev Withdraw funds from merchant balance
     * @param amount Amount to withdraw
     */
    function withdraw(uint256 amount) external {
        require(amount > 0, "Withdrawal amount must be greater than 0");
        require(
            merchantBalances[msg.sender] >= amount,
            "Insufficient balance"
        );
        
        merchantBalances[msg.sender] -= amount;
        payable(msg.sender).transfer(amount);
        
        emit FundsWithdrawn(msg.sender, amount);
    }
    
    /**
     * @dev Get payment details
     * @param orderId Order identifier
     * @return Payment details
     */
    function getPaymentDetails(string memory orderId)
        external
        view
        paymentExists(orderId)
        returns (
            address merchant,
            address customer,
            uint256 amount,
            uint256 timestamp,
            PaymentStatus status
        )
    {
        Payment memory payment = payments[orderId];
        return (
            payment.merchant,
            payment.customer,
            payment.amount,
            payment.timestamp,
            payment.status
        );
    }
    
    /**
     * @dev Verify if a payment exists and is completed
     * @param orderId Order identifier
     * @return bool True if payment exists and is completed
     */
    function verifyPayment(string memory orderId)
        external
        view
        returns (bool)
    {
        return payments[orderId].status == PaymentStatus.Completed;
    }
    
    /**
     * @dev Get merchant balance
     * @param merchantAddress Merchant address
     * @return uint256 Merchant balance
     */
    function getMerchantBalance(address merchantAddress)
        external
        view
        returns (uint256)
    {
        return merchantBalances[merchantAddress];
    }
    
    /**
     * @dev Get merchant total revenue
     * @param merchantAddress Merchant address
     * @return uint256 Total revenue
     */
    function getMerchantRevenue(address merchantAddress)
        external
        view
        returns (uint256)
    {
        return merchantRevenue[merchantAddress];
    }
    
    /**
     * @dev Cancel a pending payment (only by customer)
     * @param orderId Order identifier
     */
    function cancelPayment(string memory orderId)
        external
        paymentExists(orderId)
    {
        Payment storage payment = payments[orderId];
        require(
            payment.customer == msg.sender,
            "Only customer can cancel"
        );
        require(
            payment.status == PaymentStatus.Pending,
            "Can only cancel pending payments"
        );
        
        payment.status = PaymentStatus.Cancelled;
    }
}
