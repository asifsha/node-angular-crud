import { TestBed } from '@angular/core/testing';
import { HttpClientTestingModule, HttpTestingController } from '@angular/common/http/testing';
import { ApiService } from './api.service';
import { provideHttpClient } from '@angular/common/http';
import { importProvidersFrom } from '@angular/core';

describe('ApiService', () => {
  let service: ApiService;
  let httpMock: HttpTestingController;
  const base = 'http://localhost:4000';

  beforeEach(() => {
    TestBed.configureTestingModule({
      providers: [
        ApiService,
        provideHttpClient(),
        importProvidersFrom(HttpClientTestingModule)
      ]
    });
    service = TestBed.inject(ApiService);
    httpMock = TestBed.inject(HttpTestingController);
  });

  afterEach(() => {
    httpMock.verify();
  });

  it('should fetch list', () => {
    const dummy = [{ id: '1', title: 't1', completed: false }];
    service.list().subscribe(data => {
      expect(data.length).toBe(1);
      expect(data).toEqual(dummy);
    });
    const req = httpMock.expectOne(`${base}/todos`);
    expect(req.request.method).toBe('GET');
    req.flush(dummy);
  });
});
