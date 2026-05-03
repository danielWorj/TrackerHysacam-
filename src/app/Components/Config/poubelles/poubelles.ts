import { Component, OnInit, signal } from '@angular/core';
import { FormBuilder, FormControl, FormGroup, Validators } from '@angular/forms';
import { Poubelle } from '../../../Core/Model/Quartier/Poubelle';
import { VilleService } from '../../../Core/Services/Ville/ville-service';
import { Ville } from '../../../Core/Model/Quartier/Ville';
import { Quartier } from '../../../Core/Model/Quartier/Quartier';

@Component({
  selector: 'app-poubelles',
  imports: [],
  templateUrl: './poubelles.html',
  styleUrl: './poubelles.css',
})
export class Poubelles implements OnInit {
  poubelleFb!: FormGroup;
  isSubmitting = false;

  // Signaux du service (lecture seule)


  constructor(
    private fb: FormBuilder,
    private villeService: VilleService,
  ) {
    this.poubelleFb = this.fb.group({
      id: new FormControl(null),
      nom: new FormControl('', [Validators.required, Validators.minLength(2)]),
      latitude: new FormControl('', [Validators.required]),
      longitude: new FormControl('', [Validators.required]),
      quartier: new FormControl('', [Validators.required]),
    });
  }

  ngOnInit(): void {
    this.chargerPoubelles();
  }

  /**
   * Charge toutes les poubelles
   */

  listPoubelles = signal<Poubelle[]>([]);
  chargerPoubelles(): void {
    this.villeService.getAllPoubelle().subscribe({
      next: (data: Poubelle[]) => {
        this.listPoubelles.set(data);
      },
      error: (err) => {
        console.error('Erreur lors du chargement des poubelles :', err);
      }
    });
    
  }

  listVilles = signal<Ville[]>([]);
  getAllVille(): void {
    this.villeService.getAllVille().subscribe({
      next: (data) => {
        this.listVilles.set(data);
      },
      error: (err) => {
        console.error('Erreur lors du chargement des villes :', err);
      }
    });
  }

  listQuartiers = signal<Quartier[]>([]);

  getAllQuartierByVille(id: number): void {
    this.villeService.getAllQuartier().subscribe({ 
      next: (data) => {
        this.listQuartiers.set(data.filter(quartier => quartier.ville.id === id));
      },
      error: (err) => {
        console.error('Erreur lors du chargement des quartiers :', err);
      }
    });
  }

  /**
   * Ajoute ou modifie une poubelle
   */
  sauvegarderPoubelle(): void {
    const formData = new FormData();
    formData.append('Poubelle', JSON.stringify(this.poubelleFb.value));

    if (this.estEnEdition()) {
      this.villeService.updatePoubelle(formData).subscribe({
        next: () => {
          alert('Poubelle mise à jour avec succès !');
          this.reinitialiserFormulaire();
          this.chargerPoubelles();
        },
        error: (err) => {
          console.error('Erreur lors de la mise à jour de la poubelle :', err);
        }
      });
    } else {
      this.villeService.createPoubelle(formData).subscribe({
        next: () => {
          alert('Poubelle créée avec succès !');
          this.reinitialiserFormulaire();
          this.chargerPoubelles();
        },
        error: (err) => {
          console.error('Erreur lors de la création de la poubelle :', err);
        }
      });
    }
  }

  /**
   * Sélectionne une poubelle et l'affiche dans le formulaire
   */
  poubelleSelected = signal<Poubelle | null>(null);
  selectionPoubelle(poubelle: Poubelle): void {
    this.poubelleSelected.set(poubelle);
    this.poubelleFb.patchValue(poubelle);
  }
  editerPoubelle(poubelle: Poubelle): void {
    this.poubelleSelected.set(poubelle);
    this.poubelleFb.patchValue(poubelle);
  }

  /**
   * Supprime une poubelle
   */
  supprimerPoubelle(id: number): void {
    if (confirm('Êtes-vous sûr de vouloir supprimer cette poubelle ?')) {
      this.villeService.deletePoubelle(id);
    }
  }

  /**
   * Réinitialise le formulaire
   */
  reinitialiserFormulaire(): void {
    this.poubelleFb.reset();
  }

  /**
   * Vérifie si le formulaire est en mode édition
   */
  estEnEdition(): boolean {
    return this.poubelleFb.get('id')?.value !== null && this.poubelleFb.get('id')?.value !== undefined;
  }
}
