import { ComponentFixture, TestBed } from '@angular/core/testing';

import { IndicateurKPI } from './indicateur-kpi';

describe('IndicateurKPI', () => {
  let component: IndicateurKPI;
  let fixture: ComponentFixture<IndicateurKPI>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [IndicateurKPI]
    })
    .compileComponents();

    fixture = TestBed.createComponent(IndicateurKPI);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
