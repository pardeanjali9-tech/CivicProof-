# CivicProof — Transparent civic issue reporting

CivicProof is a student blockchain prototype for submitting civic complaints and tracking their status through a public Ethereum smart contract.

## Features
- Responsive web interface for civic reports.
- MetaMask connection and Ethereum Sepolia network check.
- SHA-256 fingerprint of optional evidence image and report text.
- On-chain report submission and public report register.
- Role-based status updates: only approved authority wallets can change status.
- Owner can grant or revoke authority access.
- Local preview mode for testing without blockchain transactions.

## Run the frontend
1. Open this folder in VS Code.
2. Start `index.html` using the Live Server extension.
3. Local preview works without MetaMask. On-chain features require MetaMask and a deployed contract.

## Deploy to Sepolia
1. Open https://remix.ethereum.org/.
2. Create `CivicProof.sol` and paste `contracts/CivicProof.sol`.
3. Compile with Solidity 0.8.24 or a compatible 0.8.x compiler.
4. In Deploy & Run, select **Injected Provider - MetaMask** and switch MetaMask to Ethereum Sepolia (chain ID 11155111).
5. Deploy and confirm the transaction.
6. Copy the deployed contract address.
7. In `app.js`, replace `CONTRACT_ADDRESS` with the exact address from Remix. Save and refresh.

**Important:** this updated contract needs a new deployment. Do not assume a contract address from an earlier version is valid for this version.

## Authority workflow
- The deployer becomes the owner and first authority.
- From the owner wallet, call `setAuthority(reviewerAddress, true)` to authorize a reviewer.
- Call `setAuthority(reviewerAddress, false)` to revoke access.
- Any wallet can submit a report.
- Only an authorized wallet can move a report from Submitted → Under Review → Resolved.
- The frontend shows review controls only when the connected wallet has authority.

## Demo checklist
1. Submit a sample report in local preview mode.
2. Connect MetaMask on Sepolia.
3. Submit a test report on-chain and wait for confirmation.
4. Use the deployer/authorized wallet to advance the report status.
5. Explain that the contract enforces reviewer permissions.

## Privacy and limitations
- Blockchain data is public and effectively permanent. Never enter names, phone numbers, house numbers, identity documents, or sensitive personal information.
- The selected image is not uploaded by this frontend. It is hashed in the browser; only a fingerprint is stored on-chain.
- A hash helps compare file integrity; it does not prove an image is genuine or a repair occurred.
- The owner is a centralized administrator in this prototype. Production needs verified authority onboarding, stronger governance (such as multisig), moderation, accessibility, and legal/privacy review.
- Sepolia is a test network. Test ETH has no real-world value. Never share a recovery phrase or private key.
- This is an educational prototype, not an official municipal service.

## Troubleshooting
- **MetaMask not detected:** install the official extension, unlock it, and reload localhost.
- **Wrong network:** switch MetaMask to Ethereum Sepolia.
- **Contract address not configured:** paste the newly deployed address into `app.js`.
- **Review controls missing:** connect with the deployer wallet or an address authorized through `setAuthority`.
- **Transaction fails:** check network, contract address, authority permissions, and Sepolia test ETH.
- **Ethers.js unavailable:** check internet connectivity; it is loaded from a CDN.
