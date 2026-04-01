package com.example.TrackerHysacam.Entity.Quartier;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import lombok.Data;

import java.util.List;

@Entity
@Data
public class Ville {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id ;
    private String nom ;
    @OneToMany(mappedBy = "ville", cascade = CascadeType.ALL, orphanRemoval = true)
    @JsonIgnore
    private List<Quartier> quartiers ;
}
