// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {IERC721} from "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

interface IHiveBeeNFT is IERC721 {
    function isBound(uint256 tokenId) external view returns (bool);
}

/**
 * @title HiveMarket
 * @notice Non-custodial on-chain P2P marketplace for unbound HiveBeeNFT tokens.
 *         - Bees remain in the seller's wallet until bought (requires approval for HiveMarket).
 *         - On purchase: atomic delivery — 5% $BEEBII sent directly to 0x...dEaD (burned),
 *           95% $BEEBII sent directly to seller, and ERC-721 Bee transferred to buyer.
 */
contract HiveMarket is ReentrancyGuard {
    using SafeERC20 for IERC20;

    address public constant DEAD_ADDRESS = 0x000000000000000000000000000000000000dEaD;
    uint16 public constant FEE_BPS = 500; // 5% burn
    uint16 public constant BPS_DENOMINATOR = 10_000;
    uint256 public constant MIN_PRICE = 100 ether;
    uint64 public constant MIN_DURATION = 1 hours;
    uint64 public constant MAX_DURATION = 7 days;

    struct Listing {
        address seller;
        uint256 tokenId;
        uint256 price;
        uint64 createdAt;
        uint64 expiresAt;
        bool active;
    }

    IERC20 public immutable beebiiToken;
    IHiveBeeNFT public immutable beeNft;

    uint256 public nextListingId = 1;
    uint256 public totalVolumeBeebii;
    uint256 public totalBurnedBeebii;

    mapping(uint256 => Listing) public listings;
    mapping(uint256 => uint256) public activeListingByToken;

    event ListingCreated(
        uint256 indexed listingId,
        address indexed seller,
        uint256 indexed tokenId,
        uint256 price,
        uint64 expiresAt
 event ListingSold(
        uint256 indexed listingId,
        address indexed seller,
        address indexed buyer,
        uint256 tokenId,
        uint256 price,
        uint256 burnedFee,
        uint256 sellerNet
    );

    event ListingCancelled(uint256 indexed listingId, address indexed seller, uint256 indexed tokenId);

    error InvalidAddress();
    error InvalidPrice(uint256 price);
    error InvalidDuration(uint64 duration);
    error NotTokenOwner(uint256 tokenId);
    error BeeIsBound(uint256 tokenId);
    error MarketNotApproved(uint256 tokenId);
    error ListingNotActive(uint256 listingId);
    error ListingExpired(uint256 listingId);
    error CannotBuyOwnListing();
    error NotSeller(uint256 listingId);
    error SellerNoLongerOwnsToken(uint256 tokenId);

    constructor(address _beebiiToken, address _beeNft) {
        if (_beebiiToken == address(0) || _beeNft == address(0)) revert InvalidAddress();
        beebiiToken = IERC20(_beebiiToken);
        beeNft = IHiveBeeNFT(_beeNft);
    }

    function listBee(
        uint256 tokenId,
        uint256 price,
        uint64 durationSec
    ) external nonReentrant returns (uint256 listingId) {
        if (price < MIN_PRICE) revert InvalidPrice(price);
        if (durationSec < MIN_DURATION || durationSec > MAX_DURATION) revert InvalidDuration(durationSec);
        if (beeNft.ownerOf(tokenId) != msg.sender) revert NotTokenOwner(tokenId);
        if (beeNft.isBound(tokenId)) revert BeeIsBound(tokenId);
        if (
            beeNft.getApproved(tokenId) != address(this) &&
            !beeNft.isApprovedForAll(msg.sender, address(this))
        ) {
            revert MarketNotApproved(tokenId);
        }

        uint256 prevId = activeListingByToken[tokenId];
        if (prevId != 0 && listings[prevId].active) {
            listings[prevId].active = false;
            emit ListingCancelled(prevId, listings[prevId].seller, tokenId);
        }

        listingId = nextListingId++;
        uint64 expiresAt = uint64(block.timestamp) + durationSec;

        listings[listingId] = Listing({
            seller: msg.sender,
            tokenId: tokenId,
            price: price,
            createdAt: uint64(block.timestamp),
            expiresAt: expiresAt,
            active: true
        });
        activeListingByToken[tokenId] = listingId;

        emit ListingCreated(listingId, msg.sender, tokenId, price, expiresAt);
    }

    function buyBee(uint256 listingId) external nonReentrant {
        Listing storage l = listings[listingId];
        if (!l.active) revert ListingNotActive(listingId);
        if (block.timestamp > l.expiresAt) revert ListingExpired(listingId);
        if (l.seller == msg.sender) revert CannotBuyOwnListing();
        if (beeNft.ownerOf(l.tokenId) != l.seller) revert SellerNoLongerOwnsToken(l.tokenId);
        if (beeNft.isBound(l.tokenId)) revert BeeIsBound(l.tokenId);

        l.active = false;
        if (activeListingByToken[l.tokenId] == listingId) {
            activeListingByToken[l.tokenId] = 0;
        }

        uint256 price = l.price;
        uint256 feeBurn = (price * FEE_BPS) / BPS_DENOMINATOR;
        uint256 sellerNet = price - feeBurn;

        totalVolumeBeebii += price;
        totalBurnedBeebii += feeBurn;

        if (feeBurn > 0) {
            beebiiToken.safeTransferFrom(msg.sender, DEAD_ADDRESS, feeBurn);
        }
        beebiiToken.safeTransferFrom(msg.sender, l.seller, sellerNet);
        beeNft.safeTransferFrom(l.seller, msg.sender, l.tokenId);

        emit ListingSold(listingId, l.seller, msg.sender, l.tokenId, price, feeBurn, sellerNet);
    }

    function cancelListing(uint256 listingId) external nonReentrant {
        Listing storage l = listings[listingId];
        if (!l.active) revert ListingNotActive(listingId);
        if (l.seller != msg.sender) revert NotSeller(listingId);

        l.active = false;
        if (activeListingByToken[l.tokenId] == listingId) {
            activeListingByToken[l.tokenId] = 0;
        }

        emit ListingCancelled(listingId, msg.sender, l.tokenId);
    }
}
    );
