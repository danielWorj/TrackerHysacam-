package com.example.TrackerHysacam.Entity.User;

import jakarta.persistence.*;
import lombok.Data;

import java.time.LocalDate;

@Entity
@Data
public class Agent {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id ;
    private String nom ;
    private String prenom ;
    private String telephone;
    private String email ;
    private Integer role ; // 1 : admin , 2 : agent de terrain
    private LocalDate createAt ;
}
