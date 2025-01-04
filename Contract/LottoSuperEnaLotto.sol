// SPDX-License-Identifier: MIT 
pragma solidity ^0.8.0;

import "./MainLotto.sol";

contract LottoSuperEnalotto is ILotto {
    // Variables del Lotto SuperEnalotto
    uint256[] public winningMainNumbers;
    uint256 public jackpotPool;
    mapping(address => Ticket) public tickets;

    struct Ticket {
        uint256[] mainNumbers;
        uint256 specialNumber;
        uint256 multiplier;
    }

    uint256 public constant MAIN_NUMBER_COUNT = 6;
    uint256 public constant MAIN_NUMBER_RANGE = 90;
    uint256 public prizeAmount = 10000000; // Premio mayor de ejemplo (ajustar según necesidad)

    // Compra de boletos para Lotto SuperEnalotto
    function buyTicket(address player, uint256[] memory mainNumbers, uint256 specialNumber, uint256 multiplier) external override {
        require(mainNumbers.length == MAIN_NUMBER_COUNT, "Invalid main number count");

        for (uint256 i = 0; i < mainNumbers.length; i++) {
            require(mainNumbers[i] >= 1 && mainNumbers[i] <= MAIN_NUMBER_RANGE, "Main number out of range");
        }

        tickets[player] = Ticket(mainNumbers, specialNumber, multiplier);
    }

    // Realizar el sorteo y distribuir el premio
    function drawAndDistribute() external override {
        // Generar números ganadores
        winningMainNumbers = _generateWinningNumbers(MAIN_NUMBER_COUNT, MAIN_NUMBER_RANGE);

        jackpotPool += prizeAmount; // Acumular el jackpot

        // Revisar los boletos y distribuir premios
        address[] memory players = _getPlayers(); // Get list of players

        for (uint256 i = 0; i < players.length; i++) {
            address player = players[i];
            uint256 prize = _calculatePrize(player);
            if (prize > 0) {
                payable(player).transfer(prize);
            }
        }
    }

    // Obtener el premio de un jugador
    function getPrize(address player) external view override returns (uint256) {
        return _calculatePrize(player);
    }

    // Lógica para calcular el premio basado en los números acertados
    function _calculatePrize(address player) private view returns (uint256) {
        Ticket memory ticket = tickets[player];
        uint256 prize = 0;

        if (_checkMainNumbersMatch(ticket.mainNumbers)) {
            prize += prizeAmount * ticket.multiplier; // Multiplicar el premio por el multiplicador
        }

        return prize;
    }

    // Verificar si los números principales del ticket coinciden con los ganadores
    function _checkMainNumbersMatch(uint256[] memory ticketMainNumbers) private view returns (bool) {
        uint256 matchCount = 0;
        for (uint256 i = 0; i < ticketMainNumbers.length; i++) {
            for (uint256 j = 0; j < winningMainNumbers.length; j++) {
                if (ticketMainNumbers[i] == winningMainNumbers[j]) {
                    matchCount++;
                    break;
                }
            }
        }
        return matchCount == MAIN_NUMBER_COUNT;
    }

    // Generar números ganadores
    function _generateWinningNumbers(uint256 count, uint256 range) private view returns (uint256[] memory) {
        uint256[] memory numbers = new uint256[](count);
        for (uint256 i = 0; i < count; i++) {
            numbers[i] = uint256(keccak256(abi.encodePacked(block.timestamp, block.prevrandao, i))) % range + 1; // Usar `prevrandao` en lugar de `block.difficulty`
        }
        return numbers;
    }

    // Obtener la lista de jugadores (esto se debe gestionar correctamente en un entorno real)
    function _getPlayers() private view returns (address[] memory) {
        // Aquí se debería tener un registro de jugadores, por ejemplo, en un array
        // o una lista dinámica que registre cada jugador que compra un boleto.
        // En este ejemplo, esto debe ser implementado según el caso de uso.
        address[] memory players;
        return players;
    }
}

