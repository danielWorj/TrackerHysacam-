import { Quartier } from "./Quartier";

export interface Poubelle{
    id:number; 
    nom :string;
    latitude :string; 
    longitude :string; 
    quartier : Quartier; 
}