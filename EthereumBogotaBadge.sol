// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract EthereumBogotaBadge is ERC721, Ownable {
    uint256 public constant maxSupply = 1000000;
    uint256 private _nextTokenId;
    string private _baseTokenURI;

    mapping(address => bool) public hasMinted;

    constructor(address initialOwner, string memory initialTokenURI)
        ERC721("Ethereum Bogota DAO - Insignia Oficial", "ETHB-BADGE")
        Ownable(initialOwner)
    {
        _baseTokenURI = initialTokenURI;
    }

    function totalSupply() public view returns (uint256) {
        return _nextTokenId;
    }

    function setTokenURI(string calldata newTokenURI) external onlyOwner {
        _baseTokenURI = newTokenURI;
    }

    function tokenURI(uint256 tokenId) public view override returns (string memory) {
        _requireOwned(tokenId);
        return _baseTokenURI;
    }

    function mintBadge(address to) external onlyOwner {
        require(!hasMinted[to], "Esta wallet ya recibio su insignia");
        require(_nextTokenId < maxSupply, "Suministro maximo alcanzado");

        hasMinted[to] = true;
        uint256 tokenId = _nextTokenId;
        _nextTokenId++;
        _safeMint(to, tokenId);
    }

    function mintBatch(address[] calldata recipients) external onlyOwner {
        for (uint256 i = 0; i < recipients.length; i++) {
            address to = recipients[i];
            if (!hasMinted[to] && _nextTokenId < maxSupply) {
                hasMinted[to] = true;
                uint256 tokenId = _nextTokenId;
                _nextTokenId++;
                _safeMint(to, tokenId);
            }
        }
    }
}
