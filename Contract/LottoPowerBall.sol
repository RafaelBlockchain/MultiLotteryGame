// SPDX-License-Identifier: MIT 
pragma solidity ^0.8.0;

import "./MainLotto.sol";

contract LottoPowerball is ILotto {
    // Estructuras y variables específicas para Powerball
    uint256[] public winningNumbers;
    uint256 public winningSpecialNumber;
    uint256 public jackpotPool;
    mapping(address => Ticket) public tickets;
    address[] public players; // Lista de jugadores que han comprado boletos

    struct Ticket {
        uint256[] mainNumbers;
        uint256 specialNumber;
        uint256 multiplier;
    }

    uint256 public constant MAIN_NUMBER_COUNT = 5;
    uint256 public constant SPECIAL_NUMBER_COUNT = 1;
    uint256 public constant MAIN_NUMBER_RANGE = 69;
    uint256 public constant SPECIAL_NUMBER_RANGE = 26;
    uint256 public prizeAmount = 50000000; // Ejemplo de premio principal

    // Compra de boletos
    function buyTicket(address player, uint256[] memory mainNumbers, uint256 specialNumber, uint256 multiplier) external override {
        require(mainNumbers.length == MAIN_NUMBER_COUNT, "Invalid main number count");
        require(multiplier > 0 && multiplier <= 5, "Invalid multiplier");
        
        tickets[player] = Ticket(mainNumbers, specialNumber, multiplier);

        // Añadir el jugador a la lista de jugadores si no está ya registrado
        if (players.length == 0 || players[players.length - 1] != player) {
            players.push(player);
        }
    }

    // Realizar el sorteo y distribuir el premio
    function drawAndDistribute() external override {
        // Generar números ganadores y el número especial
        winningNumbers = _generateWinningNumbers();
        winningSpecialNumber = _generateSpecialNumber();

        jackpotPool += prizeAmount; // Acumular el jackpot

        // Revisar los boletos y distribuir premios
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

        if (_checkMatch(ticket.mainNumbers)) {
            prize += prizeAmount; // Premio por números principales
            if (ticket.specialNumber == winningSpecialNumber) {
                prize += prizeAmount / 2; // Premio adicional por el número especial
            }
            prize *= ticket.multiplier; // Aplicar multiplicador
        }

        return prize;
    }

    // Función para generar números ganadores (implementación de ejemplo)
    function _generateWinningNumbers() private view returns (uint256[] memory) {
        uint256[] memory numbers = new uint256[](MAIN_NUMBER_COUNT);
        for (uint256 i = 0; i < MAIN_NUMBER_COUNT; i++) {
            numbers[i] = uint256(keccak256(abi.encodePacked(block.timestamp, block.prevrandao, i))) % MAIN_NUMBER_RANGE;  // Usando block.prevrandao
        }
        return numbers;
    }

    // Función para generar el número especial (implementación de ejemplo)
    function _generateSpecialNumber() private view returns (uint256) {
        return uint256(keccak256(abi.encodePacked(block.timestamp, block.prevrandao))) % SPECIAL_NUMBER_RANGE;  // Usando block.prevrandao
    }

    // Función para verificar si el ticket tiene los números ganadores (implementación de ejemplo)
    function _checkMatch(uint256[] memory ticketNumbers) private view returns (bool) {
        for (uint256 i = 0; i < MAIN_NUMBER_COUNT; i++) {
            bool matched = false;
            for (uint256 j = 0; j < MAIN_NUMBER_COUNT; j++) {
                if (ticketNumbers[i] == winningNumbers[j]) {
                    matched = true;
                    break;
                }
            }
            if (!matched) {
                return false;
            }
        }
        return true;
    }

    // Función para obtener la lista de jugadores
    function _getPlayers() private view returns (address[] memory) {
        return players;
    }
}

