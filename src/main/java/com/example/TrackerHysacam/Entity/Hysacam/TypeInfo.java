package com.example.TrackerHysacam.Entity.Hysacam;

import jakarta.persistence.*;
import lombok.Data;

@Entity
@Table
@Data
public class TypeInfo {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id ;
    private String nom ;
    private Integer niveau ; // 1- Alerte max( Orange ) , 2- Sensibilisation ( vert ) , 3- Autres ( bleu )
}
