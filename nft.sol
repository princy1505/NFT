// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// OpenZeppelin v4.9.3 raw imports (works in Remix)
import "https://raw.githubusercontent.com/OpenZeppelin/openzeppelin-contracts/v4.9.3/contracts/token/ERC721/ERC721.sol";
import "https://raw.githubusercontent.com/OpenZeppelin/openzeppelin-contracts/v4.9.3/contracts/access/Ownable.sol";

contract MyNFT is ERC721, Ownable {
    uint256 public nextTokenId;
    mapping(uint256 => string) private _tokenURIs;

    constructor(string memory name_, string memory symbol_) ERC721(name_, symbol_) {}

    /// Owner-only mint
    function safeMint(address to, string memory uri) external onlyOwner {
        uint256 tokenId = ++nextTokenId;
        _safeMint(to, tokenId);
        _setTokenURI(tokenId, uri);
    }

    // internal setter for tokenURI
    function _setTokenURI(uint256 tokenId, string memory _uri) internal virtual {
        require(_exists(tokenId), "URI set of nonexistent token");
        _tokenURIs[tokenId] = _uri;
    }

    // override tokenURI (only ERC721 base to resolve)
    function tokenURI(uint256 tokenId) public view virtual override(ERC721) returns (string memory) {
        require(_exists(tokenId), "ERC721Metadata: URI query for nonexistent token");
        string memory _uri = _tokenURIs[tokenId];
        return _uri;
    }

    // cleanup on burn
    function _burn(uint256 tokenId) internal virtual override(ERC721) {
        super._burn(tokenId);
        if (bytes(_tokenURIs[tokenId]).length != 0) {
            delete _tokenURIs[tokenId];
        }
    }

    // supportsInterface passthrough
    function supportsInterface(bytes4 interfaceId) public view virtual override(ERC721) returns (bool) {
        return super.supportsInterface(interfaceId);
    }
}


/*
🔵 Functions ka breakdown
1. safeMint(address to, string uri)
👉 NFT banane (mint karne) ka button.
to: jisko NFT dena hai (address).
uri: NFT metadata ka link (jaise https://example.com/metadata.json).
✅ Example:
to: 0x5B3... (Accounts me upar diya hota hai)
uri: "https://example.com/nft1.json"
→ Isse tumhara pehla NFT banega (TokenID = 1).

2. nextTokenId
👉 Ye sirf last banaye gaye NFT ka ID + 1 dikhata hai.
Start me 0 hoga.
Agar ek NFT mint karoge, ye 1 ho jayega.

3. tokenURI(uint256 tokenId)
👉 Ye function batata hai ki NFT ke saath kaunsa link (metadata URI) attached hai.
✅ Example:
Agar tumne TokenID = 1 mint kiya tha with https://example.com/nft1.json,
to tokenURI(1) call karne par wahi link return karega.

4. balanceOf(address owner)
👉 Ye batata hai ki ek address ke paas kitne NFTs hain.
✅ Example:
Agar tumne apne address pe 2 NFTs mint kiye, to ye 2 return karega.

5. ownerOf(uint256 tokenId)
👉 Ye batata hai ki ek specific NFT (by ID) ka current owner kaun hai.
✅ Example:
ownerOf(1) → tumhara address (jo tumne minting me diya tha).

6. approve(address to, uint256 tokenId)
👉 Ye kisi aur address ko tumhara NFT transfer karne ki permission deta hai.
✅ Example:
Tumhare paas TokenID = 1 hai.
approve(0x123..., 1) karoge → ab address 0x123... tumhara NFT transfer kar sakta hai.

7. getApproved(uint256 tokenId)
👉 Ye batata hai ki kis address ko permission di gayi hai ek NFT transfer karne ki.

8. setApprovalForAll(address operator, bool approved)
👉 Ye ek saath sabhi NFTs ke liye ek operator ko permission deta hai.
✅ Example:
setApprovalForAll(0x123..., true) → ab 0x123... tumhare sabhi NFTs transfer kar sakta hai.

9. isApprovedForAll(address owner, address operator)
👉 Ye check karta hai ki kya ek operator ko permission di gayi hai ya nahi.
Agar true return kare → operator ke paas access hai.

10. transferFrom(address from, address to, uint256 tokenId)
👉 Ye manually NFT transfer karne ka function hai.
✅ Example:
Tumhare paas TokenID = 1 hai.
transferFrom(tumharaAddress, dostoKaAddress, 1)
→ NFT dost ke address pe chala jaayega.

11. safeTransferFrom(address from, address to, uint256 tokenId)
👉 Ye bhi NFT transfer karta hai, but extra check ke saath (receiver address NFT handle kar sakta hai ya nahi). Ye zyada secure hai.

12. supportsInterface(bytes4 interfaceId)
👉 Ye ek technical check hai jo batata hai ki contract kaunsa ERC standard support karta hai. Normal use ke liye zarurat nahi.

13. name
👉 NFT collection ka naam dikhata hai (jaise PrincyNFT).

14. symbol
👉 NFT collection ka short symbol (jaise PRN).

15. owner
👉 Contract ka admin/owner kaun hai ye batata hai (jo tum ho).

16. transferOwnership(address newOwner)
👉 Contract ka admin rights kisi aur ko dena.

17. renounceOwnership
👉 Apna ownership rights chhod dena (fir koi admin nahi bachega).
*/
