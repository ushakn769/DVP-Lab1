// SPDX-License-Identifier: MIT
pragma solidity ^0.8.17;

contract SimpleVoting {
    address public owner;
    
    struct Proposal {
        string description;
        uint256 yesVotes;
        uint256 noVotes;
        uint256 deadline;
        bool executed;
    }
    
    mapping(uint256 => Proposal) public proposals;
    mapping(uint256 => mapping(address => bool)) public hasVoted;
    uint256 public proposalCount;
    
    event ProposalCreated(uint256 indexed proposalId, string description, uint256 deadline);
    event VoteCast(uint256 indexed proposalId, address voter, bool support);
    event ProposalExecuted(uint256 indexed proposalId, bool passed);
    
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner");
        _;
    }
    
    constructor() {
        owner = msg.sender;
    }
    
    function createProposal(string memory _description, uint256 _duration) external onlyOwner {
        uint256 deadline = block.timestamp + _duration;
        proposals[proposalCount] = Proposal({
            description: _description,
            yesVotes: 0,
            noVotes: 0,
            deadline: deadline,
            executed: false
        });
        
        emit ProposalCreated(proposalCount, _description, deadline);
        proposalCount++;
    }
    
    function vote(uint256 _proposalId, bool _support) external {
        require(_proposalId < proposalCount, "Invalid proposal");
        require(!hasVoted[_proposalId][msg.sender], "Already voted");
        require(block.timestamp <= proposals[_proposalId].deadline, "Voting ended");
        
        hasVoted[_proposalId][msg.sender] = true;
        
        if (_support) {
            proposals[_proposalId].yesVotes++;
        } else {
            proposals[_proposalId].noVotes++;
        }
        
        emit VoteCast(_proposalId, msg.sender, _support);
    }
    
    function executeProposal(uint256 _proposalId) external onlyOwner {
        require(_proposalId < proposalCount, "Invalid proposal");
        require(block.timestamp > proposals[_proposalId].deadline, "Voting still active");
        require(!proposals[_proposalId].executed, "Already executed");
        
        proposals[_proposalId].executed = true;
        bool passed = proposals[_proposalId].yesVotes > proposals[_proposalId].noVotes;
        
        emit ProposalExecuted(_proposalId, passed);
    }
    
    function getProposal(uint256 _proposalId) external view returns (
        string memory description,
        uint256 yesVotes,
        uint256 noVotes,
        uint256 deadline,
        bool executed
    ) {
        require(_proposalId < proposalCount, "Invalid proposal");
        Proposal memory proposal = proposals[_proposalId];
        return (proposal.description, proposal.yesVotes, proposal.noVotes, proposal.deadline, proposal.executed);
    }
}
