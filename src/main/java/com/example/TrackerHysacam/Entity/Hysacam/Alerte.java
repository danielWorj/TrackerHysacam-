package com.example.TrackerHysacam.Entity.Hysacam;

import com.example.TrackerHysacam.Entity.Quartier.Poubelle;
import com.example.TrackerHysacam.Entity.Quartier.Quartier;
import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import jakarta.persistence.*;
import lombok.Data;

@Entity
@Data
public class Alerte {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id ;
    private String url ;
    private String status ; // en cours , résolue
    private Double scoreGravite ;

    @ManyToOne(fetch = FetchType.LAZY)
    @JsonIgnoreProperties({"hibernateLazyInitializer", "handler"})
    private Poubelle poubelle ;
}
