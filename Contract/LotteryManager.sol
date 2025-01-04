// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "./TicketManager.sol";         // Contrato de gestión de boletos
import "./PrizeDistribution.sol";     // Contrato de distribución de premios

contract LotteryManager {
    // Estructura para almacenar los detalles de cada lotería
    struct Lottery {
        uint256 id;
        string name;
        uint256 ticketPrice;
        uint256 startTime;
        uint256 endTime;
        uint256[] winningNumbers;
        bool isActive;
        uint256 totalPrizePool;
    }

    // Mapeo para almacenar las loterías por ID
    mapping(uint256 => Lottery) public lotteries;

    // Mapeo para almacenar los boletos vendidos por lotería
    mapping(uint256 => uint256) public ticketsSold;

    // Referencia a otros contratos
    TicketManager public ticketManager;
    PrizeDistribution public prizeDistribution;

    // Dirección del propietario del contrato
    address public owner;

    // Variable para generar ID de lotería único
    uint256 public lotteryCounter;

    // Eventos
    event LotteryCreated(uint256 lotteryId, string name, uint256 startTime, uint256 endTime, uint256 ticketPrice);
    event LotteryDrawn(uint256 lotteryId, uint256[] winningNumbers, uint256 totalPrizePool);
    event PrizeDistributed(uint256 lotteryId, uint256 prizeAmount);

    // Modificador para restringir funciones al propietario del contrato
    modifier onlyOwner() {
        require(msg.sender == owner, "LotteryManager: Caller is not the owner");
        _;
    }

    // Constructor para inicializar los contratos dependientes
    constructor(address _ticketManager, address _prizeDistribution) {
        require(_ticketManager != address(0), "Invalid TicketManager address");
        require(_prizeDistribution != address(0), "Invalid PrizeDistribution address");

        ticketManager = TicketManager(_ticketManager);
        prizeDistribution = PrizeDistribution(_prizeDistribution);
        owner = msg.sender;
        lotteryCounter = 0; // Inicia el contador en cero
    }

    // Función para crear una nueva lotería
    function createLottery(string memory name, uint256 ticketPrice, uint256 startTime, uint256 endTime) external onlyOwner {
        require(startTime < endTime, "Start time must be before end time");
        require(ticketPrice > 0, "Ticket price must be greater than zero");

        uint256 lotteryId = lotteryCounter++;  // Usamos un contador incremental para generar un ID único

        lotteries[lotteryId] = Lottery({
        id: lotteryId,
        name: name,
        ticketPrice: ticketPrice,
        startTime: startTime,
        endTime: endTime,
        winningNumbers: new uint256[](1), // Initialize array with 1 element instead of zero.
        isActive: true, 
      totalPrizePool: 0
    });
        emit LotteryCreated(lotteryId, name, startTime, endTime, ticketPrice);
    }

    // Función para vender boletos para una lotería
    function buyTicket(uint256 lotteryId) external payable {
        Lottery storage lottery = lotteries[lotteryId];
        require(lottery.isActive, "LotteryManager: Lottery is not active");
        require(block.timestamp >= lottery.startTime && block.timestamp <= lottery.endTime, "LotteryManager: Lottery is not active at this time");
        require(msg.value == lottery.ticketPrice, "LotteryManager: Incorrect ticket price");

        ticketManager.buyTicket(lotteryId, msg.sender);

        lottery.totalPrizePool += msg.value;
        ticketsSold[lotteryId] += 1;
    }

    // Función para realizar el sorteo de una lotería
    function drawLottery(uint256 lotteryId, uint256[] memory winningNumbers) external onlyOwner {
        Lottery storage lottery = lotteries[lotteryId];
        require(lottery.isActive, "LotteryManager: Lottery is not active");
        require(block.timestamp > lottery.endTime, "LotteryManager: Lottery has not ended yet");

        lottery.winningNumbers = winningNumbers;
        lottery.isActive = false;

        prizeDistribution.distributePrize(lotteryId, winningNumbers, lottery.totalPrizePool);

        emit LotteryDrawn(lotteryId, winningNumbers, lottery.totalPrizePool);
    }

    // Función para consultar los detalles de una lotería
    function getLotteryDetails(uint256 lotteryId) external view returns (Lottery memory) {
        return lotteries[lotteryId];
    }

    // Función para consultar el total de boletos vendidos
    function getTotalTicketsSold(uint256 lotteryId) external view returns (uint256) {
        return ticketsSold[lotteryId];
    }

    // Función para consultar el fondo acumulado de premios
    function getPrizePool(uint256 lotteryId) external view returns (uint256) {
        return lotteries[lotteryId].totalPrizePool;
    }

    // Función para depositar fondos en el contrato
    function depositFunds() external payable {}

    // Función para retirar fondos del contrato
    function withdrawFunds(uint256 amount) external onlyOwner {
        require(address(this).balance >= amount, "LotteryManager: Insufficient balance");
        payable(owner).transfer(amount);
    }

    // Función para consultar el balance del contrato
    function getContractBalance() external view returns (uint256) {
        return address(this).balance;
    }
}

