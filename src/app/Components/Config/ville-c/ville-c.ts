import { Component, signal } from '@angular/core';
import { FormBuilder, FormControl, FormGroup, Validators } from '@angular/forms';
import { VilleService } from '../../../Core/Services/Ville/ville-service';
import { Ville } from '../../../Core/Model/Quartier/Ville';

@Component({
  selector: 'app-ville-c',
  imports: [],
  templateUrl: './ville-c.html',
  styleUrl: './ville-c.css',
})
export class VilleC {
   villeFb!: FormGroup;
  isSubmitting = false;

  // Signaux du service (lecture seule)


  constructor(
    private fb: FormBuilder,
    private villeService: VilleService,
  ) {
    this.villeFb = this.fb.group({
      id: new FormControl(null),
      nom: new FormControl('', [Validators.required, Validators.minLength(2)]),
      descrption: new FormControl('', [Validators.required]),
     
    });
  }

  ngOnInit(): void {
    this.chargerVilles();
  }

  /**
   * Charge toutes les Villes
   */

  listVilles = signal<Ville[]>([]);
  chargerVilles(): void {
    this.villeService.getAllVille().subscribe({
      next: (data: Ville[]) => {
        this.listVilles.set(data);
      },
      error: (err) => {
        console.error('Erreur lors du chargement des Villes :', err);
      }
    });
    
  }

  /**
   * Ajoute ou modifie une Ville
   */
  sauvegarderVille(): void {
    const formData = new FormData();
    formData.append('Ville', JSON.stringify(this.villeFb.value));

    if (this.estEnEdition()) {
      this.villeService.updateVille(formData).subscribe({
        next: () => {
          alert('Ville mise à jour avec succès !');
          this.reinitialiserFormulaire();
          this.chargerVilles();
        },
        error: (err) => {
          console.error('Erreur lors de la mise à jour de la Ville :', err);
        }
      });
    } else {
      this.villeService.createVille(formData).subscribe({
        next: () => {
          alert('Ville créée avec succès !');
          this.reinitialiserFormulaire();
          this.chargerVilles();
        },
        error: (err) => {
          console.error('Erreur lors de la création de la Ville :', err);
        }
      });
    }
  }

  /**
   * Sélectionne une Ville et l'affiche dans le formulaire
   */
  VilleSelected = signal<Ville | null>(null);
  selectionVille(Ville: Ville): void {
    this.VilleSelected.set(Ville);
    this.villeFb.patchValue(Ville);
  }
  editerVille(Ville: Ville): void {
    this.VilleSelected.set(Ville);
    this.villeFb.patchValue(Ville);
  }

  /**
   * Supprime une Ville
   */
  supprimerVille(id: number): void {
    if (confirm('Êtes-vous sûr de vouloir supprimer cette Ville ?')) {
      this.villeService.deleteVille(id);
    }
  }

  /**
   * Réinitialise le formulaire
   */
  reinitialiserFormulaire(): void {
    this.villeFb.reset();
  }

  /**
   * Vérifie si le formulaire est en mode édition
   */
  estEnEdition(): boolean {
    return this.villeFb.get('id')?.value !== null && this.villeFb.get('id')?.value !== undefined;
  }
}
