package com.example.TrackerHysacam.DTO;

import com.example.TrackerHysacam.Entity.Quartier.Poubelle;
import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import jakarta.persistence.FetchType;
import jakarta.persistence.ManyToOne;
import lombok.Data;

@Data
public class AlerteDTO {
    private Integer id ;
    private String url ;
    private String status ; // en cours , résolue
    private Integer poubelle ;
}
