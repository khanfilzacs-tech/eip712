const { ethers } = require("ethers");
require("dotenv").config();

async function main() {
    console.log("Starting EIP-712 Test...");

    const provider = new ethers.JsonRpcProvider(process.env.SEPOLIA_RPC_URL);
    const signer = new ethers.Wallet(process.env.PRIVATE_KEY, provider);
    
    const CONTRACT_ADDRESS = process.env.CONTRACT_ADDRESS;
    
    const abi = [
        "function executeTransfer(address from, address to, uint256 amount, uint256 nonce, bytes memory signature) external",
        "function getDigest(address from, address to, uint256 amount, uint256 nonce) view returns (bytes32)",
        "function nonces(address) view returns (uint256)"
    ];
    
    const contract = new ethers.Contract(CONTRACT_ADDRESS, abi, signer);
    
    const from = signer.address;
    const to = "0xd9BBF5Ce61063cd2D64756821b47a0c1a7059C9d";
    const amount = ethers.parseUnits("10", 18);
    const nonce = await contract.nonces(from);
    
    console.log("From:", from);
    console.log("To:", to);
    console.log("Amount:", amount.toString());
    console.log("Nonce:", nonce.toString());
    
    // EIP-712 Domain
    const domain = {
        name: "SimpleEIP712",
        version: "1",
        chainId: 11155111,
        verifyingContract: CONTRACT_ADDRESS
    };
    
    const types = {
        Transfer: [
            { name: "from", type: "address" },
            { name: "to", type: "address" },
            { name: "amount", type: "uint256" },
            { name: "nonce", type: "uint256" }
        ]
    };
    
    const value = { from, to, amount, nonce };
    
    const signature = await signer.signTypedData(domain, types, value);
    console.log("Signature:", signature);
    
    const tx = await contract.executeTransfer(from, to, amount, nonce, signature);
    await tx.wait();
    console.log("✅ Transfer executed! Hash:", tx.hash);
}

main().catch(console.error);
