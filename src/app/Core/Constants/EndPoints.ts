const api = "http://localhost:8080/api/hysacam"; 

//ville
const villeapi = `${api}/ville`; 
const quartierapi = `${api}/quartier`; 
const poubelleapi = `${api}/poubelle/`; 
const passageapi = `${api}/passage`; 
//hysacam 
const hysacamapi = `${api}/hysacam`; 
const alerteapi = `${hysacamapi}/alerte`; 
const infoapi = `${hysacamapi}/info`; 

export const HysacamTrackerAPI = {
    Ville :{
        all : `${villeapi}/all`, 
        create : `${villeapi}/add`, 
        update : `${villeapi}/update`, 
        delete : `${villeapi}/delete/`, 

            Quartier :{
            all : `${quartierapi}/all`, 
            byville : `${quartierapi}/byville/`, 
            create : `${quartierapi}/add`, 
            update : `${quartierapi}/update`, 
            delete : `${quartierapi}/delete/`, 
            }, 
            Poubelle :{
                all : `${poubelleapi}/all`, 
                byville : `${poubelleapi}/byville/`, 
                byquartier : `${poubelleapi}/byquartier/`, 
                create : `${poubelleapi}/add`, 
                update : `${poubelleapi}/update`, 
                delete : `${poubelleapi}/delete/`, 
            },
            Passage :{
                all : `${passageapi}/all`, 
                byquartier : `${passageapi}/byquartier/`, 
                create : `${passageapi}/add`, 
                update : `${passageapi}/update`, 
                delete : `${passageapi}/delete/`, 
            } 
    },
    Hysacam : {
        Alerte:{
            all : `${alerteapi}/all/bypriorite`,
            byId : `${alerteapi}/byId`,
            add : `${alerteapi}/create`,
            delete : `${alerteapi}/delete/`,
        }, 
        Info:{
            all : `${infoapi}/all`,
            add : `${infoapi}/add`,
        }, 
        Type:{
            all : `${infoapi}/all`,
            add : `${infoapi}/add`,
        }
    }
    
}