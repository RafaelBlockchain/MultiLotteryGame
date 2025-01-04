// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract FeeManager {
    // Mapeo de tarifas por acción o tipo de transacción
    mapping(string => uint256) public fees;

    // Dirección que recibirá las tarifas (por ejemplo, el propietario o un fondo específico)
    address public feeRecipient;

    // Eventos
    event FeeUpdated(string action, uint256 newFee);
    event FeeRecipientUpdated(address newRecipient);

    // Modificador para funciones que requieren una tarifa configurada
    modifier hasFee(string memory action) {
        require(fees[action] > 0, "FeeManager: Fee not set for this action");
        _;
    }

    // Constructor para inicializar el contrato con un receptor de tarifas predeterminado
    constructor(address _feeRecipient) {
        require(_feeRecipient != address(0), "FeeManager: Invalid fee recipient address");
        feeRecipient = _feeRecipient;
    }

    // Función para actualizar la tarifa para una acción específica
    function setFee(string memory action, uint256 feeAmount) external {
        require(feeAmount >= 0, "FeeManager: Fee must be non-negative");
        fees[action] = feeAmount;
        emit FeeUpdated(action, feeAmount);
    }

    // Función para cambiar el receptor de las tarifas
    function setFeeRecipient(address newRecipient) external {
        require(newRecipient != address(0), "FeeManager: Invalid address");
        feeRecipient = newRecipient;
        emit FeeRecipientUpdated(newRecipient);
    }

    // Función para cobrar la tarifa de una acción específica
    function collectFee(string memory action) external payable hasFee(action) {
        uint256 fee = fees[action];
        require(msg.value == fee, "FeeManager: Incorrect fee amount");

        // Transferir la tarifa al receptor configurado
        (bool success, ) = feeRecipient.call{value: fee}("");
        require(success, "FeeManager: Transfer failed");

        emit FeeUpdated(action, fee);
    }

    // Función para obtener la tarifa de una acción específica
    function getFee(string memory action) external view returns (uint256) {
        return fees[action];
    }

    // Función para obtener el saldo acumulado de tarifas en el contrato
    function getContractBalance() external view returns (uint256) {
        return address(this).balance;
    }

    // Función para permitir que el propietario retire las tarifas acumuladas en caso de necesidad
    function withdrawFees() external {
        uint256 balance = address(this).balance;
        require(balance > 0, "FeeManager: No funds to withdraw");

        (bool success, ) = feeRecipient.call{value: balance}("");
        require(success, "FeeManager: Withdrawal failed");
    }

    // Función para recibir pagos (se necesitaría si se usan tarifas de tipo Ether)
    receive() external payable {}
}

