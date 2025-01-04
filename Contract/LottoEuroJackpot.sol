// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

interface MainLotto {
    function buyTicket(address player, uint256[] memory mainNumbers, uint256[] memory additionalNumbers) external;
    function drawAndDistribute() external;
    function getPrize(address player) external view returns (uint256);
}

contract EuroJackpot is MainLotto {
    // Definición del contrato EuroJackpot
    uint256[] public winningMainNumbers;
    uint256[] public winningAdditionalNumbers;
    uint256 public jackpotPool;
    mapping(address => Ticket) private tickets;
    address[] public players; // Lista de jugadores

    struct Ticket {
        uint256[] mainNumbers;
        uint256[] additionalNumbers;
    }

    uint256 public constant MAIN_NUMBER_COUNT = 5;
    uint256 public constant MAIN_NUMBER_RANGE = 50;
    uint256 public constant ADDITIONAL_NUMBER_COUNT = 2;
    uint256 public constant ADDITIONAL_NUMBER_RANGE = 10;
    uint256 public prizeAmount = 10000000; // Premio mayor de ejemplo (ajustar según necesidad)

    // Función para comprar boletos
    function buyTicket(address player, uint256[] memory mainNumbers, uint256[] memory additionalNumbers) external override {
        require(mainNumbers.length == MAIN_NUMBER_COUNT, "Invalid main number count");
        require(additionalNumbers.length == ADDITIONAL_NUMBER_COUNT, "Invalid additional number count");

        for (uint256 i = 0; i < mainNumbers.length; i++) {
            require(mainNumbers[i] >= 1 && mainNumbers[i] <= MAIN_NUMBER_RANGE, "Main number out of range");
        }

        for (uint256 i = 0; i < additionalNumbers.length; i++) {
            require(additionalNumbers[i] >= 1 && additionalNumbers[i] <= ADDITIONAL_NUMBER_RANGE, "Additional number out of range");
        }

        tickets[player] = Ticket(mainNumbers, additionalNumbers);
        players.push(player); // Registrar al jugador
    }

    // Función para realizar el sorteo y distribuir premios
    function drawAndDistribute() external override {
        // Generar números ganadores
        winningMainNumbers = _generateWinningNumbers(MAIN_NUMBER_COUNT, MAIN_NUMBER_RANGE);
        winningAdditionalNumbers = _generateWinningNumbers(ADDITIONAL_NUMBER_COUNT, ADDITIONAL_NUMBER_RANGE);

        jackpotPool += prizeAmount; // Acumular el jackpot

        // Iterar sobre la lista de jugadores y distribuir premios
        for (uint256 i = 0; i < players.length; i++) {
            address player = players[i];
            uint256 prize = _calculatePrize(player);
            if (prize > 0) {
                // Asegurarse de que el contrato tenga suficiente saldo
                require(address(this).balance >= prize, "Insufficient balance in contract");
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

        if (_checkMainNumbersMatch(ticket.mainNumbers) && _checkAdditionalNumbersMatch(ticket.additionalNumbers)) {
            prize += prizeAmount; // Premio mayor por acertar los 5 números principales y 2 adicionales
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

    // Verificar si los números adicionales del ticket coinciden con los ganadores
    function _checkAdditionalNumbersMatch(uint256[] memory ticketAdditionalNumbers) private view returns (bool) {
        uint256 matchCount = 0;
        for (uint256 i = 0; i < ticketAdditionalNumbers.length; i++) {
            for (uint256 j = 0; j < winningAdditionalNumbers.length; j++) {
                if (ticketAdditionalNumbers[i] == winningAdditionalNumbers[j]) {
                    matchCount++;
                    break;
                }
            }
        }
        return matchCount == ADDITIONAL_NUMBER_COUNT;
    }

    // Generar números ganadores
    function _generateWinningNumbers(uint256 count, uint256 range) private view returns (uint256[] memory) {
        uint256[] memory numbers = new uint256[](count);
        for (uint256 i = 0; i < count; i++) {
            numbers[i] = uint256(keccak256(abi.encodePacked(block.timestamp, block.prevrandao, i))) % range + 1;
        }
        return numbers;
    }

    // Función para recibir pagos al contrato (permitir depósitos)
    receive() external payable {}
}

