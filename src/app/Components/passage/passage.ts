import { Component, NgModule, signal } from '@angular/core';
import { FormBuilder, FormControl, FormGroup, ReactiveFormsModule } from '@angular/forms';
import { ServerResponse } from '../../Core/Model/Server/ServerResponse';
import { VilleService } from '../../Core/Services/Ville/ville-service';
import { Passage } from '../../Core/Model/Hysacam/Passage';
import { DatePipe } from '@angular/common';

@Component({
  selector: 'app-passage',
  imports: [ReactiveFormsModule, DatePipe ],
  templateUrl: './passage.html',
  styleUrl: './passage.css',
})
export class PassageC {
  passageFb !: FormGroup; 
showCreateModal: any;
  constructor(private fb: FormBuilder, private villeService : VilleService){
    this.passageFb = this.fb.group({
      id : new FormControl(),
      datePassage : new FormControl(),
      status : new FormControl(),
      quartier : new FormControl(),
      periode : new FormControl(),
    });

    this.loadPage();
  }


  
  loadPage(){
    this.getAllPassage(); 

  }

  listPassage = signal<Passage[]>([]);
  listPassageSave = signal<Passage[]>([]);

  getAllPassage(){
    this.villeService.getAllPassage().subscribe({
      next:(data:Passage[])=>{
        this.listPassage.set(data);
        this.listPassageSave.set(data);
      }, 
      error:(err)=>{
        console.log('All Passage : failed', err)
      }
    }); 
  }

  filterPassageByQuartier(id: number){
    this.listPassage.set(this.listPassageSave().filter(a=>a.quartier.id==id)); 
  }
  PassageSelected = signal<Passage | null>(null); 
  viewPassage(a:Passage){
    this.PassageSelected.set(a)
  }

  createPassage(){
    const formData = new FormData(); 

    formData.append("Passage", JSON.stringify(this.passageFb.value)); 

    this.villeService.createPassage(formData).subscribe({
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


  deletePassage(id:number){
    this.villeService.deletePassage(id).subscribe({
      next:(data:ServerResponse)=>{
        if (data.status) {
          console.log(data.message); 
        }
      }, 
      error:(err)=>{
        console.log('Suppression Passage : failed',err); 
      }
    })
  }



}
