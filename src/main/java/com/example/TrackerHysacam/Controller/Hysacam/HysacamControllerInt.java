package com.example.TrackerHysacam.Controller.Hysacam;

import com.example.TrackerHysacam.DTO.AlerteDTO;
import com.example.TrackerHysacam.Entity.Hysacam.Alerte;
import com.example.TrackerHysacam.Entity.Hysacam.Infos;
import com.example.TrackerHysacam.Entity.Server.ServerResponse;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.List;

@RequestMapping("/api/tracker/hysacam")
@CrossOrigin("*")
public interface HysacamControllerInt {
    @PostMapping("/alerte/add")
    ResponseEntity<ServerResponse> creerAlerte(@RequestParam("alerteDTO") String alertedto,@RequestParam("file") MultipartFile file) throws IOException;
    @GetMapping("/alerte/byId/{id}")
    ResponseEntity<Alerte> getAlerteById(@PathVariable Integer id);
    @GetMapping("/alerte/all")
    ResponseEntity<List<Alerte>> getAllAlertes();

    //INFO
    @GetMapping("/info/all")
    ResponseEntity<List<Infos>> getAllInfo();
    @PostMapping("/info/add")
    ResponseEntity<ServerResponse> createInfo(@RequestParam("info") String infos);



}
