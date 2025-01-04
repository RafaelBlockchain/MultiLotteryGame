// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./MainLotto.sol";

contract LottoPickSix is ILotto {
    // Variables del Lotto Pick Six
    uint256[] public winningNumbers;
    uint256 public jackpotPool;
    mapping(address => Ticket) private tickets;  // Modificado a private
    address[] public players; // Lista de jugadores

    struct Ticket {
        uint256[] mainNumbers;
        uint256 specialNumber; // Agregado el número especial
        uint256 multiplier; // Agregado el multiplicador
    }

    uint256 public constant MAIN_NUMBER_COUNT = 6;
    uint256 public constant MAIN_NUMBER_RANGE = 49;
    uint256 public prizeAmount = 5000000; // Premio mayor de ejemplo (ajustar según necesidad)

    // Implementación completa del método buyTicket
    function buyTicket(address player, uint256[] memory mainNumbers, uint256 specialNumber, uint256 multiplier) external override {
        require(mainNumbers.length == MAIN_NUMBER_COUNT, "Invalid main number count");
        for (uint256 i = 0; i < mainNumbers.length; i++) {
            require(mainNumbers[i] >= 1 && mainNumbers[i] <= MAIN_NUMBER_RANGE, "Number out of range");
        }

        // Guardar los boletos y agregar al jugador si no existe
        if (tickets[player].mainNumbers.length == 0) {
            players.push(player);
        }
        tickets[player] = Ticket(mainNumbers, specialNumber, multiplier);
    }

    // Realizar el sorteo y distribuir el premio
    function drawAndDistribute() external override {
        // Generar números ganadores
        winningNumbers = _generateWinningNumbers();

        jackpotPool += prizeAmount; // Acumular el jackpot

        // Revisar los boletos y distribuir premios
        for (uint256 i = 0; i < players.length; i++) {
            uint256 prize = _calculatePrize(players[i]);
            if (prize > 0) {
                payable(players[i]).transfer(prize);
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

        if (_checkMatch(ticket.mainNumbers)) {
            prize += prizeAmount * ticket.multiplier; // Premio por acertar los 6 números multiplicado por el multiplicador
        }

        return prize;
    }

    // Verificar si el ticket tiene los números principales correctos
    function _checkMatch(uint256[] memory ticketNumbers) private view returns (bool) {
        uint256 matchCount = 0;
        for (uint256 i = 0; i < ticketNumbers.length; i++) {
            for (uint256 j = 0; j < winningNumbers.length; j++) {
                if (ticketNumbers[i] == winningNumbers[j]) {
                    matchCount++;
                    break;
                }
            }
        }
        return matchCount == MAIN_NUMBER_COUNT;
    }

    // Generar los números ganadores
    function _generateWinningNumbers() private view returns (uint256[] memory) {
        uint256[] memory numbers = new uint256[](MAIN_NUMBER_COUNT);
        for (uint256 i = 0; i < MAIN_NUMBER_COUNT; i++) {
            numbers[i] = uint256(keccak256(abi.encodePacked(block.timestamp, block.prevrandao, i))) % MAIN_NUMBER_RANGE + 1;
        }
        return numbers;
    }

    // Obtener la lista de jugadores
    function _getPlayers() private view returns (address[] memory) {
        return players;
    }

    // Función para recibir fondos (asegura que el contrato pueda recibir BNB)
    receive() external payable {}

    // Función para obtener los números principales de un jugador
    function getTicket(address player) external view returns (uint256[] memory) {
        return tickets[player].mainNumbers;
    }
}

