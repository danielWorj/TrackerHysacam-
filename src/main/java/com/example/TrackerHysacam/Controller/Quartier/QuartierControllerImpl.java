package com.example.TrackerHysacam.Controller.Quartier;

import com.example.TrackerHysacam.DTO.PassageDTO;
import com.example.TrackerHysacam.DTO.PoubelleDTO;
import com.example.TrackerHysacam.DTO.QuartierDTO;
import com.example.TrackerHysacam.Entity.Hysacam.Passage;
import com.example.TrackerHysacam.Entity.Quartier.Poubelle;
import com.example.TrackerHysacam.Entity.Quartier.Quartier;
import com.example.TrackerHysacam.Entity.Quartier.Ville;
import com.example.TrackerHysacam.Entity.Server.ServerResponse;
import com.example.TrackerHysacam.Repository.Hysacam.PassageRepository;
import com.example.TrackerHysacam.Repository.Quartier.PoubelleRepository;
import com.example.TrackerHysacam.Repository.Quartier.QuartierRepository;
import com.example.TrackerHysacam.Repository.Quartier.VilleRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Sort;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import tools.jackson.databind.ObjectMapper;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

@Controller
public class QuartierControllerImpl implements QuartierControllerInt {
    @Autowired
    private QuartierRepository quartierRepository;
    @Autowired
    private PassageRepository passageRepository;
    @Autowired
    private VilleRepository villeRepository;
    @Autowired
    private PoubelleRepository poubelleRepository;
    private final ObjectMapper objectMapper = new ObjectMapper();


    @Override
    public ResponseEntity<List<Ville>> getAllVille() {
        return ResponseEntity.ok(this.villeRepository.findAll(Sort.by(Sort.Direction.DESC,"id")));
    }

    @Override
    public ResponseEntity<ServerResponse> addVille(String ville) {
        Ville villeDB  = this.objectMapper.readValue(ville, Ville.class);
        this.villeRepository.save(villeDB);
        return ResponseEntity.ok(new ServerResponse("Nouvelle ville ajoutee", true));
    }

    @Override
    public ResponseEntity<ServerResponse> updateVille(String ville) {
        Ville villeClient  = this.objectMapper.readValue(ville, Ville.class);
        Ville villeToUpdate = this.villeRepository.findById(villeClient.getId()).orElse(null);

        Ville villeDB = new Ville();
        villeDB.setId(villeToUpdate.getId());
        villeDB.setNom(villeClient.getNom());

        this.villeRepository.save(villeDB);
        return ResponseEntity.ok(new ServerResponse("Ville mis a jour", true));
    }

    @Override
    public ResponseEntity<ServerResponse> deleteVille(Integer id) {
        this.villeRepository.deleteById(id);
        return ResponseEntity.ok(new ServerResponse("Ville supprimée", true));
    }

    @Override
    public ResponseEntity<List<Quartier>> getAllQuartiers() {
        return ResponseEntity.ok(this.quartierRepository.findAll(Sort.by(Sort.Direction.DESC, "id")) );
    }

    @Override
    public ResponseEntity<List<Quartier>> getAllQuartiersByVille(Integer id) {
        return ResponseEntity.ok(this.quartierRepository.findByVille(this.villeRepository.findById(id).orElse(null)));
    }

    @Override
    public ResponseEntity<ServerResponse> addQuartier(String quartier) {
        QuartierDTO quartierDTO = this.objectMapper.readValue(quartier, QuartierDTO.class);
        Quartier quartierDB = new Quartier();

        quartierDB.setNom(quartierDTO.getNom());
        quartierDB.setVille(this.villeRepository.findById(quartierDTO.getVille()).orElse(null));

        this.quartierRepository.save(quartierDB);
        return ResponseEntity.ok(new ServerResponse("Nouveau quartier", true));
    }

