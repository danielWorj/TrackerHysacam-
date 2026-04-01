package com.example.TrackerHysacam.DTO;

import lombok.Data;

import java.time.LocalDate;

@Data
public class PassageDTO {
    private Integer id ;
    private LocalDate datePassage ;
    private String status ; // en cours , résolue
    private String periode ; // matin , après midi
    private Integer quartier ;
}
