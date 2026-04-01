package com.example.TrackerHysacam.Repository.Hysacam;

import com.example.TrackerHysacam.Entity.Hysacam.Passage;
import com.example.TrackerHysacam.Entity.Quartier.Quartier;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface PassageRepository extends JpaRepository<Passage,Integer> {
    List<Passage> findByQuartier(Quartier quartier);
}
