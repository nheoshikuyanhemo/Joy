# ꦢꦺꦴꦏꦸꦩꦺꦤ꧀ꦠꦱꦶ ꦠꦺꦴꦏꦼꦤ꧀ ꦗꦺꦴꦪꦺꦴ ꦧꦺꦴꦪꦺꦴ (JOY)

---

## ꦥꦔꦤ꧀ꦠꦼꦥ꧀

ꦗꦺꦴꦪꦺꦴ ꦧꦺꦴꦪꦺꦴ ꦠꦺꦴꦏꦼꦤ꧀ (JOY) ​ꦶ​ꦏꦸ ꦱꦮꦶꦗꦶꦤꦶꦁ ꦠꦺꦴꦏꦼꦤ꧀ ꦌꦂꦕ-꧒꧐ ꦱꦶ​ꦁ ꦢꦶ​ꦧꦔꦸꦤ꧀ ꦔꦁꦒꦺꦴ ꦱꦺꦴꦭꦶꦢꦶꦠꦶ (Solidity) ꦮꦺꦂꦱꦶ ꧐.꧘.꧒꧘ ꦏꦤ꧀ꦛꦶ ꦥ꦳ꦶꦠꦸꦂ ꦏꦺꦲꦩꦤ꧀ ꦱꦶ​ꦁ ꦠꦶ​ꦁꦒꦶ.

---

## ꦆꦤ꧀ꦥ꦳ꦺꦴꦂꦩꦱꦶ ꦠꦺꦴꦏꦼꦤ꧀

| ꦥꦿꦺꦴꦥꦼꦂꦠꦶ | ꦤꦶꦭꦻ |
|:---|:---|
| ꦗꦼꦤꦼꦁ ꦠꦺꦴꦏꦼꦤ꧀ | ꦗꦺꦴꦪꦺꦴ ꦧꦺꦴꦪꦺꦴ |
| ꦱꦶꦩ꧀ꦧꦺꦴꦭ꧀ | JOY |
| ꦢꦺꦱꦶꦩꦭ꧀ | ꧑꧘ |
| ꦱꦸꦥ꧀ꦭꦻ ꦲꦮꦭ꧀ | ꧑꧐꧐.꧐꧐꧐.꧐꧐꧐.꧐꧐꧐ JOY |
| ꦱꦸꦥ꧀ꦭꦻ ꦩꦏ꧀ꦱꦶꦩꦸꦩ꧀ | ꧑.꧐꧐꧐.꧐꧐꧐.꧐꧐꧐.꧐꧐꧐ JOY |
| ꦱ꧀ꦏꦺꦴꦂ ꦏꦺꦲꦩꦤ꧀ | ꧑꧐꧐/꧑꧐꧐ |

---

## ꦥ꦳ꦶꦠꦸꦂ

꧑. ꦌꦂꦕ-꧒꧐ ꦱ꧀ꦠꦤ꧀ꦢꦂ (transfer, approve, transferFrom)
꧒. ꦌꦆꦥ꦳-꧒꧖꧑꧒ ꦥꦼꦂꦩꦶꦠ꧀ (gasless approval)
꧓. ꦫꦺꦴꦁ ꦠꦠꦥ꧀ ꦏꦼꦥꦺꦴꦮꦺꦴꦁꦔꦤ꧀
꧔. ꦩꦸꦭ꧀ꦠꦶ-ꦱꦶꦒ꧀ ꦄꦢ꧀ꦩꦶꦤ꧀ (konfirmasi ganda)
꧕. ꦄ꦳ꦶꦂꦢꦿꦺꦴꦥ꧀ (proposal, konfirmasi, eksekusi)
꧖. ꦱꦶꦱ꧀ꦠꦼꦩ꧀ ꦫꦒ (꧐-꧑꧐%)
꧗. ꦧ꧀ꦭꦏ꧀ꦭꦶꦱ꧀ꦠ꧀
꧘. ꦥꦻꦴꦱ꧀ / ꦈꦤ꧀ꦥꦻꦴꦱ꧀
꧙. ꦫꦺꦱ꧀ꦏꦸ ꦠꦺꦴꦏꦼꦤ꧀ (whitelist)
꧑꧐. ꦫꦠꦺ ꦭꦶꦩꦶꦠꦶꦁ (꧑ ꦗꦩ꧀)

---

## ꦏꦺꦴꦤ꧀ꦱ꧀ꦠꦤ꧀ꦠ

```solidity
MAX_SUPPLY = 1_000_000_000_000 * 10**18
INITIAL_SUPPLY = 100_000_000_000 * 10**18
FEE_DENOMINATOR = 10000
MAX_FEE = 1000
MAX_AIRDROP_BATCH = 50
MAX_SIMPLE_AIRDROP_BATCH = 20
AIRDROP_COOLDOWN = 1 hours
MAX_ADMINS = 10
```

---

## ꦥ꦳ꦸꦁꦱꦶ

### ꦏꦼꦥꦺꦴꦮꦺꦴꦁꦔꦤ꧀

```solidity
transferOwnership(address newOwner) external onlyOwner
acceptOwnership() external
renounceOwnership() external onlyOwner
getPendingOwner() external view returns (address)
```

### ꦄꦢ꧀ꦩꦶꦤ꧀

```solidity
addAdmin(address admin) external onlyOwner
removeAdmin(address admin) external onlyOwner
setRequiredConfirmations(uint256 confirmations) external onlyOwner
getAdminList() external view returns (address[])
getAdminCount() external view returns (uint256)
```

