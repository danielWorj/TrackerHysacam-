import { Quartier } from "../Quartier/Quartier";

export interface Passage{
    id:number; 
    datePassage:string ; 
    status :string; 
    periode :string ; 
    quartier:Quartier; 
}