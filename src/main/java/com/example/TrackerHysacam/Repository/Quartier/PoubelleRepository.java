package com.example.TrackerHysacam.Repository.Quartier;

import com.example.TrackerHysacam.Entity.Quartier.Poubelle;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface PoubelleRepository extends JpaRepository<Poubelle,Integer> {

    @Query(value = "SELECT p FROM Poubelle p JOIN p.quartier q JOIN q.ville v WHERE v.id=:id")
    List<Poubelle> findAllPoubelleByVille(@Param("id") Integer id);
}
