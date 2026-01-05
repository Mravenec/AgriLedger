package com.agriledger.dto;

import lombok.Data;
import java.math.BigInteger;

@Data
public class CowRegistrationRequest {
    private String ownerAddress;
    private BigInteger totalShares;
    private BigInteger pricePerShare;
    private String metadataUri;
}
