import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { HysacamTrackerAPI } from '../../Constants/EndPoints';
import { ServerResponse } from '../../Model/Server/ServerResponse';
import { Observable } from 'rxjs/internal/Observable';
import { Alerte } from '../../Model/Hysacam/Alerte';
import { Info } from '../../Model/Hysacam/Info';

@Injectable({
  providedIn: 'root',
})
export class HysacamService {
  constructor(private http:HttpClient){}

  //Alerte
  getAllAlerte():Observable<Alerte[]>{
    return this.http.get<Alerte[]>(HysacamTrackerAPI.Hysacam.Alerte.all);
  }

  getAllAlerteById(id:number):Observable<Alerte[]>{
    return this.http.get<Alerte[]>(HysacamTrackerAPI.Hysacam.Alerte.byId+id);
  }

  createAlerte(request:any):Observable<ServerResponse>{
    return this.http.post<ServerResponse>(HysacamTrackerAPI.Hysacam.Alerte.add,request);
  }

  deleteAlerte(id:number):Observable<ServerResponse>{
    return this.http.get<ServerResponse>(HysacamTrackerAPI.Hysacam.Alerte.delete+id);
  }

  

  //INFO
  getAllInfo():Observable<Info[]>{
    return this.http.get<Info[]>(HysacamTrackerAPI.Hysacam.Info.all);
  }

  // getAllInfoById(id:number):Observable<Info[]>{
  //   return this.http.get<Info[]>(HysacamTrackerAPI.Hysacam.Info+id);
  // }

  createInfo(request:any):Observable<ServerResponse>{
    return this.http.post<ServerResponse>(HysacamTrackerAPI.Hysacam.Info.add,request);
  }
}
