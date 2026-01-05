package com.agriledger.controller;

import com.agriledger.dto.CowRegistrationRequest;
import com.agriledger.service.StarknetService;
import org.springframework.web.bind.annotation.*;
import lombok.RequiredArgsConstructor;

@RestController
@RequestMapping("/cows")
@RequiredArgsConstructor
public class CowController {
    
    private final StarknetService starknetService;
    
    @PostMapping("/register")
    public String registerCow(@RequestBody CowRegistrationRequest request) {
        return starknetService.registerCow(request);
    }
    
    @GetMapping("/test")
    public String testConnection() {
        return "Backend is running and connected to Starknet!";
    }
}
