import { TestBed } from '@angular/core/testing';

import { HysacamService } from './hysacam-service';

describe('HysacamService', () => {
  let service: HysacamService;

  beforeEach(() => {
    TestBed.configureTestingModule({});
    service = TestBed.inject(HysacamService);
  });

  it('should be created', () => {
    expect(service).toBeTruthy();
  });
});
