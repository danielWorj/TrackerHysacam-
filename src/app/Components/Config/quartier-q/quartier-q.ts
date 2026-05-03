import { Component, signal } from '@angular/core';
import { FormBuilder, FormControl, FormGroup, Validators } from '@angular/forms';
import { VilleService } from '../../../Core/Services/Ville/ville-service';
import { Quartier } from '../../../Core/Model/Quartier/Quartier';
import { Ville } from '../../../Core/Model/Quartier/Ville';

@Component({
  selector: 'app-quartier-q',
  imports: [],
  templateUrl: './quartier-q.html',
  styleUrl: './quartier-q.css',
})
export class QuartierQ {
  quartierFb!: FormGroup;
  isSubmitting = false;

  // Signaux du service (lecture seule)


  constructor(
    private fb: FormBuilder,
    private villeService: VilleService,
  ) {
    this.quartierFb = this.fb.group({
      id: new FormControl(null),
      nom: new FormControl('', [Validators.required, Validators.minLength(2)]),
      ville: new FormControl('', [Validators.required]),
      
    });
  }

  ngOnInit(): void {
    this.chargerQuartiers();
  }

  /**
   * Charge toutes les Quartiers
   */

  listQuartiers = signal<Quartier[]>([]);
  chargerQuartiers(): void {
    this.villeService.getAllQuartier().subscribe({
      next: (data: Quartier[]) => {
        this.listQuartiers.set(data);
      },
      error: (err) => {
        console.error('Erreur lors du chargement des Quartiers :', err);
      }
    });
    
  }

  //Ville pour le select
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

  /**
   * Ajoute ou modifie une Quartier
   */
  sauvegarderQuartier(): void {
    const formData = new FormData();
    formData.append('Quartier', JSON.stringify(this.quartierFb.value));

    if (this.estEnEdition()) {
      this.villeService.updateQuartier(formData).subscribe({
        next: () => {
          alert('Quartier mise à jour avec succès !');
          this.reinitialiserFormulaire();
          this.chargerQuartiers();
        },
        error: (err) => {
          console.error('Erreur lors de la mise à jour de la Quartier :', err);
        }
      });
    } else {
      this.villeService.createQuartier(formData).subscribe({
        next: () => {
          alert('Quartier créée avec succès !');
          this.reinitialiserFormulaire();
          this.chargerQuartiers();
        },
        error: (err) => {
          console.error('Erreur lors de la création de la Quartier :', err);
        }
      });
    }
  }

  /**
   * Sélectionne une Quartier et l'affiche dans le formulaire
   */
  QuartierSelected = signal<Quartier | null>(null);
  selectionQuartier(Quartier: Quartier): void {
    this.QuartierSelected.set(Quartier);
    this.quartierFb.patchValue(Quartier);
  }
  editerQuartier(Quartier: Quartier): void {
    this.QuartierSelected.set(Quartier);
    this.quartierFb.patchValue(Quartier);
  }

  /**
   * Supprime une Quartier
   */
  supprimerQuartier(id: number): void {
    if (confirm('Êtes-vous sûr de vouloir supprimer cette Quartier ?')) {
      this.villeService.deleteQuartier(id);
    }
  }

  /**
   * Réinitialise le formulaire
   */
  reinitialiserFormulaire(): void {
    this.quartierFb.reset();
  }

  /**
   * Vérifie si le formulaire est en mode édition
   */
  estEnEdition(): boolean {
    return this.quartierFb.get('id')?.value !== null && this.quartierFb.get('id')?.value !== undefined;
  }

}
