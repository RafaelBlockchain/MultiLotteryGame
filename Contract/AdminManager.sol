// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract AdminManager {
    // Propietario del contrato
    address public owner;

    // Lista de administradores
    address[] private adminList;
    mapping(address => bool) public isAdmin;

    // Mapeo que almacena los permisos de cada administrador
    mapping(address => mapping(bytes32 => bool)) public adminPermissions;

    // Eventos
    event AdminPermissionUpdated(address indexed admin, bytes32 permission, bool granted);
    event AdminAdded(address indexed admin);
    event AdminRemoved(address indexed admin);

    // Modificador para funciones restringidas al propietario
    modifier onlyOwner() {
        require(msg.sender == owner, "AdminManager: Caller is not the owner");
        _;
    }

    // Modificador para asegurarse de que solo un administrador con un permiso específico pueda ejecutar una función
    modifier onlyAdminWithPermission(bytes32 permission) {
        require(isAdmin[msg.sender], "AdminManager: Caller is not an admin");
        require(adminPermissions[msg.sender][permission], "AdminManager: Caller does not have permission");
        _;
    }

    // Constructor
    constructor() {
        owner = msg.sender;
    }

    // Función para transferir la propiedad del contrato
    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "AdminManager: Invalid address");
        owner = newOwner;
    }

    // Función para agregar un nuevo administrador
    function addAdmin(address newAdmin) external onlyOwner {
        require(newAdmin != address(0), "AdminManager: Invalid address");
        require(!isAdmin[newAdmin], "AdminManager: Address is already an admin");

        isAdmin[newAdmin] = true;
        adminList.push(newAdmin);
        emit AdminAdded(newAdmin);
    }

    // Función para eliminar un administrador
    function removeAdmin(address admin) external onlyOwner {
        require(isAdmin[admin], "AdminManager: Address is not an admin");

        isAdmin[admin] = false;

        // Eliminar de la lista de administradores
        for (uint256 i = 0; i < adminList.length; i++) {
            if (adminList[i] == admin) {
                adminList[i] = adminList[adminList.length - 1];
                adminList.pop();
                break;
            }
        }

        emit AdminRemoved(admin);
    }

    // Función para asignar permisos a un administrador
    function assignPermission(address admin, bytes32 permission) external onlyOwner {
        require(isAdmin[admin], "AdminManager: Address is not an admin");

        adminPermissions[admin][permission] = true;
        emit AdminPermissionUpdated(admin, permission, true);
    }

    // Función para revocar permisos de un administrador
    function revokePermission(address admin, bytes32 permission) external onlyOwner {
        require(isAdmin[admin], "AdminManager: Address is not an admin");

        adminPermissions[admin][permission] = false;
        emit AdminPermissionUpdated(admin, permission, false);
    }

    // Función para verificar si un administrador tiene un permiso específico
    function hasPermission(address admin, bytes32 permission) external view returns (bool) {
        return adminPermissions[admin][permission];
    }

    // Función para consultar todos los administradores
    function getAllAdmins() external view returns (address[] memory) {
        return adminList;
    }

    // Función de emergencia para retirar fondos, solo accesible para administradores con el permiso adecuado
    function emergencyWithdraw(address payable to, uint256 amount) external onlyAdminWithPermission("withdraw") {
        require(address(this).balance >= amount, "AdminManager: Insufficient balance");
        to.transfer(amount);
    }

    // Función para recibir fondos en el contrato
    receive() external payable {}

    // Función para ver el balance del contrato
    function getContractBalance() external view returns (uint256) {
        return address(this).balance;
    }
}

