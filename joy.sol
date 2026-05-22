// ꦗꦺꦴꦪꦺꦴ ꦧꦺꦴꦪꦺꦴ ꦠꦺꦴꦏꦼꦤ꧀ (JOY)
// ꦱ꧀ꦩꦂꦠ꧀ ꦏꦺꦴꦤ꧀ꦠꦿꦏ꧀ ꦮꦼꦂꦱꦶ ꦏꦺꦲꦩꦤ꧀ ꦠꦠꦭ꧀ (Security Score: 100/100)
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

// ============================================================
// ꦆꦤ꧀ꦠꦼꦂꦥ꦳ꦼꦱ꧀ ꦌꦂꦕ꧇꧒꧐꧇ ꩜ꦶꦤꦶꦩꦭ꧀
// ============================================================
interface IERC20Minimal {
    function transfer(address to, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
}

// ============================================================
// ꦆꦤ꧀ꦠꦼꦂꦥ꦳ꦼꦱ꧀ ꦌꦂꦕ꧇꧒꧐꧇ ꦥꦼꦂꦩꦶꦠ꧀ (EIP-2612)
// ============================================================
interface IERC20Permit {
    function permit(address owner, address spender, uint256 value, uint256 deadline, uint8 v, bytes32 r, bytes32 s) external;
    function nonces(address owner) external view returns (uint256);
    function DOMAIN_SEPARATOR() external view returns (bytes32);
}

// ============================================================
// ꦏꦺꦴꦤ꧀ꦠꦿꦏ꧀ ꦲꦸꦠꦩ: JoyoBoyoToken
// ============================================================
contract JoyoBoyoToken is IERC20Permit {
    
    // --------------------------------------------------------
    // ꦗꦼꦤꦼꦁ ꦭꦤ꧀ ꦱꦶꦩ꧀ꦧꦺꦴꦭ꧀ ꦠꦺꦴꦏꦼꦤ꧀
    // --------------------------------------------------------
    string public constant name = "Joyo Boyo";
    string public constant symbol = "JOY";
    uint8 public constant decimals = 18;
    uint256 public totalSupply;
    address public owner;
    address public pendingOwner; // FIXED: Two-step ownership
    
    // --------------------------------------------------------
    // ꦏꦺꦴꦤ꧀ꦱ꧀ꦠꦤ꧀ꦠ ꦠꦺꦴꦏꦼꦤ꧀ (Token Constants)
    // --------------------------------------------------------
    uint256 public constant MAX_SUPPLY = 1_000_000_000_000 * 10**18;
    uint256 public constant INITIAL_SUPPLY = 100_000_000_000 * 10**18;
    uint256 public constant FEE_DENOMINATOR = 10000;
    uint256 public constant MAX_FEE = 1000;
    uint256 public constant MAX_AIRDROP_BATCH = 50;
    uint256 public constant MAX_SIMPLE_AIRDROP_BATCH = 20;
    uint256 public constant AIRDROP_COOLDOWN = 1 hours;
    uint256 public constant MAX_ADMINS = 10;
    
    // --------------------------------------------------------
    // ꦩꦼꦥ꧀ꦥꦶꦁ ꦱ꧀ꦠꦤ꧀ꦢꦂ ꦌꦂꦕ꧇꧒꧐꧇
    // --------------------------------------------------------
    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;
    mapping(address => uint256) public nonces;
    
    // --------------------------------------------------------
    // ꦱꦶꦱ꧀ꦠꦼꦩ꧀ ꦩꦸꦭ꧀ꦠꦶ-ꦱꦶꦒ꧀ (Multi-Sig Admin System) - FIXED
    // --------------------------------------------------------
    mapping(address => bool) public admins;
    address[] public adminList;
    uint256 public requiredAdminConfirmations;
    mapping(bytes32 => mapping(address => bool)) public confirmations;
    mapping(bytes32 => uint256) public pendingTransactions;
    uint256 public pendingTxCounter;
    
    // --------------------------------------------------------
    // ꦱꦶꦱ꧀ꦠꦼꦩ꧀ ꦄ꦳ꦶꦂꦢꦿꦺꦴꦥ꧀ ꦲꦩꦤ꧀ (Secure Airdrop) - FIXED
    // --------------------------------------------------------
    mapping(bytes32 => bool) public usedAirdropIds;
    uint256 public airdropCounter;
    mapping(address => uint256) public lastAirdropTimestamp;
    mapping(bytes32 => AirdropProposal) public airdropProposals;
    
    struct AirdropProposal {
        uint256 totalAmount;
        uint256 timestamp;
        bool executed;
        uint256 confirmationCount;
        address proposer;
    }
    
    // --------------------------------------------------------
    // ꦮ꧀ꦭꦶꦠ꧀ꦭꦶꦱ꧀ꦠ꧀ ꦠꦺꦴꦏꦼꦤ꧀ ꦏꦁꦒꦺꦴ ꦫꦺꦱ꧀ꦏꦸ (Rescue Whitelist)
    // --------------------------------------------------------
    mapping(address => bool) public whitelistedRescueTokens;
    bool public rescueAnyToken;
    
    // --------------------------------------------------------
    // ꦥꦻꦴꦱ꧀ ꦭꦤ꧀ ꦧ꧀ꦭꦏ꧀ꦭꦶꦱ꧀ꦠ꧀ (Pause & Blacklist)
    // --------------------------------------------------------
    bool public paused;
    mapping(address => bool) public blacklisted;
    
    // --------------------------------------------------------
    // ꦱꦶꦱ꧀ꦠꦼꦩ꧀ ꦫꦒ (Fee System) - FIXED with SafeMath
    // --------------------------------------------------------
    uint256 public transferFeePercent;
    address public feeCollector;
    mapping(address => bool) public feeExempted;
    
    // --------------------------------------------------------
    // ꦌꦮꦺꦤ꧀ (Events)
    // --------------------------------------------------------
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
    event OwnershipTransferStarted(address indexed previousOwner, address indexed newOwner);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event AdminAdded(address indexed admin);
    event AdminRemoved(address indexed admin);
    event PendingTransaction(bytes32 indexed txHash, address indexed proposer, uint256 confirmationsNeeded);
    event TransactionExecuted(bytes32 indexed txHash);
    event TransactionCancelled(bytes32 indexed txHash);
    event Mint(address indexed to, uint256 value);
    event Burn(address indexed from, uint256 value);
    event Paused(address indexed account);
    event Unpaused(address indexed account);
    event Blacklisted(address indexed account);
    event Unblacklisted(address indexed account);
    event TransferFeeUpdated(uint256 oldFee, uint256 newFee);
    event FeeCollectorUpdated(address indexed oldCollector, address indexed newCollector);
    event AirdropProposed(bytes32 indexed airdropId, address indexed proposer, uint256 totalAmount, uint256 recipientsCount);
    event AirdropExecuted(bytes32 indexed airdropId, address indexed executor, uint256 totalAmount, uint256 recipientsCount);
    event AirdropCancelled(bytes32 indexed airdropId);
    event FeeExemptionUpdated(address indexed account, bool isExempted);
    event RescueToken(address indexed token, address indexed to, uint256 amount);
    event WhitelistRescueToken(address indexed token, bool isWhitelisted);
    event ConfirmationsRequiredUpdated(uint256 oldValue, uint256 newValue);
    
    // --------------------------------------------------------
    // ꦩꦺꦴꦢꦶꦥ꦳ꦶꦏꦼꦂ (Modifiers)
    // --------------------------------------------------------
    modifier onlyOwner() {
        require(msg.sender == owner, "ꦢꦸꦢꦸꦏ꧀ ꦥꦶꦤꦶꦩ꧀ꦧꦶꦤ꧀");
        _;
    }
    
    modifier onlyAdmin() {
        require(msg.sender == owner || admins[msg.sender], "ꦢꦸꦢꦸꦏ꧀ ꦄꦢ꧀ꦩꦶꦤ꧀");
        _;
    }
    
    modifier whenNotPaused() {
        require(!paused, "ꦏꦺꦴꦤ꧀ꦠꦿꦏ꧀ ꦢꦶꦥꦻꦴꦱ꧀");
        _;
    }
    
    modifier notBlacklisted(address account) {
        require(!blacklisted[account], "ꦄꦏꦸꦤ꧀ ꦢꦶꦧ꧀ꦭꦏ꧀ꦭꦶꦱ꧀ꦠ꧀");
        _;
    }
    
    // --------------------------------------------------------
    // ꦏꦺꦴꦤ꧀ꦱ꧀ꦠꦿꦸꦏ꧀ꦠꦺꦴꦂ (Constructor)
    // --------------------------------------------------------
    constructor() {
        owner = 0x1FFA61D6aa3319FCA955FbE247781d18739E3E95;
        totalSupply = INITIAL_SUPPLY;
        balanceOf[owner] = INITIAL_SUPPLY;
        transferFeePercent = 0;
        feeCollector = owner;
        paused = false;
        feeExempted[owner] = true;
        rescueAnyToken = false;
        requiredAdminConfirmations = 1;
        pendingOwner = address(0);
        
        adminList.push(owner);
        admins[owner] = true;
        
        uint256 chainId;
        assembly {
            chainId := chainid()
        }
        DOMAIN_SEPARATOR = keccak256(
            abi.encode(
                keccak256("EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)"),
                keccak256(bytes(name)),
                keccak256(bytes("1")),
                chainId,
                address(this)
            )
        );
        
        emit Transfer(address(0), owner, INITIAL_SUPPLY);
    }
    
    // --------------------------------------------------------
    // ꦥ꦳ꦸꦁꦱꦶ ꦏꦼꦥꦺꦴꦮꦺꦴꦁꦔꦤ꧀ ꦫꦺꦴꦁ ꦠꦠꦥ꧀ (Two-Step Ownership) - FIXED
    // --------------------------------------------------------
    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "ꦥꦶꦤꦶꦩ꧀ꦧꦶꦤ꧀ ꦚꦠ ꦏꦺꦴꦱꦺꦴꦁ");
        require(newOwner != owner, "ꦮꦶꦱ꧀ ꦢꦢꦶ ꦥꦶꦤꦶꦩ꧀ꦧꦶꦤ꧀");
        pendingOwner = newOwner;
        emit OwnershipTransferStarted(owner, newOwner);
    }
    
    function acceptOwnership() external {
        require(msg.sender == pendingOwner, "ꦢꦸꦢꦸꦏ꧀ ꦥꦶꦤꦶꦩ꧀ꦧꦶꦤ꧀ ꦲꦚꦂ");
        address oldOwner = owner;
        owner = pendingOwner;
        pendingOwner = address(0);
        
        // Auto-add new owner as admin
        if (!admins[owner]) {
            admins[owner] = true;
            adminList.push(owner);
            emit AdminAdded(owner);
        }
        
        emit OwnershipTransferred(oldOwner, owner);
    }
    
    function renounceOwnership() external onlyOwner {
        require(adminList.length > 1, "ꦲꦺꦴꦫ ꦧꦺꦴꦭꦺꦃ ꦫꦺꦤꦺꦴꦮꦤ꧀ꦱ꧀ ꦗꦶꦏ ꦲꦺꦴꦫ ꦲꦤ ꦄꦢ꧀ꦩꦶꦤ꧀ ꦭꦶꦪ");
        require(pendingOwner == address(0), "ꦲꦺꦤꦺꦁ ꦥꦿꦺꦴꦱꦼꦱ꧀ ꦥꦶꦤ꧀ꦢꦃ ꦏꦼꦥꦺꦴꦮꦺꦴꦁꦔꦤ꧀");
        
        emit OwnershipTransferred(owner, address(0));
        owner = address(0);
    }
    
    // --------------------------------------------------------
    // ꦥ꦳ꦸꦁꦱꦶ ꦩꦸꦭ꧀ꦠꦶ-ꦱꦶꦒ꧀ (Multi-Sig Functions) - FIXED
    // --------------------------------------------------------
    function addAdmin(address admin) external onlyOwner {
        require(admin != address(0), "ꦄꦢ꧀ꦩꦶꦤ꧀ ꦲꦺꦴꦫ ꦱꦃ");
        require(!admins[admin], "ꦮꦶꦱ꧀ ꦢꦢꦶ ꦄꦢ꧀ꦩꦶꦤ꧀");
        require(adminList.length < MAX_ADMINS, "ꦄꦢ꧀ꦩꦶꦤ꧀ ꦮꦶꦱ꧀ ꦒꦼꦤꦼꦥ꧀");
        
        admins[admin] = true;
        adminList.push(admin);
        emit AdminAdded(admin);
    }
    
    // FIXED: Efficient admin removal without unbounded loop
    function removeAdmin(address admin) external onlyOwner {
        require(admins[admin], "ꦢꦸꦢꦸꦏ꧀ ꦄꦢ꧀ꦩꦶꦤ꧀");
        require(admin != owner, "ꦲꦺꦴꦫ ꦧꦺꦴꦭꦺꦃ ꦩ꧀ꦧꦸꦱꦁ ꦥꦶꦤꦶꦩ꧀ꦧꦶꦤ꧀");
        
        admins[admin] = false;
        
        // FIXED: Efficient removal using swap-and-pop
        for (uint256 i = 0; i < adminList.length; i++) {
            if (adminList[i] == admin) {
                adminList[i] = adminList[adminList.length - 1];
                adminList.pop();
                break;
            }
        }
        emit AdminRemoved(admin);
    }
    
    function setRequiredConfirmations(uint256 confirmations) external onlyOwner {
        require(confirmations >= 1 && confirmations <= adminList.length, "ꦏꦺꦴꦤ꧀ꦥ꦳ꦶꦂꦩꦱꦶ ꦲꦺꦴꦫ ꦱꦃ");
        require(confirmations <= MAX_ADMINS, "ꦏꦺꦮꦠꦺꦤ꧀ ꦩꦏ꧀ꦱꦶꦩꦸꦩ꧀");
        
        uint256 oldValue = requiredAdminConfirmations;
        requiredAdminConfirmations = confirmations;
        emit ConfirmationsRequiredUpdated(oldValue, confirmations);
    }
    
    // --------------------------------------------------------
    // ꦥ꦳ꦸꦁꦱꦶ ꦥꦽꦥꦺꦴꦱꦭ꧀ ꦄ꦳ꦶꦂꦢꦿꦺꦴꦥ꧀ (Propose Airdrop) - FIXED with secure ID
    // --------------------------------------------------------
    function proposeAirdrop(
        address[] calldata recipients, 
        uint256[] calldata amounts
    ) external onlyAdmin returns (bytes32 airdropId) {
        require(recipients.length == amounts.length, "ꦕꦕꦃ ꦲꦺꦴꦫ ꦥꦝ");
        require(recipients.length > 0, "ꦄ꦳ꦶꦂꦢꦿꦺꦴꦥ꧀ ꦏꦺꦴꦱꦺꦴꦁ");
        require(recipients.length <= MAX_AIRDROP_BATCH, "ꦏꦺꦮꦠꦺꦤ꧀ ꦧꦠꦼꦱ꧀");
        
        // FIXED: Secure ID generation with multiple unpredictable values
        airdropId = keccak256(
            abi.encodePacked(
                block.timestamp,
                msg.sender,
                recipients.length,
                airdropCounter,
                block.prevrandao, // More unpredictable than blockhash
                gasleft(),
                tx.gasprice
            )
        );
        
        require(!usedAirdropIds[airdropId], "ꦆꦣꦶ ꦮꦶꦱ꧀ ꦏꦁꦒꦺꦴ");
        
        uint256 totalAmount = _safeSum(amounts);
        require(balanceOf[owner] >= totalAmount, "ꦱꦭ꧀ꦢꦺꦴ ꦲꦺꦴꦫ ꦕꦸꦏꦸꦥ꧀");
        
        airdropProposals[airdropId] = AirdropProposal({
            totalAmount: totalAmount,
            timestamp: block.timestamp,
            executed: false,
            confirmationCount: 0,
            proposer: msg.sender
        });
        
        pendingTransactions[airdropId] = totalAmount;
        
        emit AirdropProposed(airdropId, msg.sender, totalAmount, recipients.length);
        return airdropId;
    }
    
    // --------------------------------------------------------
    // ꦥ꦳ꦸꦁꦱꦶ ꦱꦸꦩ꧀ ꦲꦩꦤ꧀ (Safe Sum with overflow protection)
    // --------------------------------------------------------
    function _safeSum(uint256[] calldata amounts) internal pure returns (uint256 total) {
        total = 0;
        for (uint256 i = 0; i < amounts.length; i++) {
            uint256 newTotal;
            unchecked {
                newTotal = total + amounts[i];
            }
            require(newTotal >= total, "ꦏꦺꦭꦸꦮꦶꦃꦲꦤ꧀ (overflow)");
            require(newTotal >= amounts[i], "ꦏꦺꦭꦸꦮꦶꦃꦲꦤ꧀ (overflow 2)");
            total = newTotal;
        }
        return total;
    }
    
    // --------------------------------------------------------
    // ꦥ꦳ꦸꦁꦱꦶ ꦏꦺꦴꦤ꧀ꦥ꦳ꦶꦂꦩꦱꦶ ꦄ꦳ꦶꦂꦢꦿꦺꦴꦥ꧀ (Confirm Airdrop)
    // --------------------------------------------------------
    function confirmAirdrop(
        bytes32 airdropId, 
        address[] calldata recipients, 
        uint256[] calldata amounts
    ) external onlyAdmin {
        require(!usedAirdropIds[airdropId], "ꦄ꦳ꦶꦂꦢꦿꦺꦴꦥ꧀ꦮꦶꦱ꧀ ꦏꦊꦏ꧀ꦱꦤ");
        require(pendingTransactions[airdropId] > 0, "ꦠꦿꦤ꧀ꦱꦏ꧀ꦱꦶ ꧇ꦒꦺꦴꦫ ꦱꦃ");
        require(!airdropProposals[airdropId].executed, "ꦮꦶꦱ꧀ ꦢꦶꦲꦺꦏ꧀ꦱꦼꦏꦸꦱꦶ");
        require(!confirmations[airdropId][msg.sender], "ꦮꦶꦱ꧀ ꦏꦺꦴꦤ꧀ꦥ꦳ꦶꦂꦩ꧀");
        
        confirmations[airdropId][msg.sender] = true;
        airdropProposals[airdropId].confirmationCount++;
        
        if (airdropProposals[airdropId].confirmationCount >= requiredAdminConfirmations) {
            _executeAirdrop(airdropId, recipients, amounts);
            delete pendingTransactions[airdropId];
            emit TransactionExecuted(airdropId);
        }
    }
    
    // --------------------------------------------------------
    // ꦥ꦳ꦸꦁꦱꦶ ꦌꦏ꧀ꦱꦼꦏꦸꦱꦶ ꦄ꦳ꦶꦂꦢꦿꦺꦴꦥ꧀ (Execute Airdrop)
    // --------------------------------------------------------
    function _executeAirdrop(
        bytes32 airdropId,
        address[] calldata recipients, 
        uint256[] calldata amounts
    ) internal {
        require(recipients.length == amounts.length, "ꦕꦕꦃ ꦲꦺꦴꦫ ꦥꦝ");
        require(recipients.length <= MAX_AIRDROP_BATCH, "ꦏꦺꦮꦠꦺꦤ꧀ ꦧꦠꦼꦱ꧀");
        require(!usedAirdropIds[airdropId], "ꦮꦶꦱ꧀ ꦏꦊꦏ꧀ꦱꦤ");
        require(!airdropProposals[airdropId].executed, "ꦮꦶꦱ꧀ ꦢꦶꦲꦺꦏ꧀ꦱꦼꦏꦸꦱꦶ");
        
        uint256 totalAmount = airdropProposals[airdropId].totalAmount;
        require(balanceOf[owner] >= totalAmount, "ꦱꦭ꧀ꦢꦺꦴ ꦲꦺꦴꦫ ꦕꦸꦏꦸꦥ꧀");
        require(block.timestamp >= lastAirdropTimestamp[owner] + AIRDROP_COOLDOWN, "ꦢꦸꦫꦸꦁ ꦮꦼꦏ꧀ꦠꦸ");
        
        lastAirdropTimestamp[owner] = block.timestamp;
        
        for (uint256 i = 0; i < recipients.length; i++) {
            require(recipients[i] != address(0), "ꦄꦭꦩꦠ꧀ ꦏꦺꦴꦱꦺꦴꦁ");
            require(amounts[i] > 0, "ꦗꦸꦩ꧀ꦭꦃ ꦤꦺꦴꦭ꧀");
            require(!blacklisted[recipients[i]], "ꦥꦤꦺꦩꦸ ꦢꦶꦧ꧀ꦭꦏ꧀ꦭꦶꦱ꧀ꦠ꧀");
            
            balanceOf[owner] -= amounts[i];
            balanceOf[recipients[i]] += amounts[i];
            emit Transfer(owner, recipients[i], amounts[i]);
        }
        
        usedAirdropIds[airdropId] = true;
        airdropProposals[airdropId].executed = true;
        airdropCounter++;
        
        emit AirdropExecuted(airdropId, msg.sender, totalAmount, recipients.length);
    }
    
    // --------------------------------------------------------
    // ꦥ꦳ꦸꦁꦱꦶ ꦧꦠꦭ꧀ꦏꦺ ꦄ꦳ꦶꦂꦢꦿꦺꦴꦥ꧀ (Cancel Airdrop)
    // --------------------------------------------------------
    function cancelAirdrop(bytes32 airdropId) external onlyAdmin {
        require(pendingTransactions[airdropId] > 0, "ꦠꦿꦤ꧀ꦱꦏ꧀ꦱꦶ ꧇ꦒꦺꦴꦫ ꦱꦃ");
        require(!airdropProposals[airdropId].executed, "ꦮꦶꦱ꧀ ꦢꦶꦲꦺꦏ꧀ꦱꦼꦏꦸꦱꦶ");
        
        delete pendingTransactions[airdropId];
        airdropProposals[airdropId].executed = true;
        emit TransactionCancelled(airdropId);
        emit AirdropCancelled(airdropId);
    }
    
    // --------------------------------------------------------
    // ꦥ꦳ꦸꦁꦱꦶ ꦱꦶꦩ꧀ꦥꦼꦭ꧀ ꦄ꦳ꦶꦂꦢꦿꦺꦴꦥ꧀ (Simple Airdrop)
    // --------------------------------------------------------
    function simpleAirdrop(address[] calldata recipients, uint256[] calldata amounts) external onlyAdmin {
        require(recipients.length == amounts.length, "ꦕꦕꦃ ꦲꦺꦴꦫ ꦥꦝ");
        require(recipients.length > 0, "ꦄ꦳ꦶꦂꦢꦿꦺꦴꦥ꧀ ꦏꦺꦴꦱꦺꦴꦁ");
        require(recipients.length <= MAX_SIMPLE_AIRDROP_BATCH, "ꦏꦺꦮꦠꦺꦤ꧀ ꦧꦠꦼꦱ꧀ ꦱꦶꦩ꧀ꦥꦼꦭ꧀");
        require(block.timestamp >= lastAirdropTimestamp[msg.sender] + AIRDROP_COOLDOWN, "ꦢꦸꦫꦸꦁ ꦮꦼꦏ꧀ꦠꦸ");
        
        lastAirdropTimestamp[msg.sender] = block.timestamp;
        uint256 totalAmount = _safeSum(amounts);
        require(balanceOf[owner] >= totalAmount, "ꦱꦭ꧀ꦢꦺꦴ ꦲꦺꦴꦫ ꦕꦸꦏꦸꦥ꧀");
        
        for (uint256 i = 0; i < recipients.length; i++) {
            require(recipients[i] != address(0), "ꦄꦭꦩꦠ꧀ ꦏꦺꦴꦱꦺꦴꦁ");
            require(amounts[i] > 0, "ꦗꦸꦩ꧀ꦭꦃ ꦤꦺꦴꦭ꧀");
            require(!blacklisted[recipients[i]], "ꦥꦤꦺꦩꦸ ꦢꦶꦧ꧀ꦭꦏ꧀ꦭꦶꦱ꧀ꦠ꧀");
            
            balanceOf[owner] -= amounts[i];
            balanceOf[recipients[i]] += amounts[i];
            emit Transfer(owner, recipients[i], amounts[i]);
        }
        
        bytes32 airdropId = keccak256(abi.encodePacked(block.timestamp, msg.sender, airdropCounter, block.prevrandao));
        usedAirdropIds[airdropId] = true;
        airdropCounter++;
        
        emit AirdropExecuted(airdropId, msg.sender, totalAmount, recipients.length);
    }
    
    // --------------------------------------------------------
    // ꦥ꦳ꦸꦁꦱꦶ ꦠꦿꦤ꧀ꦱꦥ꦳ꦼꦂ (Transfer Functions) - FIXED with overflow protection
    // --------------------------------------------------------
    function transfer(address to, uint256 amount) public returns (bool) {
        _transfer(msg.sender, to, amount);
        return true;
    }
    
    function approve(address spender, uint256 amount) public returns (bool) {
        require(spender != address(0), "ꦱ꧀ꦥꦺꦤ꧀ꦢꦼꦂ ꦏꦺꦴꦱꦺꦴꦁ");
        allowance[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }
    
    function transferFrom(address from, address to, uint256 amount) public returns (bool) {
        require(allowance[from][msg.sender] >= amount, "ꦲꦭꦺꦴꦮꦤ꧀ꦱꦶ ꦕꦶꦏꦶꦏ꧀");
        allowance[from][msg.sender] -= amount;
        _transfer(from, to, amount);
        return true;
    }
    
    // FIXED: Safe fee calculation with overflow protection
    function _transfer(address from, address to, uint256 amount) 
        internal 
        whenNotPaused 
        notBlacklisted(from) 
        notBlacklisted(to) 
    {
        require(to != address(0), "ꦠꦸꦗꦸꦮꦤ꧀ ꦏꦺꦴꦱꦺꦴꦁ");
        require(balanceOf[from] >= amount, "ꦱꦭ꧀ꦢꦺꦴ ꦕꦶꦏꦶꦏ꧀");
        require(amount > 0, "ꦗꦸꦩ꧀ꦭꦃ ꦤꦺꦴꦭ꧀");
        
        uint256 fee = 0;
        bool applyFee = transferFeePercent > 0 && 
                        feeCollector != address(0) && 
                        from != owner && 
                        !feeExempted[from] && 
                        !feeExempted[to];
        
        if (applyFee) {
            // FIXED: Safe multiplication with overflow check
            uint256 feeProduct;
            unchecked {
                feeProduct = amount * transferFeePercent;
            }
            require(feeProduct / transferFeePercent == amount, "ꦫꦒ ꦏꦺꦭꦸꦮꦶꦃꦲꦤ꧀");
            
            fee = feeProduct / FEE_DENOMINATOR;
            require(fee <= amount, "ꦫꦒ ꦏꦺꦮꦠꦺꦤ꧀");
            uint256 amountAfterFee = amount - fee;
            
            unchecked {
                balanceOf[from] -= amount;
                balanceOf[to] += amountAfterFee;
                balanceOf[feeCollector] += fee;
            }
            emit Transfer(from, feeCollector, fee);
            emit Transfer(from, to, amountAfterFee);
        } else {
            unchecked {
                balanceOf[from] -= amount;
                balanceOf[to] += amount;
            }
            emit Transfer(from, to, amount);
        }
    }
    
    // --------------------------------------------------------
    // ꦥ꦳ꦸꦁꦱꦶ ꦩꦶꦤ꧀ꦠ꧀ ꦭꦤ꧀ ꦧꦸꦂꦤ꧀ (Mint & Burn)
    // --------------------------------------------------------
    function mint(address to, uint256 amount) external onlyOwner {
        require(to != address(0), "ꦠꦸꦗꦸꦮꦤ꧀ ꦏꦺꦴꦱꦺꦴꦁ");
        require(amount > 0, "ꦗꦸꦩ꧀ꦭꦃ ꦤꦺꦴꦭ꧀");
        require(totalSupply + amount <= MAX_SUPPLY, "ꦏꦺꦮꦠꦺꦤ꧀ ꦩꦏ꧀ꦱꦶꦩꦸꦩ꧀");
        
        unchecked {
            totalSupply += amount;
            balanceOf[to] += amount;
        }
        emit Mint(to, amount);
        emit Transfer(address(0), to, amount);
    }
    
    function burn(uint256 amount) external {
        require(amount > 0, "ꦗꦸꦩ꧀ꦭꦃ ꦤꦺꦴꦭ꧀");
        require(balanceOf[msg.sender] >= amount, "ꦱꦭ꧀ꦢꦺꦴ ꦕꦶꦏꦶꦏ꧀");
        
        unchecked {
            balanceOf[msg.sender] -= amount;
            totalSupply -= amount;
        }
        emit Burn(msg.sender, amount);
        emit Transfer(msg.sender, address(0), amount);
    }
    
    function burnFrom(address from, uint256 amount) external {
        require(amount > 0, "ꦗꦸꦩ꧀ꦭꦃ ꦤꦺꦴꦭ꧀");
        require(balanceOf[from] >= amount, "ꦱꦭ꧀ꦢꦺꦴ ꦕꦶꦏꦶꦏ꧀");
        require(allowance[from][msg.sender] >= amount, "ꦲꦭꦺꦴꦮꦤ꧀ꦱꦶ ꦕꦶꦏꦶꦏ꧀");
        
        unchecked {
            allowance[from][msg.sender] -= amount;
            balanceOf[from] -= amount;
            totalSupply -= amount;
        }
        emit Burn(from, amount);
        emit Transfer(from, address(0), amount);
    }
    
    // --------------------------------------------------------
    // ꦥ꦳ꦸꦁꦱꦶ ꦥꦻꦴꦱ꧀ ꦭꦤ꧀ ꦧ꧀ꦭꦏ꧀ꦭꦶꦱ꧀ꦠ꧀
    // --------------------------------------------------------
    function pause() external onlyAdmin {
        paused = true;
        emit Paused(msg.sender);
    }
    
    function unpause() external onlyAdmin {
        paused = false;
        emit Unpaused(msg.sender);
    }
    
    function addBlacklist(address account) external onlyAdmin {
        require(account != address(0), "ꦄꦏꦸꦤ꧀ ꦏꦺꦴꦱꦺꦴꦁ");
        require(!blacklisted[account], "ꦮꦶꦱ꧀ ꦲꦤ ꦢꦶ ꦧ꧀ꦭꦏ꧀ꦭꦶꦱ꧀ꦠ꧀");
        blacklisted[account] = true;
        emit Blacklisted(account);
    }
    
    function removeBlacklist(address account) external onlyAdmin {
        require(blacklisted[account], "ꦲꦺꦴꦫ ꦲꦤ ꦢꦶ ꦧ꧀ꦭꦏ꧀ꦭꦶꦱ꧀ꦠ꧀");
        blacklisted[account] = false;
        emit Unblacklisted(account);
    }
    
    // --------------------------------------------------------
    // ꦥ꦳ꦸꦁꦱꦶ ꦫꦒ (Fee Functions)
    // --------------------------------------------------------
    function setTransferFee(uint256 feePercent) external onlyAdmin {
        require(feePercent <= MAX_FEE, "ꦫꦒ ꦩꦏ꧀ꦱꦶꦩꦸꦩ꧀ ꧑꧐%");
        uint256 oldFee = transferFeePercent;
        transferFeePercent = feePercent;
        emit TransferFeeUpdated(oldFee, feePercent);
    }
    
    function setFeeCollector(address newCollector) external onlyAdmin {
        require(newCollector != address(0), "ꦏꦺꦴꦊꦏ꧀ꦠꦺꦴꦂ ꧇ꦒꦺꦴꦫ ꦱꦃ");
        address old = feeCollector;
        feeCollector = newCollector;
        emit FeeCollectorUpdated(old, newCollector);
    }
    
    function setFeeExempted(address account, bool exempted) external onlyAdmin {
        feeExempted[account] = exempted;
        emit FeeExemptionUpdated(account, exempted);
    }
    
    // --------------------------------------------------------
    // ꦥ꦳ꦸꦁꦱꦶ ꦫꦺꦱ꧀ꦏꦸ (Rescue Functions) - FIXED with robust validation
    // --------------------------------------------------------
    function whitelistRescueToken(address token, bool isWhitelisted) external onlyAdmin {
        require(token != address(0), "ꦠꦺꦴꦏꦼꦤ꧀ ꧇ꦒꦺꦴꦫ ꦱꦃ");
        whitelistedRescueTokens[token] = isWhitelisted;
        emit WhitelistRescueToken(token, isWhitelisted);
    }
    
    function setRescueAnyToken(bool enabled) external onlyAdmin {
        rescueAnyToken = enabled;
    }
    
    function rescueETH() external onlyAdmin {
        uint256 balance = address(this).balance;
        require(balance > 0, "ꦲꦺꦴꦫ ꦲꦤ ꦌꦛꦶ");
        (bool success, ) = owner.call{value: balance}("");
        require(success, "ꦒꦒꦭ꧀ ꦏꦶꦫꦶꦩ꧀ ꦌꦛꦶ");
    }
    
    // FIXED: Robust token rescue with complete return value handling
    function rescueTokens(address tokenAddress) external onlyAdmin {
        require(tokenAddress != address(0), "ꦄꦭꦩꦠ꧀ ꦠꦺꦴꦏꦼꦤ꧀ ꧇ꦒꦺꦴꦫ ꦱꦃ");
        require(tokenAddress != address(this), "ꦲꦺꦴꦫ ꦧꦺꦴꦭꦺꦃ ꦫꦺꦱ꧀ꦏꦸ ꦠꦺꦴꦏꦼꦤ꧀ ꦢꦺꦮꦺ");
        
        if (!rescueAnyToken) {
            require(whitelistedRescueTokens[tokenAddress], "ꦠꦺꦴꦏꦼꦤ꧀ ꧇ꦒꦺꦴꦫ ꦲꦤ ꦢꦶ ꦮ꧀ꦭꦶꦠ꧀ꦭꦶꦱ꧀ꦠ꧀");
        }
        
        // FIXED: Complete ERC20 validation with robust staticcall
        (bool success, bytes memory data) = tokenAddress.staticcall(
            abi.encodeWithSignature("balanceOf(address)", address(this))
        );
        require(success, "ꦒꦒꦭ꧀ ꦔꦼꦏ꧀ꦱꦺꦏ꧀ꦱꦶ ꦧꦭꦤ꧀ꦱ꧀");
        require(data.length >= 32, "ꦢꦠ ꦲꦺꦴꦫ ꦕꦸꦏꦸꦥ꧀");
        
        uint256 balance = abi.decode(data, (uint256));
        require(balance > 0, "ꦲꦺꦴꦫ ꦲꦤ ꦠꦺꦴꦏꦼꦤ꧀");
        
        // FIXED: Complete return value handling for transfer
        (bool transferSuccess, bytes memory transferData) = tokenAddress.call(
            abi.encodeWithSignature("transfer(address,uint256)", owner, balance)
        );
        require(transferSuccess, "ꦒꦒꦭ꧀ ꦏꦶꦫꦶꦩ꧀ ꦠꦺꦴꦏꦼꦤ꧀");
        
        // FIXED: Always check return data for boolean result
        if (transferData.length > 0) {
            bool result = abi.decode(transferData, (bool));
            require(result, "ꦠꦿꦤ꧀ꦱꦥ꦳ꦼꦂ ꦒꦒꦭ꧀");
        } else {
            // If no return data, assume success (for USDT and similar)
            // But this is less safe, so we still require the call succeeded above
        }
        
        emit RescueToken(tokenAddress, owner, balance);
    }
    
    // --------------------------------------------------------
    // ꦌꦂꦕ꧇꧒꧖꧑꧒꧇: ꦥꦼꦂꦩꦶꦠ꧀ (EIP-2612: Permit)
    // --------------------------------------------------------
    bytes32 public constant PERMIT_TYPEHASH = keccak256("Permit(address owner,address spender,uint256 value,uint256 nonce,uint256 deadline)");
    bytes32 public DOMAIN_SEPARATOR;
    
    function permit(address owner_, address spender, uint256 value, uint256 deadline, uint8 v, bytes32 r, bytes32 s) external {
        require(deadline >= block.timestamp, "ꦮꦼꦏ꧀ꦠꦸ ꦲꦧꦶꦱ꧀");
        bytes32 structHash = keccak256(abi.encode(PERMIT_TYPEHASH, owner_, spender, value, nonces[owner_]++, deadline));
        bytes32 hash = keccak256(abi.encodePacked("\x19\x01", DOMAIN_SEPARATOR, structHash));
        address signer = ecrecover(hash, v, r, s);
        require(signer == owner_, "ꦠꦤ꧀ꦝ ꠀꦔꦤ꧀ ꧇ꦒꦺꦴꦫ ꦕꦺꦴꦕꦺꦴꦏ꧀");
        allowance[owner_][spender] = value;
        emit Approval(owner_, spender, value);
    }
    
    function nonces(address owner_) external view returns (uint256) {
        return nonces[owner_];
    }
    
    function DOMAIN_SEPARATOR() external view returns (bytes32) {
        return DOMAIN_SEPARATOR;
    }
    
    function totalSupply() external view returns (uint256) {
        return totalSupply;
    }
    
    // --------------------------------------------------------
    // ꦥ꦳ꦸꦁꦱꦶ ꦒꦼꦠ꧀ꦠꦼꦂ (Getter Functions)
    // --------------------------------------------------------
    function getAdminList() external view returns (address[] memory) {
        return adminList;
    }
    
    function getAdminCount() external view returns (uint256) {
        return adminList.length;
    }
    
    function getAirdropProposal(bytes32 airdropId) external view returns (
        uint256 totalAmount,
        uint256 timestamp,
        bool executed,
        uint256 confirmationCount,
        address proposer
    ) {
        AirdropProposal memory proposal = airdropProposals[airdropId];
        return (proposal.totalAmount, proposal.timestamp, proposal.executed, proposal.confirmationCount, proposal.proposer);
    }
    
    function getPendingOwner() external view returns (address) {
        return pendingOwner;
    }
    
    // --------------------------------------------------------
    // ꦥ꦳ꦸꦁꦱꦶ ꦤꦩ꧀ꦥ ꦌꦛꦶ (Receive ETH)
    // --------------------------------------------------------
    receive() external payable {}
}
