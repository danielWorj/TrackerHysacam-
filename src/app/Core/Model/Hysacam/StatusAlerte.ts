export interface StatusAlerte {
    id:number; 
    nom :string; //1: URGENT si score >0.8 , 2: MOYEN  si score <=0.8 et >0.5, 3: FAIBLE si score <=0.5
}