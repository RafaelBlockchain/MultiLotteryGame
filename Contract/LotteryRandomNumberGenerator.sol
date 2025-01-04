// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract LotteryRandomNumberGenerator {

    address public owner;
    address public creator;  // Dirección del creador

    // Definimos las reglas para cada lotería
    struct Lottery {
        uint256[] numberRange;   // Rango de números permitidos
        uint256 totalNumbers;    // Cantidad de números que se deben seleccionar
        uint256 additionalRange; // Rango para el número adicional (Powerball, MegaMillions, etc.)
        uint256 totalAdditional; // Cantidad de números adicionales
    }

    // Mapeo de las loterías por su nombre
    mapping(string => Lottery) public lotteries;

    // Evento cuando se genera un número aleatorio para una lotería
    event RandomNumberGenerated(string lotteryName, uint256[] randomNumbers, uint256 additionalNumber);

    // Modificador para restringir el acceso solo al propietario
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this function");
        _;
    }

    // Constructor: establece el propietario y creador del contrato
    constructor() {
        owner = msg.sender;
        creator = 0x37ecD018805ac8b0D34a535EC5C62A5C136F2265;  // Dirección del creador
    }

    // Función para agregar o actualizar las reglas de una lotería
    function setLotteryRules(
        string memory lotteryName,
        uint256[] memory numberRange,
        uint256 totalNumbers,
        uint256 additionalRange,
        uint256 totalAdditional
    ) external onlyOwner {
        lotteries[lotteryName] = Lottery({
            numberRange: numberRange,
            totalNumbers: totalNumbers,
            additionalRange: additionalRange,
            totalAdditional: totalAdditional
        });
    }

    // Función para generar números aleatorios para una lotería
    function generateRandomNumbers(string memory lotteryName) external {
        Lottery storage lottery = lotteries[lotteryName];
        require(lottery.totalNumbers > 0, "Lottery rules not set yet");

        uint256[] memory randomNumbers = new uint256[](lottery.totalNumbers);
        uint256 additionalNumber;

        // Generamos los números aleatorios para la lotería
        for (uint256 i = 0; i < lottery.totalNumbers; i++) {
            randomNumbers[i] = uint256(keccak256(abi.encodePacked(block.timestamp, block.prevrandao, i))) % lottery.numberRange[1] + lottery.numberRange[0];
        }

        // Generamos el número adicional (por ejemplo Powerball, MegaMillions)
        additionalNumber = uint256(keccak256(abi.encodePacked(block.timestamp, block.prevrandao, "additional"))) % lottery.additionalRange + 1;

        // Emitimos el evento con los números generados
        emit RandomNumberGenerated(lotteryName, randomNumbers, additionalNumber);
    }

    // Función para ver las reglas de una lotería
    function getLotteryRules(string memory lotteryName) external view returns (uint256[] memory, uint256, uint256, uint256) {
        Lottery storage lottery = lotteries[lotteryName];
        return (lottery.numberRange, lottery.totalNumbers, lottery.additionalRange, lottery.totalAdditional);
    }
}

