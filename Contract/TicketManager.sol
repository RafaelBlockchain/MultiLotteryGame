// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "./CustomerRegistration.sol"; // Importamos el contrato de registro de clientes

contract TicketManager {

    // Estructura para almacenar la información de cada boleto
    struct Ticket {
        uint256 ticketId;
        uint256 lotteryId;
        address playerAddress;
        uint256[] selectedNumbers;  // Números seleccionados por el jugador
        uint256 purchaseDate;
    }

    // Referencia al contrato CustomerRegistration
    CustomerRegistration public customerRegistration;

    // Mapeo para almacenar los boletos de los jugadores
    mapping(address => Ticket[]) public playerTickets;
    mapping(uint256 => Ticket[]) public lotteryTickets;

    // Contador de boletos emitidos
    uint256 public ticketCounter;

    // Evento cuando se emite un nuevo boleto
    event TicketIssued(address indexed playerAddress, uint256 ticketId, uint256 lotteryId, uint256[] selectedNumbers, uint256 purchaseDate);

    // Constructor para inicializar el contrato de registro de clientes
    constructor(address _customerRegistration) {
        customerRegistration = CustomerRegistration(_customerRegistration);
    }

    // Función para emitir un nuevo boleto
    function issueTicket(uint256 lotteryId, uint256[] memory selectedNumbers) external {
        // Verificar que el jugador esté registrado
        require(customerRegistration.isRegistered(msg.sender), "You must register before purchasing a ticket");

        // Incrementar el contador de boletos
        ticketCounter++;

        // Crear un nuevo boleto
        Ticket memory newTicket = Ticket({
            ticketId: ticketCounter,
            lotteryId: lotteryId,
            playerAddress: msg.sender,
            selectedNumbers: selectedNumbers,
            purchaseDate: block.timestamp
        });

        // Almacenar el boleto en el mapeo de boletos del jugador
        playerTickets[msg.sender].push(newTicket);

        // Almacenar el boleto en el mapeo de boletos por lotería
        lotteryTickets[lotteryId].push(newTicket);

        // Emitir el evento de emisión de boleto
        emit TicketIssued(msg.sender, ticketCounter, lotteryId, selectedNumbers, block.timestamp);
    }

    // Función para obtener los boletos de un jugador
    function getPlayerTickets(address playerAddress) external view returns (Ticket[] memory) {
        return playerTickets[playerAddress];
    }

    // Función para obtener los boletos de una lotería específica
    function getLotteryTickets(uint256 lotteryId) external view returns (Ticket[] memory) {
        return lotteryTickets[lotteryId];
    }

    // Función para verificar si un boleto pertenece a un jugador
    function isTicketOwner(uint256 ticketId) external view returns (bool) {
        for (uint256 i = 0; i < playerTickets[msg.sender].length; i++) {
            if (playerTickets[msg.sender][i].ticketId == ticketId) {
                return true;
            }
        }
        return false;
    }
}

