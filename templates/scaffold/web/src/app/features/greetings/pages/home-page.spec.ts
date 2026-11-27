import { TestBed } from '@angular/core/testing';
import { provideHttpClient } from '@angular/common/http';
import { provideHttpClientTesting, HttpTestingController } from '@angular/common/http/testing';
import { describe, it, expect, beforeEach } from 'vitest';
import { HomePage } from './home-page';

describe('HomePage', () => {
  let http: HttpTestingController;

  beforeEach(() => {
    TestBed.configureTestingModule({
      imports: [HomePage],
      providers: [provideHttpClient(), provideHttpClientTesting()],
    });
    http = TestBed.inject(HttpTestingController);
  });

  it('shows healthy status and lists greetings from the API', () => {
    const fixture = TestBed.createComponent(HomePage);
    fixture.detectChanges();

    http.expectOne('/api/health').flush('Healthy');
    http.expectOne('/api/greetings').flush([
      { id: 1, message: 'Hello from SQL Server' },
      { id: 2, message: 'Hello from Traefik' },
    ]);
    fixture.detectChanges();

    const text: string = fixture.nativeElement.textContent;
    expect(text).toContain('healthy');
    expect(text).toContain('Hello from SQL Server');
    expect(text).toContain('Hello from Traefik');
  });

  it('shows an error when greetings cannot be loaded', () => {
    const fixture = TestBed.createComponent(HomePage);
    fixture.detectChanges();

    http.expectOne('/api/health').flush('Healthy');
    http.expectOne('/api/greetings').flush('boom', { status: 500, statusText: 'Server Error' });
    fixture.detectChanges();

    expect(fixture.nativeElement.textContent).toContain('Could not load greetings.');
  });
});
