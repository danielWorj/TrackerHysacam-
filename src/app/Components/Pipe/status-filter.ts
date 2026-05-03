// status-filter.pipe.ts
import { Pipe, PipeTransform } from '@angular/core';
import { Alerte } from '../../Core/Model/Hysacam/Alerte';

@Pipe({ name: 'statusFilter', standalone: true })
export class StatusFilterPipe implements PipeTransform {
  transform(alertes: Alerte[], status: string): number {
    return alertes.filter(a => a.status === status).length;
  }
}