import { Poubelle } from "../Quartier/Poubelle";
import { StatusAlerte } from "./StatusAlerte";

export interface Alerte{
    id:number;
    url :string ; 
    status :StatusAlerte; 
    score :number; 
    etat :Boolean;
    poubelle : Poubelle; 
}