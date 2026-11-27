import { ChangeDetectionStrategy, Component, inject } from '@angular/core';
import { toSignal } from '@angular/core/rxjs-interop';
import { RouterOutlet } from '@angular/router';
import { catchError, map, of } from 'rxjs';
import { HealthService } from './core/api/health.service';

type HealthState = 'checking' | 'healthy' | 'unavailable';

/** App shell: title and API status stay here, features render in the router outlet. */
@Component({
  selector: 'app-root',
  imports: [RouterOutlet],
  templateUrl: './app.html',
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class App {
  protected readonly health = toSignal<HealthState, HealthState>(
    inject(HealthService).check().pipe(
      map((): HealthState => 'healthy'),
      catchError(() => of<HealthState>('unavailable')),
    ),
    { initialValue: 'checking' },
  );
}
