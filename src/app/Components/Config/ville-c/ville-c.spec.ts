import { ComponentFixture, TestBed } from '@angular/core/testing';

import { VilleC } from './ville-c';

describe('VilleC', () => {
  let component: VilleC;
  let fixture: ComponentFixture<VilleC>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [VilleC]
    })
    .compileComponents();

    fixture = TestBed.createComponent(VilleC);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
