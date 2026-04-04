import { Poubelle } from "../Quartier/Poubelle";

export interface Alerte{
    id:number;
    url :string ; 
    status :string; 
    scoreGravite :number; 
    poubelle :Poubelle; 
}