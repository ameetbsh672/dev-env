import { TestBed } from '@angular/core/testing';
import { provideHttpClient } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { describe, expect, it } from 'vitest';
import { HomePage } from './home-page';

describe('HomePage', () => {
  function render() {
    TestBed.configureTestingModule({
      imports: [HomePage],
      providers: [provideHttpClient(), provideHttpClientTesting()],
    });
    const fixture = TestBed.createComponent(HomePage);
    return { fixture, request: TestBed.inject(HttpTestingController).expectOne('/api/greetings') };
  }

  it('lists greetings from the API', () => {
    const { fixture, request } = render();
    request.flush([{ id: 1, message: 'Hello from SQL Server' }]);
    fixture.detectChanges();

    expect(fixture.nativeElement.textContent).toContain('Hello from SQL Server');
  });

  it('shows an error when greetings cannot be loaded', () => {
    const { fixture, request } = render();
    request.flush('boom', { status: 500, statusText: 'Server Error' });
    fixture.detectChanges();

    expect(fixture.nativeElement.textContent).toContain('Could not load greetings.');
  });
});
