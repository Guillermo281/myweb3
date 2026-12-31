// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract EthereumBogotaBadge is ERC721, Ownable {
    uint256 public constant MAX_SUPPLY = 1000000;
    uint256 private _nextTokenId;
    string private _badgeTokenURI;
    mapping(address => bool) public hasMinted;

    constructor(string memory initialTokenURI)
        ERC721("Ethereum Bogota DAO - Insignia Oficial", "ETHB-BADGE")
        Ownable(msg.sender)
    {
        _badgeTokenURI = initialTokenURI;
    }

    // 1. Envía 1 insignia automáticamente cada vez que alguien nuevo firma el muro
    function mintBadge(address to) external onlyOwner {
        require(_nextTokenId < MAX_SUPPLY, "Se alcanzo el limite maximo de 1,000,000 insignias");
        require(!hasMinted[to], "Esta wallet ya recibio su insignia");
        hasMinted[to] = true;
        uint256 tokenId = _nextTokenId++;
        _safeMint(to, tokenId);
    }

    // 2. Lee un arreglo de wallets del muro (incluyéndote) y envía sus NFTs automáticamente
    function mintBatch(address[] calldata recipients) external onlyOwner {
        for (uint256 i = 0; i < recipients.length; i++) {
            address recipient = recipients[i];
            if (recipient != address(0) && !hasMinted[recipient] && _nextTokenId < MAX_SUPPLY) {
                hasMinted[recipient] = true;
                uint256 tokenId = _nextTokenId++;
                _safeMint(recipient, tokenId);
            }
        }
    }

    // Consulta en vivo cuántas insignias se han emitido hasta el momento
    function totalSupply() public view returns (uint256) {
        return _nextTokenId;
    }

    // Permite actualizar la metadata IPFS si en el futuro cambias la imagen o descripción
    function setTokenURI(string memory newTokenURI) external onlyOwner {
        _badgeTokenURI = newTokenURI;
    }

    function tokenURI(uint256 tokenId) public view override returns (string memory) {
        _requireOwned(tokenId);
        return _badgeTokenURI;
    }
}
