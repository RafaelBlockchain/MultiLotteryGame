// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract CustomerRegistration {

    // Estructura para almacenar la información del jugador
    struct Customer {
        uint256 customerId;
        address customerAddress;
        bool isRegistered;
        uint256 registrationDate;
    }

    // Mapeo para almacenar los jugadores por su dirección
    mapping(address => Customer) public customers;
    
    // Contador de ID de jugadores
    uint256 public customerCounter;

    // Evento cuando un jugador se registra
    event CustomerRegistered(address indexed customerAddress, uint256 customerId, uint256 registrationDate);
    
    // Dirección del administrador que puede realizar ciertas acciones
    address public admin;

    // Modificador para restringir acceso solo al administrador
    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin can execute this");
        _;
    }

    // Modificador para asegurar que el jugador esté registrado
    modifier onlyRegisteredCustomer() {
        require(customers[msg.sender].isRegistered, "You must register before participating");
        _;
    }

    // Constructor para establecer al administrador
    constructor() {
        admin = msg.sender;
    }

    // Función para registrar a un jugador
    function registerCustomer() external {
        require(!customers[msg.sender].isRegistered, "Customer already registered");

        // Incrementar el contador de clientes
        customerCounter++;

        // Registrar al jugador
        customers[msg.sender] = Customer({
            customerId: customerCounter,
            customerAddress: msg.sender,
            isRegistered: true,
            registrationDate: block.timestamp
        });

        // Emitir el evento de registro
        emit CustomerRegistered(msg.sender, customerCounter, block.timestamp);
    }

    // Función para obtener la información de un jugador
    function getCustomerInfo(address customerAddress) external view returns (Customer memory) {
        return customers[customerAddress];
    }

    // Función para actualizar la dirección del administrador
    function updateAdmin(address newAdmin) external onlyAdmin {
        require(newAdmin != address(0), "New admin address cannot be zero address");
        admin = newAdmin;
    }

    // Función para eliminar el registro de un jugador (solo por el administrador)
    function unregisterCustomer(address customerAddress) external onlyAdmin {
        require(customers[customerAddress].isRegistered, "Customer not registered");

        // Eliminar al jugador
        delete customers[customerAddress];
    }

    // Función para verificar si un jugador está registrado
    function isRegistered(address customerAddress) external view returns (bool) {
        return customers[customerAddress].isRegistered;
    }
    
    // Función para participar en una lotería (solo si el jugador está registrado)
    function participateInLottery() external onlyRegisteredCustomer {
        // Lógica para participar en una lotería
        // Esto puede ser cualquier funcionalidad que esté relacionada con el juego
        // Por ejemplo: generar números, comprar boletos, etc.
    }
}

