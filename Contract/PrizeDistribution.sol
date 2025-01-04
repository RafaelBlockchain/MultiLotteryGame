// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "./CustomerRegistration.sol";  // Importa el contrato de registro de clientes
import "./TicketManager.sol";         // Importa el contrato de gestión de boletos
import "./MainLotto.sol";             // Importa el contrato principal de loterías

contract PrizeDistribution {

    // Estructura para almacenar la información de los premios
    struct Prize {
        uint256 lotteryId;
        uint256[] winningNumbers;
        uint256 prizeAmount;
        bool isClaimed;
    }

    // Referencia a otros contratos
    CustomerRegistration public customerRegistration;
    TicketManager public ticketManager;
    MainLotto public mainLotto;

    // Mapeo para almacenar los premios de cada jugador
    mapping(address => Prize[]) public playerPrizes;

    // Mapeo para almacenar los premios de cada lotería
    mapping(uint256 => Prize[]) public lotteryPrizes;

    // Evento cuando un premio es distribuido
    event PrizeDistributed(address indexed player, uint256 lotteryId, uint256 prizeAmount);

    // Constructor para inicializar las referencias de los contratos
    constructor(address _customerRegistration, address _ticketManager, address _mainLotto) {
        customerRegistration = CustomerRegistration(_customerRegistration);
        ticketManager = TicketManager(_ticketManager);
        mainLotto = MainLotto(_mainLotto);
    }

    // Función para verificar el ganador y distribuir el premio
    function distributePrize(uint256 lotteryId, uint256[] memory winningNumbers, uint256 prizeAmount) external {
        // Validar que la función sea llamada por el contrato principal de lotería
        require(msg.sender == address(mainLotto), "Only the main Lotto contract can call this function");

        // Obtener los boletos de la lotería especificada
        TicketManager.Ticket[] memory tickets = ticketManager.getLotteryTickets(lotteryId);

        // Verificar los boletos y distribuir premios a los jugadores ganadores
        for (uint256 i = 0; i < tickets.length; i++) {
            TicketManager.Ticket memory ticket = tickets[i];

            // Verificar si el boleto del jugador es ganador
            if (isWinner(ticket.selectedNumbers, winningNumbers)) {
                // Registrar el premio para el jugador
                Prize memory newPrize = Prize({
                    lotteryId: lotteryId,
                    winningNumbers: winningNumbers,
                    prizeAmount: prizeAmount,
                    isClaimed: false
                });

                // Almacenar el premio en el mapeo de premios por jugador
                playerPrizes[ticket.playerAddress].push(newPrize);

                // Almacenar el premio en el mapeo de premios por lotería
                lotteryPrizes[lotteryId].push(newPrize);

                // Emitir el evento de distribución de premio
                emit PrizeDistributed(ticket.playerAddress, lotteryId, prizeAmount);
            }
        }
    }

    // Función para verificar si un boleto es ganador
    function isWinner(uint256[] memory selectedNumbers, uint256[] memory winningNumbers) public pure returns (bool) {
        require(selectedNumbers.length == winningNumbers.length, "Numbers arrays must have the same length");

        // Compara los números seleccionados con los números ganadores
        for (uint256 i = 0; i < selectedNumbers.length; i++) {
            if (selectedNumbers[i] != winningNumbers[i]) {
                return false;
            }
        }
        return true;
    }

    // Función para reclamar un premio
    function claimPrize(uint256 lotteryId) external {
        // Buscar los premios del jugador
        Prize[] storage prizes = playerPrizes[msg.sender];

        // Recorre los premios y verifica si existe un premio no reclamado
        for (uint256 i = 0; i < prizes.length; i++) {
            if (prizes[i].lotteryId == lotteryId && !prizes[i].isClaimed) {
                // Marcar el premio como reclamado
                prizes[i].isClaimed = true;

                // Transferir el premio al jugador
                payable(msg.sender).transfer(prizes[i].prizeAmount);

                // Emitir evento de premio reclamado
                emit PrizeDistributed(msg.sender, lotteryId, prizes[i].prizeAmount);

                return;
            }
        }

        revert("No prize found or already claimed");
    }

    // Función para obtener los premios de un jugador
    function getPlayerPrizes(address player) external view returns (Prize[] memory) {
        return playerPrizes[player];
    }

    // Función para obtener los premios de una lotería específica
    function getLotteryPrizes(uint256 lotteryId) external view returns (Prize[] memory) {
        return lotteryPrizes[lotteryId];
    }

    // Función para depositar fondos en el contrato para premios
    function depositFunds() external payable {}

    // Función para verificar si un jugador tiene premios no reclamados
    function hasUnclaimedPrize(address player) external view returns (bool) {
        Prize[] memory prizes = playerPrizes[player];
        for (uint256 i = 0; i < prizes.length; i++) {
            if (!prizes[i].isClaimed) {
                return true;
            }
        }
        return false;
    }
}

