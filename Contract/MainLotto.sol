Con// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract MainLotto {
    // Variables del contrato de Main Lotto
    uint256[] public winningMainNumbers;
    uint256 public winningSpecialNumber;
    uint256 public jackpotPool;
    mapping(address => Ticket) public tickets;
    address[] public players; // Array para almacenar direcciones de jugadores

    // Mapeo para controlar las loterías
    mapping(string => address) public lotteries;

    struct Ticket {
        uint256[] mainNumbers;
        uint256 specialNumber;
    }

    uint256 public constant MAIN_NUMBER_COUNT = 6;
    uint256 public constant MAIN_NUMBER_RANGE = 49;
    uint256 public constant SPECIAL_NUMBER_RANGE = 10;
    uint256 public prizeAmount = 5000000; // Premio mayor de ejemplo (ajustar según necesidad)

    // Constructor para inicializar las direcciones de las loterías
    constructor() {
        lotteries["LottoPowerball"] = 0xBDf8680287b581307Bb5Df4e49d0a09aF087c43b;
        lotteries["LottoMegaMillions"] = 0x9b772fdebF16C861Acf70908780B79b4EA3302a0;
        lotteries["LottoPickSix"] = 0x1Ee0fDF8C4a0fBd1872C135eA9Be88519D0B6E4c;
        lotteries["LottoTexas"] = 0x64c7fdfcA4f4E7431c152AAdDe7223C75Ea5CDAD;
        lotteries["LottoAmerica"] = 0xC3b44cd9380b5c4ECB1d6C6b5dc2Fea0c5E51CDB;
        lotteries["LottoCash4Life"] = 0x73D7F2FeDd99835b7e7B4521D8440212b720d253;
        lotteries["LottoEuroMillions"] = 0xd08F9b3d522138b55BC6160099d3406d0d24247A;
        lotteries["LottoEuroJackpot"] = 0xE759FCd18713F29D980CCbf6b08C4a6D90ab7703;
        lotteries["LottoSuperEnalotto"] = 0xB3A81cC1a5CF55Aa94eaE6cA6E2Ba67964ebBFf4;
        lotteries["VikingLotto"] = 0xeBB9B71dBe9bbC32E3EE31f53b03f189631D43c5;
    }

    // Función para comprar un boleto
    function buyTicket(address player, uint256[] memory mainNumbers, uint256 specialNumber) public {
        require(mainNumbers.length == MAIN_NUMBER_COUNT, "Invalid main number count");
        require(specialNumber >= 1 && specialNumber <= SPECIAL_NUMBER_RANGE, "Special number out of range");

        for (uint256 i = 0; i < mainNumbers.length; i++) {
            require(mainNumbers[i] >= 1 && mainNumbers[i] <= MAIN_NUMBER_RANGE, "Main number out of range");
        }

        tickets[player] = Ticket(mainNumbers, specialNumber);
        players.push(player); // Agregar al jugador al array
    }

    // Realizar el sorteo y distribuir el premio
    function drawAndDistribute() public {
        // Generar números ganadores
        winningMainNumbers = _generateWinningNumbers(MAIN_NUMBER_COUNT, MAIN_NUMBER_RANGE);
        winningSpecialNumber = _generateWinningNumbers(1, SPECIAL_NUMBER_RANGE)[0];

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
    function getPrize(address player) public view returns (uint256) {
        return _calculatePrize(player);
    }

    // Lógica para calcular el premio basado en los números acertados
    function _calculatePrize(address player) private view returns (uint256) {
        Ticket memory ticket = tickets[player];
        uint256 prize = 0;

        if (_checkMainNumbersMatch(ticket.mainNumbers) && _checkSpecialNumberMatch(ticket.specialNumber)) {
            prize += prizeAmount; // Premio mayor por acertar los 6 números principales y el número especial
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

    // Verificar si el número especial del ticket coincide con el ganador
    function _checkSpecialNumberMatch(uint256 ticketSpecialNumber) private view returns (bool) {
        return ticketSpecialNumber == winningSpecialNumber;
    }

    // Generar números ganadores
    function _generateWinningNumbers(uint256 count, uint256 range) private view returns (uint256[] memory) {
        uint256[] memory numbers = new uint256[](count);
        for (uint256 i = 0; i < count; i++) {
            numbers[i] = uint256(keccak256(abi.encodePacked(block.timestamp, block.difficulty, i))) % range + 1;
        }
        return numbers;
    }

    // Función para obtener la dirección de una lotería por su nombre
    function getLotteryAddress(string memory lotteryName) public view returns (address) {
        return lotteries[lotteryName];
    }
}
trat
