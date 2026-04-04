// score-filter.pipe.ts
import { Pipe, PipeTransform } from '@angular/core';
import { Alerte } from '../../Core/Model/Hysacam/Alerte';

@Pipe({ name: 'scoreFilter', standalone: true })
export class ScoreFilterPipe implements PipeTransform {
  transform(alertes: Alerte[], min: number, max: number): number {
    return alertes.filter(a => a.scoreGravite >= min && a.scoreGravite < max).length;
  }
}