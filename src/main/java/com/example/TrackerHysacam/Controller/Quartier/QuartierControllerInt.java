package com.example.TrackerHysacam.Controller.Quartier;


import com.example.TrackerHysacam.Entity.Hysacam.Passage;
import com.example.TrackerHysacam.Entity.Quartier.Poubelle;
import com.example.TrackerHysacam.Entity.Quartier.Quartier;
import com.example.TrackerHysacam.Entity.Quartier.Ville;
import com.example.TrackerHysacam.Entity.Server.ServerResponse;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RequestMapping("/api/tracker/ville")
@CrossOrigin("*")
public interface QuartierControllerInt {
    //Ville
    @GetMapping("/all")
    ResponseEntity<List<Ville>> getAllVille();
    @PostMapping("/add")
    ResponseEntity<ServerResponse> addVille(@RequestParam("ville") String ville);
    @PostMapping("/update")
    ResponseEntity<ServerResponse> updateVille(@RequestParam("ville") String ville);
    @GetMapping("/delete/{id}")
    ResponseEntity<ServerResponse> deleteVille(@PathVariable  Integer id);

    //Quartier
    @GetMapping("/quartier/all")
    ResponseEntity<List<Quartier>> getAllQuartiers();
    @GetMapping("/quartier/byville/{id}")
    ResponseEntity<List<Quartier>> getAllQuartiersByVille(@PathVariable Integer id);
    @PostMapping("/quartier/add")
    ResponseEntity<ServerResponse> addQuartier(@RequestParam("quartier") String quartier);
    @PostMapping("/quartier/update")
    ResponseEntity<ServerResponse> updateQuartier(@RequestParam("quartier") String quartier);
    @GetMapping("/quartier/delete/{id}")
    ResponseEntity<ServerResponse> deleteQuartier(@PathVariable  Integer id);
    //Poubelle
    @GetMapping("/poubelle/all")
    ResponseEntity<List<Poubelle>> getAllPoubelle();
    @GetMapping("/poubelle/byville/{id}")
    ResponseEntity<List<Poubelle>> getAllPoubelleByVille(@PathVariable Integer id);
    @PostMapping("/poubelle/add")
    ResponseEntity<ServerResponse> addPoubelle(@RequestParam("poubelle") String poubelle);
    @PostMapping("/poubelle/update")
    ResponseEntity<ServerResponse> updatePoubelle(@RequestParam("quartier") String poubelle);
    @GetMapping("/poubelle/delete/{id}")
    ResponseEntity<ServerResponse> deletePoubelle(@PathVariable  Integer id);

    //Passage
    @GetMapping("/passage/all")
    ResponseEntity<List<Passage>> getAllPassages();
    @GetMapping("/passage/all/byquartier/{id}")
    ResponseEntity<List<Passage>> getAllPassagesByQuartier(@PathVariable Integer id);
    @PostMapping("/passage/add")
    ResponseEntity<ServerResponse> addPassage(@RequestParam("passage") String passage);
    @PostMapping("/passage/update")
    ResponseEntity<ServerResponse> updatePassage(@RequestParam("passage") String passage);
    @GetMapping("/passage/delete/{id}")
    ResponseEntity<ServerResponse> deletePassage(@PathVariable  Integer id);

}
