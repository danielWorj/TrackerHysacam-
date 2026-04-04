import { ComponentFixture, TestBed } from '@angular/core/testing';

import { AgentsC } from './agents-c';

describe('AgentsC', () => {
  let component: AgentsC;
  let fixture: ComponentFixture<AgentsC>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [AgentsC]
    })
    .compileComponents();

    fixture = TestBed.createComponent(AgentsC);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
