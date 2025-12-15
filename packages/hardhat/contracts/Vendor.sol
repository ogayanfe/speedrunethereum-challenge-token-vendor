pragma solidity ^0.8.20; //Do not change the solidity version as it negatively impacts submission grading
// SPDX-License-Identifier: MIT

import "@openzeppelin/contracts/access/Ownable.sol";
import "./YourToken.sol";

contract Vendor is Ownable
{
    event BuyTokens(address buyer, uint256 amountOfETH, uint256 amountOfTokens);

    YourToken public yourToken;
    uint256 public constant tokensPerEth = 100; 

    constructor(address tokenAddress) Ownable(msg.sender)
    {
        yourToken = YourToken(tokenAddress);
    }

    function buyTokens() public payable
    {
        uint256 amountToTransfer = msg.value * tokensPerEth;
        bool success = yourToken.transfer(msg.sender, amountToTransfer);
        if (!success) revert("Couldn't perform operation"); 
        emit BuyTokens(msg.sender, msg.value, amountToTransfer);
    }

    function sellTokens(uint256 _amount) public
    {
        yourToken.transferFrom(msg.sender, address(this), _amount); 
        uint256 amountOfEth = _amount  / tokensPerEth; 
        require(amountOfEth >= address(this).balance);
        (bool success, ) = payable(msg.sender).call{value: amountOfEth }(""); 
        require(success, 'TRANSACTION FAILED');
    }

    function withdraw() public onlyOwner
    {
        (bool success, ) = payable(msg.sender).call{value: address(this).balance}(""); 
        if (success) return; 
        revert('OPERATION FAILED'); 
    }

}
