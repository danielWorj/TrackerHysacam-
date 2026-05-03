import { Quartier } from "../Quartier/Quartier";
import { StatusPassage } from "./StatusPassage";

export interface Passage{
    id:number; 
    datePassage:string ; 
    status :StatusPassage; 
    periode :string ; 
    quartier:Quartier; 
}