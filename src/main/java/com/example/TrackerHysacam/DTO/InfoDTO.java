package com.example.TrackerHysacam.DTO;

import com.example.TrackerHysacam.Entity.Hysacam.TypeInfo;
import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import jakarta.persistence.FetchType;
import jakarta.persistence.ManyToOne;
import lombok.Data;

@Data
public class InfoDTO {
    private Integer id ;
    private String titre ;
    private String message ;
    private Integer typeInfo;
}
