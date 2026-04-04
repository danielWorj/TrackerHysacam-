import { ComponentFixture, TestBed } from '@angular/core/testing';

import { AlerteC } from './alerte';

describe('AlerteC', () => {
  let component: AlerteC;
  let fixture: ComponentFixture<AlerteC>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [AlerteC]
    })
    .compileComponents();

    fixture = TestBed.createComponent(AlerteC);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
