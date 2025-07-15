// SPDX-License-Identifier: GPL-3.0

pragma solidity >=0.8.2 <0.9.0;

contract VendingMachine{
    constructor(){
        owner = msg.sender;
    }

    struct Snacks{
        string name;
        uint price;
        uint quantity;
    }

    address private owner;
    Snacks private snack;
    string[] private snacks;
    string public   message;


    //mapping uses snack's name to get snack record
    mapping(string => Snacks) public  snack_record;

    modifier onlyOwner(address addr){
        require(owner == addr, "Only owner can access function");
        _;
    }
    
    //sets snacks into vending machine
    function set_snacks(string memory _name, uint256 _price, uint256 _quantity) onlyOwner(msg.sender) public {
        snack_record[_name] = Snacks(_name, _price, _quantity);
        snacks.push(_name);
    }

    //views snacks in machine
    function viewSnacks() public view returns(string[] memory) {
        return snacks;
    }

    //get latest snack from snack structure-not in use
    function getSnack() private  view returns(string memory, uint, uint) {
        return (snack.name, snack.price,snack.quantity);
    }

    //edit snack in vending machine
    function editSnack(string memory _name, uint _price, uint _quantity) onlyOwner(msg.sender)  external  {
        snack_record[_name].price = _price;
        snack_record[_name].quantity = _quantity;
    }

    //buys snack from a vending machine
    function buy_snack(string memory _name) external  {
        for (uint256 i; i < snacks.length ; i++) 
        {

            if(keccak256(abi.encodePacked(_name))==keccak256(abi.encodePacked(snacks[i]))) {
                if(snack_record[snacks[i]].quantity > 1){
                message = string(abi.encodePacked("Buy ", snacks[i]));
                snack_record[snacks[i]].quantity -= 1;
                }else{
                message = string(abi.encodePacked("we don't have ", snacks[i], " in stock "));
                }
            }else{
                message = string(abi.encodePacked("we don't have ", _name, " in stock "));
            }
               
        }  
    }

    //deletes snack from vending machine
    function deleteSnack(string memory _name) onlyOwner(msg.sender)  external  {
        delete snack_record[_name];
        for (uint256 i; i < snacks.length ; i++) 
        {
            if(keccak256(abi.encodePacked(_name))==keccak256(abi.encodePacked(snacks[i]))) {
                delete snacks[i];
                message = string(abi.encodePacked(_name, " removed "));
                break;
            }else {
                message = string(abi.encodePacked("we don't have ", _name, " in stock "));
            }
        }  
    }
}