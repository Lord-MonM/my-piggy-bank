// SPDX-License-Identifier: GPL-3.0

pragma solidity >=0.8.2 <0.9.0;

contract MyPiggyBank{
    constructor(){
        owner = msg.sender;

    }

    struct Account{
        string name;
        string password;
        uint pin;
        uint balance;
        uint lockoutdays;
    }

    address private owner;
    Account private account;



    //mapping uses snack's name to get snack record
    mapping(string => Account) public  account_details;

    modifier onlyOwner(address addr){
        require(owner == addr, "Only owner can access function");
        _;
    }

    modifier lockOutCheck(uint daysAfter){
       uint256 start = block.timestamp;    
        require(block.timestamp >= start + daysAfter * 1 days, "You haven't exceeded the lockup period");
         _;
    }
    
    //sets funds into piggybank
    function create_account(string memory _name, string memory _password, uint256 _pin, uint256 _amount) onlyOwner(msg.sender) public {
        account_details[_name] = Account(
            _name,
            _password, 
            _pin,
            account_details[_name].balance += _amount,
            account_details[_name].lockoutdays = 0
            );
    }
    
    //sets funds into piggybank
    function insert_money(string memory _name, uint256 _amount) onlyOwner(msg.sender) public {
        account_details[_name].balance += _amount;
    }

    //sets lockout days 
    function set_lockout(string memory _name , uint256 _lockdays) onlyOwner(msg.sender) public {
       account_details[_name].lockoutdays = _lockdays;
    }

    //view balance in account
    function viewBalance(string memory _name) onlyOwner(msg.sender)  public view returns(uint) {
        return account_details[_name].balance;
    }

    //edit account name 
    function edit_acc_name(string memory _oldname, string memory _newname) onlyOwner(msg.sender)  external  {

        account_details[_newname] = Account (
           account_details[_oldname].name, 
           account_details[_oldname].password, 
           account_details[_oldname].pin, 
           account_details[_oldname].balance,
           account_details[_oldname].lockoutdays 
            );
        delete account_details[_oldname];
    }

    // withdraw from piggybank
    function withdraw_cash(string memory _name, uint256  _pin,  uint256 _amount) lockOutCheck(account_details[_name].lockoutdays)  onlyOwner(msg.sender)   public  returns(string memory)  {

        if(keccak256(abi.encodePacked(_name))==keccak256(abi.encodePacked(account_details[_name].name)) && account_details[_name].pin == _pin){
            if(account_details[_name].balance > _amount){
            account_details[_name].balance -= _amount;
            return " Withdrawn successfully";
            }else{
                revert("Insufficient funds");
            }
        }else{
            revert("username or pin invalid!");
        }
               
    }  
    

    //deletes snack from vending machine
    function delete_account(string memory _name, string memory _password) onlyOwner(msg.sender)  external  returns(string memory){
        if(keccak256(abi.encodePacked(_name))==keccak256(abi.encodePacked(_name))&&
            keccak256(abi.encodePacked(_password))==keccak256(abi.encodePacked(account_details[_name].password))) {
            delete account_details[_name];
            return "Account successfully deleted";
        }else {
            revert("username or password incorrect!");
        }
    }  
    
}