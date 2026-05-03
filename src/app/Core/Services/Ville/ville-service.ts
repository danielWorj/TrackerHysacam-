import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { Observable } from 'rxjs';
import { Ville } from '../../Model/Quartier/Ville';
import { HysacamService } from '../Hysacam/hysacam-service';
import { HysacamTrackerAPI } from '../../Constants/EndPoints';
import { ServerResponse } from '../../Model/Server/ServerResponse';
import { Quartier } from '../../Model/Quartier/Quartier';
import { Poubelle } from '../../Model/Quartier/Poubelle';
import { Passage } from '../../Model/Hysacam/Passage';

@Injectable({
  providedIn: 'root',
})
export class VilleService {
  constructor(private http:HttpClient){

  }

  //ville
  getAllVille():Observable<Ville[]>{
    return this.http.get<Ville[]>(HysacamTrackerAPI.Ville.all);
  }

  createVille(request:any):Observable<ServerResponse>{
    return this.http.post<ServerResponse>(HysacamTrackerAPI.Ville.create,request);
  }

  updateVille(request:any):Observable<ServerResponse>{
    return this.http.post<ServerResponse>(HysacamTrackerAPI.Ville.update,request);
  }

  deleteVille(id:number):Observable<ServerResponse>{
    return this.http.get<ServerResponse>(HysacamTrackerAPI.Ville.delete+id);
  }

  //Quartier 
  getAllQuartier():Observable<Quartier[]>{
    return this.http.get<Quartier[]>(HysacamTrackerAPI.Ville.Quartier.all);
  }

  getAllQuartierByVille(id:number):Observable<Quartier[]>{
    return this.http.get<Quartier[]>(HysacamTrackerAPI.Ville.Quartier.byville+id);
  }

  createQuartier(request:any):Observable<ServerResponse>{
    return this.http.post<ServerResponse>(HysacamTrackerAPI.Ville.Quartier.create,request);
  }

  updateQuartier(request:any):Observable<ServerResponse>{
    return this.http.post<ServerResponse>(HysacamTrackerAPI.Ville.Quartier.update,request);
  }

  deleteQuartier(id:number):Observable<ServerResponse>{
    return this.http.get<ServerResponse>(HysacamTrackerAPI.Ville.Quartier.delete+id);
  }

  //Quartier 
  getAllPoubelle():Observable<Poubelle[]>{
    return this.http.get<Poubelle[]>(HysacamTrackerAPI.Ville.Poubelle.all);
  }

  getAllPoubelleByVille(id:number):Observable<Poubelle[]>{
    return this.http.get<Poubelle[]>(HysacamTrackerAPI.Ville.Poubelle.byville+id);
  }

  createPoubelle(request:any):Observable<ServerResponse>{
    return this.http.post<ServerResponse>(HysacamTrackerAPI.Ville.Poubelle.create,request);
  }

  updatePoubelle(request:any):Observable<ServerResponse>{
    return this.http.post<ServerResponse>(HysacamTrackerAPI.Ville.Poubelle.update,request);
  }

  deletePoubelle(id:number):Observable<ServerResponse>{
    return this.http.get<ServerResponse>(HysacamTrackerAPI.Ville.Poubelle.delete+id);
  }

  //Passage

  getAllPassage():Observable<Passage[]>{
    return this.http.get<Passage[]>(HysacamTrackerAPI.Ville.Passage.all);
  }

  getAllPassageByVille(id:number):Observable<Passage[]>{
    return this.http.get<Passage[]>(HysacamTrackerAPI.Ville.Passage.byquartier+id);
  }

  createPassage(request:any):Observable<ServerResponse>{
    return this.http.post<ServerResponse>(HysacamTrackerAPI.Ville.Passage.create,request);
  }

  updatePassage(request:any):Observable<ServerResponse>{
    return this.http.post<ServerResponse>(HysacamTrackerAPI.Ville.Passage.update,request);
  }

  deletePassage(id:number):Observable<ServerResponse>{
    return this.http.get<ServerResponse>(HysacamTrackerAPI.Ville.Passage.delete+id);
  }

}
