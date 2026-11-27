import { TestBed } from '@angular/core/testing';
import { provideHttpClient } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { provideRouter } from '@angular/router';
import { describe, expect, it } from 'vitest';
import { App } from './app';

describe('App shell', () => {
  function render() {
    TestBed.configureTestingModule({
      imports: [App],
      providers: [provideRouter([]), provideHttpClient(), provideHttpClientTesting()],
    });
    const fixture = TestBed.createComponent(App);
    return { fixture, request: TestBed.inject(HttpTestingController).expectOne('/api/health') };
  }

  it('shows the API as healthy', () => {
    const { fixture, request } = render();
    request.flush('Healthy');
    fixture.detectChanges();

    expect(fixture.nativeElement.textContent).toContain('healthy');
  });

  it('shows the API as unavailable when the check fails', () => {
    const { fixture, request } = render();
    request.flush('down', { status: 503, statusText: 'Service Unavailable' });
    fixture.detectChanges();

    expect(fixture.nativeElement.textContent).toContain('unavailable');
  });
});
