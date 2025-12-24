// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./CarbonCreditToken.sol";
import "./OffsetNFT.sol";

contract Registry {

    struct Project {
        string details;
        uint256 amount;
        address owner;
        bool approved;
    }

    uint256 public nextProjectId;
    mapping(uint256 => Project) public projects;

    CarbonCreditToken public token;
    OffsetNFT public nft;
    address public validator; 

    event ProjectSubmitted(uint256 indexed projectId, address indexed owner, uint256 amount, string details);
    event ProjectApproved(uint256 indexed projectId, address indexed approver, address indexed owner, uint256 amount);
    event CreditsRetired(address indexed who, uint256 amount, uint256 retirementNFTId);

    constructor(address _validator) {
        validator = _validator;
        token = new CarbonCreditToken(address(this));
        nft   = new OffsetNFT();
    }

    function setValidator(address _validator) external {
        require(msg.sender == validator, "Only validator"); 
        validator = _validator;
    }

    function submitProject(string memory details, uint256 amount)
        external
        returns (uint256)
    {
        uint256 pid = nextProjectId;

        projects[pid] = Project({
            details: details,
            amount: amount,
            owner: msg.sender,
            approved: false
        });

        nextProjectId++;
        emit ProjectSubmitted(pid, msg.sender, amount, details);
        return pid;
    }

    function approveProject(uint256 projectId) external {
        require(msg.sender == validator, "Registry: Not validator");

        Project storage p = projects[projectId];
        require(!p.approved, "Already approved");
        p.approved = true;
        token.mint(p.owner, p.amount);
        nft.mintNFT(p.owner);

        emit ProjectApproved(projectId, msg.sender, p.owner, p.amount);
    }

    function retireCredits(uint256 amount) external {
        require(amount > 0, "Amount>0");
        token.burnFrom(msg.sender, amount);
        uint256 id = nft.mintNFT(msg.sender);
        emit CreditsRetired(msg.sender, amount, id);
    }
}
