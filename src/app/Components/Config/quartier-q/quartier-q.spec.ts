import { ComponentFixture, TestBed } from '@angular/core/testing';

import { QuartierQ } from './quartier-q';

describe('QuartierQ', () => {
  let component: QuartierQ;
  let fixture: ComponentFixture<QuartierQ>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [QuartierQ]
    })
    .compileComponents();

    fixture = TestBed.createComponent(QuartierQ);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
