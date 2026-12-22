pragma solidity 0.8.26;

// SPDX-License-Identifier: GPL-3.0

contract Faucet {
    // Account allowed to call restricted functions, set once at deployment
    address public immutable owner;

    // Total ether each address has contributed through deposit()
    mapping(address => uint256) public deposits;

    event Deposited(address indexed from, uint256 amount);

    error NotOwner(address caller);

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner(msg.sender);
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    // Fund the faucet and record who contributed
    function deposit() external payable {
        deposits[msg.sender] += msg.value;
        emit Deposited(msg.sender, msg.value);
    }

    // Let the owner empty the faucet
    function drain(address payable _to) external onlyOwner {
        _to.transfer(address(this).balance);
    }

    // Give out ether to anyone who asks
    function withdraw(uint256 _withdrawAmount, address payable _to) public {
        // Limit withdrawal amount
        require(_withdrawAmount <= 1000000000000);

        // Send the amount to the address that requested it
        _to.transfer(_withdrawAmount);
    }

    // Function to receive Ether. msg.data must be empty
    receive() external payable {}

    // Fallback function is called when msg.data is not empty
    fallback() external payable {}
}
