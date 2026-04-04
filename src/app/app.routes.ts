import { Routes } from '@angular/router';

export const routes: Routes = [
   {
        path: '', 
        loadComponent : ()=>import('./Components/KPI/indicateur-kpi/indicateur-kpi').then(c => c.IndicateurKPI)
   },
   {
        path: 'alertes', 
        loadComponent : ()=>import('./Components/alerte/alerte').then(c => c.AlerteC)
   },
   {
        path: 'passages', 
        loadComponent : ()=>import('./Components/passage/passage').then(c => c.PassageC)
   },
   {
        path: 'config', 
        loadComponent : ()=>import('./Components/Config/config/config').then(c => c.Config)
   },
   {
        path: 'rapport', 
        loadComponent : ()=>import('./Components/KPI/rapport/rapport').then(c => c.Rapport)
   },
   {
        path: 'kpi', 
        loadComponent : ()=>import('./Components/KPI/indicateur-kpi/indicateur-kpi').then(c => c.IndicateurKPI)
   },
   {
        path: 'tracking', 
        loadComponent : ()=>import('./Components/tracking/tracking').then(c => c.Tracking)
   }
    
];
