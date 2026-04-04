import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PassageC } from './passage';

describe('PassageC', () => {
  let component: PassageC;
  let fixture: ComponentFixture<PassageC>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [PassageC]
    })
    .compileComponents();

    fixture = TestBed.createComponent(PassageC);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
