// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

interface IStorageProvider {
    function storeData(bytes calldata data) external returns (string memory);
    function retrieveData(string calldata dataId) external view returns (bytes memory);
}

contract BackupManager {

    IStorageProvider public storageProvider;

    // Dirección del propietario del contrato
    address public owner;

    // Evento para la creación de copias de seguridad
    event BackupCreated(address indexed user, string backupId, uint256 timestamp);

    // Constructor para establecer el proveedor de almacenamiento
    constructor(address _storageProvider) {
        owner = msg.sender;
        storageProvider = IStorageProvider(_storageProvider);
    }

    // Modificador para restringir el acceso solo al propietario
    modifier onlyOwner() {
        require(msg.sender == owner, "BackupManager: Only owner can call this");
        _;
    }

    // Función para cambiar el proveedor de almacenamiento (por ejemplo, IPFS)
    function setStorageProvider(address _storageProvider) external onlyOwner {
        storageProvider = IStorageProvider(_storageProvider);
    }

    // Función para crear una copia de seguridad de los datos importantes
    function createBackup(bytes calldata data) external returns (string memory) {
        // Almacenar los datos en el proveedor de almacenamiento (IPFS, etc.)
        string memory backupId = storageProvider.storeData(data);

        // Emitir evento para el registro de la copia de seguridad
        emit BackupCreated(msg.sender, backupId, block.timestamp);

        return backupId;
    }

    // Función para recuperar los datos de la copia de seguridad
    function retrieveBackup(string calldata backupId) external view returns (bytes memory) {
        // Recuperar los datos del proveedor de almacenamiento
        return storageProvider.retrieveData(backupId);
    }

    // Función para verificar si el contrato tiene el permiso para interactuar con el proveedor de almacenamiento
    function checkStorageProvider() external view returns (address) {
        return address(storageProvider);
    }

    // Función de emergencia para retirar el saldo del contrato (si se tiene Ether)
    function emergencyWithdraw() external onlyOwner {
        payable(owner).transfer(address(this).balance);
    }

    // Permite recibir Ether en el contrato (si es necesario)
    receive() external payable {}
}

