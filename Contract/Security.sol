// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract Security {

    // Dirección del administrador del contrato
    address public owner;
    
    // Mapeo para gestionar roles
    mapping(address => bool) public isAdmin;

    // Modificador que permite solo a la cuenta propietaria (administrador) ejecutar la función
    modifier onlyOwner() {
        require(msg.sender == owner, "Security: Caller is not the owner");
        _;
    }

    // Modificador que permite solo a las cuentas con rol de administrador ejecutar la función
    modifier onlyAdmin() {
        require(isAdmin[msg.sender], "Security: Caller is not an admin");
        _;
    }

    // Modificador para prevenir ataques de reentrancy
    bool private locked;
    modifier nonReentrant() {
        require(!locked, "Security: Reentrancy detected");
        locked = true;
        _;
        locked = false;
    }

    // Evento para emitir cuando el propietario cambie
    event OwnerChanged(address indexed previousOwner, address indexed newOwner);
    
    // Evento para emitir cuando un administrador sea agregado o removido
    event AdminChanged(address indexed account, bool isAdmin);

    // Constructor que establece la dirección del propietario
    constructor() {
        owner = msg.sender;  // La cuenta que despliega el contrato es el propietario
        emit OwnerChanged(address(0), owner);
    }

    // Función para cambiar al propietario del contrato
    function changeOwner(address newOwner) external onlyOwner {
        require(newOwner != address(0), "Security: New owner is the zero address");
        emit OwnerChanged(owner, newOwner);
        owner = newOwner;
    }

    // Función para agregar o remover administradores
    function setAdmin(address account, bool status) external onlyOwner {
        require(account != address(0), "Security: Invalid address");
        isAdmin[account] = status;
        emit AdminChanged(account, status);
    }

    // Función para verificar si una cuenta es admin
    function isAccountAdmin(address account) external view returns (bool) {
        return isAdmin[account];
    }

    // Función de emergencia para retirar todos los fondos (solo el propietario)
    function emergencyWithdraw(address payable to, uint256 amount) external onlyOwner nonReentrant {
        require(address(this).balance >= amount, "Security: Insufficient balance");
        to.transfer(amount);
    }

    // Función para recibir fondos (se utilizará para depositar Ether en el contrato)
    receive() external payable {}

    // Función para obtener el balance de Ether del contrato
    function getContractBalance() external view returns (uint256) {
        return address(this).balance;
    }
}

