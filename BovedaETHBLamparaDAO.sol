// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

interface IERC20 {
    function transfer(address to, uint256 amount) external returns (bool);
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}

contract BovedaETHBLamparaDAO {
    address public owner;
    IERC20 public immutable ethbToken;

    uint256 public constant REWARD_AMOUNT = 100 * 10**18;
    uint8 public constant MAX_BOTONES_LAMPARA = 6;

    uint256 public totalFirmasModulo7;
    uint256 public totalETHBRepartidos;

    mapping(address => bool) public hasClaimedReward;
    mapping(address => uint8) public usosLamparaPorWallet;
    mapping(address => mapping(uint8 => bool)) public colorUsadoPorWallet;

    event RewardClaimed(address indexed user, uint256 amount, uint256 numeroFirma, string mensaje);
    event ColorLamparaActivado(address indexed user, uint8 indexed idBoton, uint8 usosTotales);
    event Refilled(address indexed owner, uint256 amount);
    event EmergencyWithdrawn(address indexed owner, uint256 amount);

    modifier onlyOwner() {
        require(msg.sender == owner, "Solo el administrador");
        _;
    }

    constructor(address _ethbToken) {
        require(_ethbToken != address(0), "Direccion invalida");
        owner = msg.sender;
        ethbToken = IERC20(_ethbToken);
    }

    function saldoBoveda() public view returns (uint256) {
        return ethbToken.balanceOf(address(this));
    }

    function firmarMuroYReclamar(string calldata _mensaje) external {
        require(!hasClaimedReward[msg.sender], "Esta wallet ya firmo y reclamo sus 100 ETHB");
        require(bytes(_mensaje).length > 0 && bytes(_mensaje).length <= 220, "Mensaje invalido");
        require(saldoBoveda() >= REWARD_AMOUNT, "Saldo insuficiente en boveda");

        hasClaimedReward[msg.sender] = true;
        totalFirmasModulo7 += 1;
        totalETHBRepartidos += REWARD_AMOUNT;

        require(ethbToken.transfer(msg.sender, REWARD_AMOUNT), "Fallo transferencia ETHB");
        emit RewardClaimed(msg.sender, REWARD_AMOUNT, totalFirmasModulo7, _mensaje);
    }

    function registrarUsoBotonLampara(uint8 _idBoton) external {
        require(_idBoton < MAX_BOTONES_LAMPARA, "Boton invalido");

        if (msg.sender != owner) {
            require(hasClaimedReward[msg.sender], "Debes firmar el muro primero");
            require(!colorUsadoPorWallet[msg.sender][_idBoton], "Ya probaste este color");
            colorUsadoPorWallet[msg.sender][_idBoton] = true;
            usosLamparaPorWallet[msg.sender] += 1;
        }

        emit ColorLamparaActivado(msg.sender, _idBoton, usosLamparaPorWallet[msg.sender]);
    }

    function refill(uint256 amount) external onlyOwner {
        require(amount > 0, "Cantidad invalida");
        require(ethbToken.transferFrom(msg.sender, address(this), amount), "Recarga fallida");
        emit Refilled(msg.sender, amount);
    }

    function emergencyWithdraw() external onlyOwner {
        uint256 balance = saldoBoveda();
        require(balance > 0, "Boveda vacia");
        require(ethbToken.transfer(owner, balance), "Retiro fallido");
        emit EmergencyWithdrawn(owner, balance);
    }

    function consultarEstadoVisitante(address _usuario) external view returns (
        uint256 firmasTotales,
        uint256 ethbRepartidos,
        uint256 ethbEnBoveda,
        uint256 cuposDisponibles,
        bool usuarioYaFirmo,
        uint8 coloresUsadosUsuario
    ) {
        uint256 saldo = saldoBoveda();
        return (
            totalFirmasModulo7,
            totalETHBRepartidos,
            saldo,
            saldo / REWARD_AMOUNT,
            hasClaimedReward[_usuario],
            usosLamparaPorWallet[_usuario]
        );
    }
}

