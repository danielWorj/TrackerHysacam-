package com.example.TrackerHysacam.Entity.Hysacam;

import com.example.TrackerHysacam.Entity.Quartier.Quartier;
import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import jakarta.persistence.*;
import lombok.Data;

import java.time.LocalDate;

@Entity
@Table
@Data
public class Passage {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id ;
    private LocalDate datePassage ;
    private String status ; // en cours , résolue
    private String periode ; // matin , après midi
    @ManyToOne(fetch = FetchType.LAZY)
    @JsonIgnoreProperties({"hibernateLazyInitializer", "handler"})
    private Quartier quartier ;

}
