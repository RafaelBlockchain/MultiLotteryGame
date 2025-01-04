/ SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

interface MainLotto {
    function buyTicket(address player, uint256[] memory mainNumbers, uint256 specialNumber) external;
    function drawAndDistribute() external;
    function getPrize(address player) external view returns (uint256);
}

contract LottoEuroMillions is MainLotto {
    // Variables del Lotto EuroMillions
    uint256[] public winningMainNumbers;
    uint256[] public winningStarNumbers;
    uint256 public jackpotPool;
    mapping(address => Ticket) private tickets;  // Cambiado a private

    struct Ticket {
        uint256[] mainNumbers;
        uint256[] starNumbers;
    }

    uint256 public constant MAIN_NUMBER_COUNT = 5;
    uint256 public constant MAIN_NUMBER_RANGE = 50;
    uint256 public constant STAR_NUMBER_COUNT = 2;
    uint256 public constant STAR_NUMBER_RANGE = 12;
    uint256 public prizeAmount = 10000000; // Premio mayor de ejemplo (ajustar según necesidad)

    // Compra de boletos para Lotto EuroMillions
    function buyTicket(address player, uint256[] memory mainNumbers, uint256 specialNumber) external override {
        require(mainNumbers.length == MAIN_NUMBER_COUNT, "Invalid main number count");
        require(specialNumber >= 1 && specialNumber <= STAR_NUMBER_RANGE, "Special number out of range");

        // Verificar que los números principales estén dentro del rango
        for (uint256 i = 0; i < mainNumbers.length; i++) {
            require(mainNumbers[i] >= 1 && mainNumbers[i] <= MAIN_NUMBER_RANGE, "Main number out of range");
        }

        // Declarar el arreglo de números estrella y asignar el valor
        uint256[] memory starNumbers = new uint256[](STAR_NUMBER_COUNT);
        starNumbers[0] = specialNumber;  // Número especial como parte del ticket

        // Guardar el ticket con números principales y especiales
        tickets[player] = Ticket(mainNumbers, starNumbers);
    }

    // Realizar el sorteo y distribuir el premio
    function drawAndDistribute() external override {
        // Generar números ganadores
        winningMainNumbers = _generateWinningNumbers(MAIN_NUMBER_COUNT, MAIN_NUMBER_RANGE);
        winningStarNumbers = _generateWinningNumbers(STAR_NUMBER_COUNT, STAR_NUMBER_RANGE);

        jackpotPool += prizeAmount; // Acumular el jackpot

        // Revisar los boletos y distribuir premios
        address[] memory players = _getPlayers(); // Aquí se obtiene la lista de jugadores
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

        if (_checkMainNumbersMatch(ticket.mainNumbers)) {
            if (_checkStarNumbersMatch(ticket.starNumbers)) {
                prize += prizeAmount; // Premio mayor por acertar los 5 números y 2 estrellas
            }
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

    // Verificar si los números Stars del ticket coinciden con los ganadores
    function _checkStarNumbersMatch(uint256[] memory ticketStarNumbers) private view returns (bool) {
        uint256 matchCount = 0;
        for (uint256 i = 0; i < ticketStarNumbers.length; i++) {
            for (uint256 j = 0; j < winningStarNumbers.length; j++) {
                if (ticketStarNumbers[i] == winningStarNumbers[j]) {
                    matchCount++;
                    break;
                }
            }
        }
        return matchCount == STAR_NUMBER_COUNT;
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
    function _getPlayers() private pure returns (address[] memory) {
        // Aquí se debería tener un registro de jugadores, por ejemplo, en un array
        // o una lista dinámica que registre cada jugador que compra un boleto.
        // En este ejemplo, esto debe ser implementado según el caso de uso.
        address[] memory players;
        return players;
    }

    // Getter para acceder al ticket de un jugador de forma segura
    function getTicket(address player) external view returns (uint256[] memory mainNumbers, uint256[] memory starNumbers) {
        Ticket memory ticket = tickets[player];
        return (ticket.mainNumbers, ticket.starNumbers);
    }
}

