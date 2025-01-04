// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./MainLotto.sol";  // Aquí importas la interfaz ILotto

contract VikingLotto is ILotto {
    // Implementación del contrato

    uint256[] public winningMainNumbers;
    uint256 public winningAdditionalNumber;
    uint256 public jackpotPool;
    mapping(address => Ticket) public tickets;

    struct Ticket {
        uint256[] mainNumbers;
        uint256 additionalNumber;
    }

    uint256 public constant MAIN_NUMBER_COUNT = 6;
    uint256 public constant MAIN_NUMBER_RANGE = 48;
    uint256 public constant ADDITIONAL_NUMBER_COUNT = 1;
    uint256 public constant ADDITIONAL_NUMBER_RANGE = 8;
    uint256 public prizeAmount = 5000000; // Premio mayor de ejemplo (ajustar según necesidad)

    // Implementación del método buyTicket de la interfaz ILotto
    function buyTicket(address player, uint256[] memory mainNumbers, uint256 specialNumber, uint256 multiplier) external override {
        require(mainNumbers.length == MAIN_NUMBER_COUNT, "Invalid main number count");
        require(specialNumber >= 1 && specialNumber <= ADDITIONAL_NUMBER_RANGE, "Special number out of range");

        for (uint256 i = 0; i < mainNumbers.length; i++) {
            require(mainNumbers[i] >= 1 && mainNumbers[i] <= MAIN_NUMBER_RANGE, "Main number out of range");
        }

        tickets[player] = Ticket(mainNumbers, specialNumber);
    }

    // Realizar el sorteo y distribuir el premio
    function drawAndDistribute() external {
        // Generar números ganadores
        winningMainNumbers = _generateWinningNumbers(MAIN_NUMBER_COUNT, MAIN_NUMBER_RANGE);
        winningAdditionalNumber = _generateWinningNumbers(1, ADDITIONAL_NUMBER_RANGE)[0];

        jackpotPool += prizeAmount; // Acumular el jackpot

        // Revisar los boletos y distribuir premios
        for (uint256 i = 0; i < _getPlayers().length; i++) {
            address player = _getPlayers()[i];
            uint256 prize = _calculatePrize(player);
            if (prize > 0) {
                payable(player).transfer(prize);
            }
        }
    }

    // Obtener el premio de un jugador
    function getPrize(address player) external view returns (uint256) {
        return _calculatePrize(player);
    }

    // Lógica para calcular el premio basado en los números acertados
    function _calculatePrize(address player) private view returns (uint256) {
        Ticket memory ticket = tickets[player];
        uint256 prize = 0;

        if (_checkMainNumbersMatch(ticket.mainNumbers) && _checkAdditionalNumberMatch(ticket.additionalNumber)) {
            prize += prizeAmount; // Premio mayor por acertar los 6 números principales y el número adicional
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

    // Verificar si el número adicional del ticket coincide con el ganador
    function _checkAdditionalNumberMatch(uint256 ticketAdditionalNumber) private view returns (bool) {
        return ticketAdditionalNumber == winningAdditionalNumber;
    }

    // Generar números ganadores
    function _generateWinningNumbers(uint256 count, uint256 range) private view returns (uint256[] memory) {
        uint256[] memory numbers = new uint256[](count);
        for (uint256 i = 0; i < count; i++) {
            numbers[i] = uint256(keccak256(abi.encodePacked(block.timestamp, block.prevrandao, i))) % range + 1;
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

