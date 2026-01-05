package com.agriledger.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.web3j.protocol.Web3j;
import org.web3j.protocol.http.HttpService;
import org.springframework.beans.factory.annotation.Value;

@Configuration
public class StarknetConfig {
    
    @Value("${starknet.node-url}")
    private String nodeUrl;
    
    @Bean
    public Web3j web3j() {
        return Web3j.build(new HttpService(nodeUrl));
    }
}
