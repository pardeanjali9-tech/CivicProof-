// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title CivicProof
/// @notice Public civic-issue register with owner-managed authority accounts.
/// @dev Report text is public and permanent on-chain. Never submit personal data.
contract CivicProof {
    enum Status { Submitted, UnderReview, Resolved }

    struct Report {
        uint256 id;
        address reporter;
        string category;
        string location;
        string description;
        bytes32 evidenceHash;
        Status status;
        uint256 createdAt;
    }

    address public immutable owner;
    uint256 public reportCount;
    mapping(address => bool) public isAuthority;
    mapping(uint256 => Report) public reports;

    event AuthorityUpdated(address indexed account, bool enabled);
    event ReportSubmitted(uint256 indexed reportId, address indexed reporter, string category, string location, bytes32 evidenceHash, uint256 createdAt);
    event StatusUpdated(uint256 indexed reportId, Status status, address indexed updatedBy);

    error EmptyField();
    error ReportNotFound();
    error NotOwner();
    error NotAuthority();
    error InvalidStatusTransition();

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    modifier onlyAuthority() {
        if (!isAuthority[msg.sender]) revert NotAuthority();
        _;
    }

    constructor() {
        owner = msg.sender;
        isAuthority[msg.sender] = true;
        emit AuthorityUpdated(msg.sender, true);
    }

    /// @notice Owner grants or revokes permission to review reports.
    function setAuthority(address account, bool enabled) external onlyOwner {
        if (account == address(0)) revert EmptyField();
        isAuthority[account] = enabled;
        emit AuthorityUpdated(account, enabled);
    }

    function submitReport(
        string calldata category,
        string calldata location,
        string calldata description,
        bytes32 evidenceHash
    ) external returns (uint256) {
        if (bytes(category).length == 0 || bytes(location).length == 0 || bytes(description).length == 0) {
            revert EmptyField();
        }

        uint256 id = ++reportCount;
        reports[id] = Report({
            id: id,
            reporter: msg.sender,
            category: category,
            location: location,
            description: description,
            evidenceHash: evidenceHash,
            status: Status.Submitted,
            createdAt: block.timestamp
        });

        emit ReportSubmitted(id, msg.sender, category, location, evidenceHash, block.timestamp);
        return id;
    }

    /// @notice Only an authorized reviewer can move a report one step forward.
    function updateStatus(uint256 reportId, uint8 newStatus) external onlyAuthority {
        if (reportId == 0 || reportId > reportCount) revert ReportNotFound();
        Report storage report = reports[reportId];

        if (
            newStatus > uint8(Status.Resolved) ||
            newStatus != uint8(report.status) + 1
        ) revert InvalidStatusTransition();

        report.status = Status(newStatus);
        emit StatusUpdated(reportId, report.status, msg.sender);
    }
}
