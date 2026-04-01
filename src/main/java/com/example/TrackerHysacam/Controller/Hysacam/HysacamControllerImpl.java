package com.example.TrackerHysacam.Controller.Hysacam;

import com.example.TrackerHysacam.DTO.AlerteDTO;
import com.example.TrackerHysacam.DTO.InfoDTO;
import com.example.TrackerHysacam.Entity.Hysacam.Alerte;
import com.example.TrackerHysacam.Entity.Hysacam.Infos;
import com.example.TrackerHysacam.Entity.Server.ServerResponse;
import com.example.TrackerHysacam.Repository.Hysacam.AlerteRepository;
import com.example.TrackerHysacam.Repository.Hysacam.InfoRepository;
import com.example.TrackerHysacam.Repository.Hysacam.TypeInfoRepository;
import com.example.TrackerHysacam.Repository.Quartier.PoubelleRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.FileSystemResource;
import org.springframework.core.io.Resource;
import org.springframework.data.domain.Sort;
import org.springframework.http.*;
import org.springframework.stereotype.Controller;
import org.springframework.util.LinkedMultiValueMap;
import org.springframework.util.MultiValueMap;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.client.RestTemplate;
import org.springframework.web.multipart.MultipartFile;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.List;
import java.util.UUID;

@Controller

public class HysacamControllerImpl implements HysacamControllerInt {

    private static final Logger log = LoggerFactory.getLogger(HysacamControllerImpl.class);

    @Autowired
    private AlerteRepository alerteRepository;

    @Autowired
    private PoubelleRepository poubelleRepository;
    @Autowired
    private InfoRepository infoRepository;
    @Autowired
    private TypeInfoRepository typeInfoRepository;

    @Autowired
    private RestTemplate restTemplate;

    private final ObjectMapper objectMapper = new ObjectMapper();

    @Value("${hysacam.upload.dir}")
    private String uploadDir;

    @Value("${hysacam.yolo.url}")
    private String yoloServiceUrl;

    @Override
    public ResponseEntity<ServerResponse> creerAlerte(String alertedto, MultipartFile file)
            throws IOException {
        AlerteDTO alerteDTO = objectMapper.readValue(alertedto, AlerteDTO.class);

        System.out.println("DTO : "+alerteDTO.toString());


        Alerte alerte = new Alerte();
        alerte.setPoubelle(poubelleRepository.findById(alerteDTO.getPoubelle()).orElse(null));
        alerte.setStatus("En cours");

        if (file != null && !file.isEmpty()) {
            System.out.println("le fichier est bien present");

            String originalName = file.getOriginalFilename() != null
                    ? file.getOriginalFilename()
                    : "image.jpg";
            String extension = originalName.contains(".")
                    ? originalName.substring(originalName.lastIndexOf('.'))
                    : ".jpg";
            String uniqueName = UUID.randomUUID() + extension;

            Path uploadPath = Paths.get(uploadDir);
            Files.createDirectories(uploadPath);

            Path destination = uploadPath.resolve(uniqueName);
            file.transferTo(destination);

            alerte.setUrl(uniqueName);
            log.info("Image sauvegardée : {}", destination);

            double scoreGravite = callYoloService(destination);
            alerte.setScoreGravite(scoreGravite);
            log.info("Score gravité YOLO : {}", scoreGravite);
        }

        alerteRepository.save(alerte);
        return ResponseEntity.ok(new ServerResponse("Alerte créée avec succès", true));
    }

//    @Override
//    public ResponseEntity<ServerResponse> creerAlertev(String alerteDTO, MultipartFile file) throws IOException {
//            AlerteDTO dto = objectMapper.readValue(alerteDTO, AlerteDTO.class);
//        System.out.println("DTO : "+dto.toString());
//        if (!file.isEmpty()){
//            System.out.println("le fichier est bien present");
//        }
//        //this.creerAlerte(dto, file);
//        return ResponseEntity.ok(new ServerResponse("Objets correctement recu", false));
//    }

    @Override
    public ResponseEntity<Alerte> getAlerteById(Integer id) {
        return ResponseEntity.ok(alerteRepository.findById(id).orElse(null));
    }

    @Override
    public ResponseEntity<List<Alerte>> getAllAlertes() {
        return ResponseEntity.ok(
                alerteRepository.findAll(Sort.by(Sort.Direction.DESC, "id"))
        );
    }

    @Override
    public ResponseEntity<List<Infos>> getAllInfo() {
        return ResponseEntity.ok(this.infoRepository.findAll(Sort.by(Sort.Direction.DESC, "id")));
    }

    @Override
    public ResponseEntity<ServerResponse> createInfo(String infos) {
        InfoDTO infoDTO = this.objectMapper.readValue(infos, InfoDTO.class);

        Infos infosDB = new Infos();

        infosDB.setTypeInfo(this.typeInfoRepository.findById(infoDTO.getId()).orElse(null));
        infosDB.setMessage(infoDTO.getMessage());
        infosDB.setTitre(infoDTO.getTitre());

        this.infoRepository.save(infosDB);
        return ResponseEntity.ok(new ServerResponse("Info cree avec succes", true));
    }

    @GetMapping("/images/{filename:.+}")
    public ResponseEntity<Resource> getImage(@PathVariable String filename) {

        Path imagePath = Paths.get(uploadDir).resolve(filename).normalize();

        if (!imagePath.startsWith(Paths.get(uploadDir).normalize())) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).build();
        }

        if (!Files.exists(imagePath)) {
            log.warn("Image introuvable : {}", imagePath);
            return ResponseEntity.notFound().build();
        }

        Resource resource = new FileSystemResource(imagePath);

        MediaType mediaType;
        try {
            String contentType = Files.probeContentType(imagePath);
            mediaType = contentType != null
                    ? MediaType.parseMediaType(contentType)
                    : MediaType.APPLICATION_OCTET_STREAM;
        } catch (IOException e) {
            mediaType = MediaType.APPLICATION_OCTET_STREAM;
        }

        return ResponseEntity.ok()
                .cacheControl(CacheControl.maxAge(java.time.Duration.ofHours(24)))
                .contentType(mediaType)
                .body(resource);
    }

    private double callYoloService(Path imagePath) {
        try {
            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.MULTIPART_FORM_DATA);

            MultiValueMap<String, Object> body = new LinkedMultiValueMap<>();
            body.add("file", new FileSystemResource(imagePath));

            HttpEntity<MultiValueMap<String, Object>> requestEntity =
                    new HttpEntity<>(body, headers);

            ResponseEntity<String> response = restTemplate.postForEntity(
                    yoloServiceUrl, requestEntity, String.class
            );

            if (response.getStatusCode() == HttpStatus.OK && response.getBody() != null) {
                JsonNode json = objectMapper.readTree(response.getBody());

                if (json.has("score_gravite")) {
                    return json.get("score_gravite").asDouble();
                }

                log.warn("Réponse YOLOv8 sans champ 'score_gravite' : {}", response.getBody());
            }

        } catch (Exception e) {
            log.error("Impossible de contacter le service YOLOv8 ({}): {}", yoloServiceUrl, e.getMessage());
        }

        return -1.0;
    }
}