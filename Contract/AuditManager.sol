// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract AuditManager {

    // Definición de la estructura de un evento de auditoría
    struct AuditEntry {
        address user;       // Usuario que realizó la acción
        uint256 timestamp;  // Marca temporal de la acción
        string action;      // Descripción de la acción realizada
        uint256 value;      // Valor relacionado con la acción (como monto de compra, premios, etc.)
    }

    // Array de auditoría para almacenar eventos
    AuditEntry[] public auditLog;

    // Evento para emitir cuando se registre una acción de auditoría
    event AuditLogAdded(address indexed user, string action, uint256 value, uint256 timestamp);

    // Función para registrar una acción de auditoría
    function addAuditEntry(string memory _action, uint256 _value) external {
        // Almacena el registro de auditoría en el log
        auditLog.push(AuditEntry({
            user: msg.sender,
            timestamp: block.timestamp,
            action: _action,
            value: _value
        }));

        // Emite un evento de auditoría
        emit AuditLogAdded(msg.sender, _action, _value, block.timestamp);
    }

    // Función para obtener el registro completo de auditoría
    function getAuditLog(uint256 _index) external view returns (AuditEntry memory) {
        require(_index < auditLog.length, "AuditManager: Invalid index");
        return auditLog[_index];
    }

    // Función para obtener la cantidad total de eventos de auditoría registrados
    function getAuditLogCount() external view returns (uint256) {
        return auditLog.length;
    }
}

