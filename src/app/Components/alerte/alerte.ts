import { Component, signal } from '@angular/core';
import { FormBuilder, FormControl, FormGroup, ReactiveFormsModule } from '@angular/forms';
import { HysacamService } from '../../Core/Services/Hysacam/hysacam-service';
import { error } from 'console';
import { Alerte } from '../../Core/Model/Hysacam/Alerte';
import { ServerResponse } from '../../Core/Model/Server/ServerResponse';
import { DecimalPipe } from '@angular/common';
import { StatusFilterPipe } from '../Pipe/status-filter';
import { ScoreFilterPipe } from '../Pipe/score-Filter';

@Component({
  selector: 'app-alerte',
  imports: [ ReactiveFormsModule, DecimalPipe],
  templateUrl:'./alerte.html',
  styleUrl: './alerte.css',
})
export class AlerteC {
  alerteForm!:FormGroup; 
  constructor(private fb:FormBuilder, private hysacamService:HysacamService){
    this.alerteForm = this.fb.group({
      id:new FormControl(),
      url:new FormControl(),
      status:new FormControl(),
      scoreGravite:new FormControl(),
      poubelle:new FormControl(),
    }); 

    this.loadPage(); 
  }


  loadPage(){
    this.getAllAlerte(); 

  }

  listAlerte = signal<Alerte[]>([]);
  listAlerteSave = signal<Alerte[]>([]);

  getAllAlerte(){
    this.hysacamService.getAllAlerte().subscribe({
      next:(data:Alerte[])=>{
        this.listAlerte.set(data);
        this.listAlerteSave.set(data);
      }, 
      error:(err)=>{
        console.log('All Alerte : failed', err)
      }
    }); 
  }

  filterAlerteByPoubelle(id:number){
    this.listAlerte.set(this.listAlerteSave().filter(a=>a.poubelle.id==id)); 
  }
  alerteSelected = signal<Alerte | null>(null); 
  viewAlerte(a:Alerte){
    this.alerteSelected.set(a)
  }

  createAlerte(){
    const formData = new FormData(); 

    formData.append("alerte", JSON.stringify(this.alerteForm.value)); 

    this.hysacamService.createAlerte(formData).subscribe({
      next:(data:ServerResponse)=>{
        if (data.status) {
          console.log(data.message); 
        }
      }, 
      error:(err)=>{
        console.log('Erreur de creation ', err); 
      }
    })
  }


  

  showCreateModal = false;
  alerteToDelete: number | null = null;

  deleteAlerte(id:number){
    this.alerteToDelete = id; // ouvre le modal de confirmation
    
  }

 confirmDelete() {
  if (this.alerteToDelete !== null) {
    this.hysacamService.deleteAlerte(this.alerteToDelete).subscribe({
      next: (data: ServerResponse) => {
        if (data.status) {
          console.log(data.message);
          this.getAllAlerte(); // recharge la liste
        }
      },
      error: (err) => {
        console.log('Suppression alerte : failed', err);
      }
    });
    this.alerteToDelete = null;
  }
}

onFilterStatus(id: number) {
  if (!id) {
    this.listAlerte.set(this.listAlerteSave());
  } else {
    this.listAlerte.set(this.listAlerteSave().filter(a => a.status.id === id));
  }
}


}