    @Override
    public ResponseEntity<ServerResponse> updateQuartier(String quartier) {
        QuartierDTO quartierDTO = this.objectMapper.readValue(quartier, QuartierDTO.class);
        Quartier quartierDB = new Quartier();

        quartierDB.setId(quartierDTO.getId());
        quartierDB.setNom(quartierDTO.getNom());
        quartierDB.setVille(this.villeRepository.findById(quartierDTO.getVille()).orElse(null));

        this.quartierRepository.save(quartierDB);
        return ResponseEntity.ok(new ServerResponse("Nouveau quartier", true));
    }

    @Override
    public ResponseEntity<ServerResponse> deleteQuartier(Integer id) {
        this.quartierRepository.deleteById(id);
        return ResponseEntity.ok(new ServerResponse("Nouveau quartier", true));
    }

    @Override
    public ResponseEntity<List<Poubelle>> getAllPoubelle() {
        return ResponseEntity.ok(this.poubelleRepository.findAll(Sort.by(Sort.Direction.DESC, "id")));
    }

    @Override
    public ResponseEntity<List<Poubelle>> getAllPoubelleByVille(Integer id) {
        return ResponseEntity.ok(this.poubelleRepository.findAllPoubelleByVille(id));
    }

    @Override
    public ResponseEntity<ServerResponse> addPoubelle(String poubelle) {
        PoubelleDTO poubelleDTO = this.objectMapper.readValue(poubelle, PoubelleDTO.class);

        Poubelle poubelleDB = new Poubelle();

        poubelleDB.setQuartier(this.quartierRepository.findById(poubelleDTO.getQuartier()).orElse(null));
        poubelleDB.setLatitude(poubelleDTO.getLatitude());
        poubelleDB.setLongitude(poubelleDTO.getLongitude());

        this.poubelleRepository.save(poubelleDB);

        return ResponseEntity.ok(new ServerResponse("Poubelle creee avec succe", true)) ;
    }

    @Override
    public ResponseEntity<ServerResponse> updatePoubelle(String poubelle) {
        PoubelleDTO poubelleDTO = this.objectMapper.readValue(poubelle, PoubelleDTO.class);

        Poubelle poubelleDB = new Poubelle();

        poubelleDB.setId(poubelleDTO.getId());
        poubelleDB.setQuartier(this.quartierRepository.findById(poubelleDTO.getQuartier()).orElse(null));
        poubelleDB.setLatitude(poubelleDTO.getLatitude());
        poubelleDB.setLongitude(poubelleDTO.getLongitude());

        this.poubelleRepository.save(poubelleDB);

        return ResponseEntity.ok(new ServerResponse("Poubelle Mis a jour avec succe", true)) ;
    }

    @Override
    public ResponseEntity<ServerResponse> deletePoubelle(Integer id) {
        this.poubelleRepository.deleteById(id);
        return ResponseEntity.ok(new ServerResponse("Poubelle Mis a jour avec succe", true)) ;
    }

    @Override
    public ResponseEntity<List<Passage>> getAllPassages() {
        return ResponseEntity.ok(this.passageRepository.findAll(Sort.by(Sort.Direction.DESC, "id")));
    }

    @Override
    public ResponseEntity<List<Passage>> getAllPassagesByQuartier(Integer id) {
        return ResponseEntity.ok(this.passageRepository.findByQuartier(this.quartierRepository.findById(id).orElse(null)));
    }

    @Override
    public ResponseEntity<ServerResponse> addPassage(String passage) {
        PassageDTO passageDTO = this.objectMapper.readValue(passage, PassageDTO.class);

        Passage passageDB = new Passage();

        passageDB.setStatus("EN COURS");
        passageDB.setQuartier(this.quartierRepository.findById(passageDTO.getQuartier()).orElse(null));
        passageDB.setDatePassage(LocalDate.now());
        passageDB.setPeriode(passageDTO.getPeriode());

        this.passageRepository.save(passageDB);
        return ResponseEntity.ok(new ServerResponse("Passage cree avec ses succes", true));
    }

    @Override
    public ResponseEntity<ServerResponse> updatePassage(String passage) {
        return null;
    }

    @Override
    public ResponseEntity<ServerResponse> deletePassage(Integer id) {
        this.passageRepository.deleteById(id);
        return ResponseEntity.ok(new ServerResponse("Passage supprime avec ses succes", true));

    }
}
