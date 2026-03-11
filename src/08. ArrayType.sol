// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import "./Interfaces.sol";

contract ArrayType is IArrayType {
    uint256[] array;

    function initArray() public {
        for (uint256 i; i < 200; ++i) {
            array.push(i);
        }
    }
}

contract ArrayTypeOptimized is IArrayType {
    uint256[] array;

    function initArray() public {
        uint256[] memory temp = new uint256[](200);
        for (uint256 i; i < 200;) {
            temp[i] = i;
            unchecked {
                ++i;
            }
        }
        array = temp;
    }
}
