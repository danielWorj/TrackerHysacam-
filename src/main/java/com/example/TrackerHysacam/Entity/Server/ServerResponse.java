package com.example.TrackerHysacam.Entity.Server;

import lombok.Data;

@Data
public class ServerResponse {
    private String message;
    private Boolean success;

    public ServerResponse(String message, Boolean success) {
        this.message = message;
        this.success = success;
    }
}
