package com.example.TrackerHysacam.Repository.Quartier;

import com.example.TrackerHysacam.Entity.Quartier.Quartier;
import com.example.TrackerHysacam.Entity.Quartier.Ville;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface QuartierRepository extends JpaRepository<Quartier,Integer> {
    List<Quartier> findByVille(Ville ville);
}
