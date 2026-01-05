package com.agriledger.service;

import com.agriledger.dto.CowRegistrationRequest;
import org.springframework.stereotype.Service;
import org.web3j.protocol.Web3j;
import org.springframework.beans.factory.annotation.Value;
import lombok.extern.slf4j.Slf4j;

import java.math.BigInteger;

@Service
@Slf4j
public class StarknetService {
    
    private final Web3j web3j;
    private final String contractAddress;
    private final String adminPrivateKey;
    
    public StarknetService(
        Web3j web3j,
        @Value("${starknet.contract-address:}") String contractAddress,
        @Value("${starknet.admin-private-key:}") String adminPrivateKey
    ) {
        this.web3j = web3j;
        this.contractAddress = contractAddress;
        this.adminPrivateKey = adminPrivateKey;
    }
    
    public String registerCow(CowRegistrationRequest request) {
        try {
            log.info("Registering cow in Starknet contract at {}", contractAddress);
            log.info("Owner: {}, Total Shares: {}, Price per Share: {}", 
                request.getOwnerAddress(), 
                request.getTotalShares(), 
                request.getPricePerShare());
            
            // TODO: Implementar lógica real de registro en Starknet
            // Contract contract = loadContract(contractAddress, adminPrivateKey);
            // TransactionReceipt receipt = contract.registerCow(
            //     request.getOwnerAddress(),
            //     request.getTotalShares(),
            //     request.getPricePerShare(),
            //     request.getMetadataUri()
            // ).send();
            
            return "Cow registered successfully in contract: " + contractAddress;
        } catch (Exception e) {
            log.error("Error registering cow in Starknet", e);
            throw new RuntimeException("Failed to register cow in Starknet", e);
        }
    }
}
