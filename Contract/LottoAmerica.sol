// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./MainLotto.sol";

contract LottoAmerica is ILotto {
    // Definición de las variables de Lotto America
    uint256[] public winningNumbers;
    uint256 public winningStarBall;
    uint256 public jackpotPool;
    mapping(address => Ticket) public tickets;
    address[] public players;  // Lista de jugadores que compran boletos

    struct Ticket {
        uint256[] mainNumbers;
        uint256 starBall;
        uint256 megaplier;
    }

    uint256 public constant MAIN_NUMBER_COUNT = 5;
    uint256 public constant STARBALL_RANGE = 10;
    uint256 public constant MAIN_NUMBER_RANGE = 52;
    uint256 public prizeAmount = 20000000; // Premio principal de ejemplo (ajustar según necesidad)

    // Compra de boletos para Lotto America
    function buyTicket(address player, uint256[] memory mainNumbers, uint256 starBall, uint256 megaplier) external override {
        require(mainNumbers.length == MAIN_NUMBER_COUNT, "Invalid main number count");
        require(starBall >= 1 && starBall <= STARBALL_RANGE, "Invalid Star Ball number");
        require(megaplier >= 1 && megaplier <= 5, "Invalid Megaplier");

        tickets[player] = Ticket(mainNumbers, starBall, megaplier);

        // Si es la primera vez que el jugador compra un boleto, agregarlo a la lista de jugadores
        players.push(player);
    }

    // Realizar el sorteo y distribuir el premio
    function drawAndDistribute() external override {
        // Generar números ganadores y el Star Ball
        winningNumbers = _generateWinningNumbers();
        winningStarBall = _generateStarBall();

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
            if (ticket.starBall == winningStarBall) {
                prize += prizeAmount / 2; // Premio adicional por el Star Ball
            }
            prize *= ticket.megaplier; // Aplicar multiplicador Megaplier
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

    // Generar el número Star Ball
    function _generateStarBall() private view returns (uint256) {
        return uint256(keccak256(abi.encodePacked(block.timestamp, block.prevrandao))) % STARBALL_RANGE + 1;
    }

    // Obtener la lista de jugadores
    function _getPlayers() private view returns (address[] memory) {
        return players;
    }

    // Función para recibir fondos (asegura que el contrato pueda recibir BNB)
    receive() external payable {}
}