### ꦄ꦳ꦶꦂꦢꦿꦺꦴꦥ꧀

```solidity
proposeAirdrop(address[] recipients, uint256[] amounts) external onlyAdmin returns (bytes32)
confirmAirdrop(bytes32 airdropId, address[] recipients, uint256[] amounts) external onlyAdmin
cancelAirdrop(bytes32 airdropId) external onlyAdmin
simpleAirdrop(address[] recipients, uint256[] amounts) external onlyAdmin
getAirdropProposal(bytes32 airdropId) external view returns (uint256, uint256, bool, uint256, address)
```

### ꦠꦿꦤ꧀ꦱꦥ꦳ꦼꦂ

```solidity
transfer(address to, uint256 amount) external returns (bool)
approve(address spender, uint256 amount) external returns (bool)
transferFrom(address from, address to, uint256 amount) external returns (bool)
```

### ꦫꦒ (Fee)

```solidity
setTransferFee(uint256 feePercent) external onlyAdmin
setFeeCollector(address newCollector) external onlyAdmin
setFeeExempted(address account, bool exempted) external onlyAdmin
```

### ꦩꦶꦤ꧀ꦠ꧀ ꦭꦤ꧀ ꦧꦸꦂꦤ꧀

```solidity
mint(address to, uint256 amount) external onlyOwner
burn(uint256 amount) external
burnFrom(address from, uint256 amount) external
```

### ꦏꦺꦲꦩꦤ꧀ ꦢꦫꦸꦫꦠ꧀

```solidity
pause() external onlyAdmin
unpause() external onlyAdmin
addBlacklist(address account) external onlyAdmin
removeBlacklist(address account) external onlyAdmin
```

### ꦫꦺꦱ꧀ꦏꦸ

```solidity
whitelistRescueToken(address token, bool isWhitelisted) external onlyAdmin
setRescueAnyToken(bool enabled) external onlyAdmin
rescueETH() external onlyAdmin
rescueTokens(address tokenAddress) external onlyAdmin
```

### ꦌꦆꦥ꦳-꧒꧖꧑꧒

```solidity
permit(address owner, address spender, uint256 value, uint256 deadline, uint8 v, bytes32 r, bytes32 s) external
nonces(address owner) external view returns (uint256)
DOMAIN_SEPARATOR() external view returns (bytes32)
totalSupply() external view returns (uint256)
```

---

## ꦌꦮꦺꦤ꧀ (Event)

```solidity
Transfer(address indexed from, address indexed to, uint256 value)
Approval(address indexed owner, address indexed spender, uint256 value)
OwnershipTransferStarted(address indexed previousOwner, address indexed newOwner)
OwnershipTransferred(address indexed previousOwner, address indexed newOwner)
AdminAdded(address indexed admin)
AdminRemoved(address indexed admin)
PendingTransaction(bytes32 indexed txHash, address indexed proposer, uint256 confirmationsNeeded)
TransactionExecuted(bytes32 indexed txHash)
TransactionCancelled(bytes32 indexed txHash)
Mint(address indexed to, uint256 value)
Burn(address indexed from, uint256 value)
Paused(address indexed account)
Unpaused(address indexed account)
Blacklisted(address indexed account)
Unblacklisted(address indexed account)
TransferFeeUpdated(uint256 oldFee, uint256 newFee)
FeeCollectorUpdated(address indexed oldCollector, address indexed newCollector)
AirdropProposed(bytes32 indexed airdropId, address indexed proposer, uint256 totalAmount, uint256 recipientsCount)
AirdropExecuted(bytes32 indexed airdropId, address indexed executor, uint256 totalAmount, uint256 recipientsCount)
AirdropCancelled(bytes32 indexed airdropId)
FeeExemptionUpdated(address indexed account, bool isExempted)
RescueToken(address indexed token, address indexed to, uint256 amount)
WhitelistRescueToken(address indexed token, bool isWhitelisted)
ConfirmationsRequiredUpdated(uint256 oldValue, uint256 newValue)
```

---

## ꦥꦿꦠꦤ꧀ꦢ ꦲꦏ꧀ꦱꦫ ꦗꦮ (Glosarium)

| ꦲꦏ꧀ꦱꦫ ꦗꦮ | ꦠꦼꦒꦼꦱ꧀ |
|:---|:---|
| ꦠꦺꦴꦏꦼꦤ꧀ | Token |
| ꦥꦶꦤꦶꦩ꧀ꦧꦶꦤ꧀ | Owner |
| ꦄꦢ꧀ꦩꦶꦤ꧀ | Admin |
| ꦱꦭ꧀ꦢꦺꦴ | Saldo |
| ꦫꦒ | Fee |
| ꦄ꦳ꦶꦂꦢꦿꦺꦴꦥ꧀ | Airdrop |
| ꦩꦶꦤ꧀ꦠ꧀ | Mint |
| ꦧꦸꦂꦤ꧀ | Burn |
| ꦥꦻꦴꦱ꧀ | Pause |
| ꦫꦺꦱ꧀ꦏꦸ | Rescue |
| ꦏꦺꦲꦩꦤ꧀ | Keamanan |

---

## ꦭꦶꦱꦺꦤ꧀ꦱꦶ

SPDX-License-Identifier: MIT

---

_ꦢꦶꦧꦸꦠ꧀ ꦏꦁꦒꦺꦴ ꦩꦱꦫꦏꦠ꧀ ꦧ꧀ꦭꦺꦴꦏ꧀ꦕꦲꦶꦤ꧀_
