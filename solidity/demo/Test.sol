// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract Test {

    function getContractAddress() public view returns(address, uint){
        return (address(this), address(this).balance);
    }

    function encodeData(string memory str) public pure returns (bytes memory, bytes memory) {
        return (abi.encode(str), abi.encodePacked(str));
    }

    function decodeData(bytes memory bs) public pure returns(string memory) {
        return abi.decode(bs, (string));
    }

    function getSelector() public pure returns(bytes4) {
        return msg.sig;
    }

    function computeSelector(string memory func) public pure returns(bytes4) {
        return bytes4(keccak256(bytes(func)));
    }

    function getAccountDetail() public payable returns(address, uint amount, uint256 val) {
        return (
            address(this),
            address(this).balance,
            msg.value
        );
    }

    // 0xa9059cbb0000000000000000000000005b38da6a701c568545dcfcb03fcb875f56beddc40000000000000000000000000000000000000000000000000000000000000064
    function transfer(address addr, uint256 amount) public pure returns(bytes memory) {
        return msg.data;
    }

    // 0xa9059cbb0000000000000000000000005b38da6a701c568545dcfcb03fcb875f56beddc40000000000000000000000000000000000000000000000000000000000000064
    function encodeFunctionCall() public pure returns (bytes memory) {
        return abi.encodeWithSignature("transfer(address,uint256)", "0x5B38Da6a701c568545dCfcB03FcB875f56beddC4", 100);
    }

    function hashCompute(string memory input) public pure returns (bytes32, bytes32, bytes32) {
        return (
            keccak256(bytes(input)),
            sha256(bytes(input)),
            ripemd160(bytes(input))
        );
    }

    function addMod(uint256 x, uint256 y, uint256 m) public pure returns(uint256) {
        return addmod(x, y, m);
    }

    function mulMod(uint256 x, uint256 y, uint256 m) public pure returns(uint256) {
        return mulmod(x, y, m);
    }

    function recoverAddress(bytes32 hash, uint8 v, bytes32 r, bytes32 s) public pure returns(address) {
        return ecrecover(hash, v, r, s);
    }
}