import { ComponentFixture, TestBed } from '@angular/core/testing';

import { Camions } from './camions';

describe('Camions', () => {
  let component: Camions;
  let fixture: ComponentFixture<Camions>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [Camions]
    })
    .compileComponents();

    fixture = TestBed.createComponent(Camions);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
