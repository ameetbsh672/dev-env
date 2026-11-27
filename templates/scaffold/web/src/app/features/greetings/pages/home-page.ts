import { ChangeDetectionStrategy, Component, inject } from '@angular/core';
import { toSignal } from '@angular/core/rxjs-interop';
import { catchError, map, of, startWith } from 'rxjs';
import { HealthService } from '../../../core/api/health.service';
import { GreetingService } from '../services/greeting.service';

type HealthState = 'checking' | 'healthy' | 'unavailable';

@Component({
  selector: 'app-home-page',
  templateUrl: './home-page.html',
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class HomePage {
  private readonly greetingService = inject(GreetingService);
  private readonly healthService = inject(HealthService);

  protected readonly health = toSignal<HealthState, HealthState>(
    this.healthService.check().pipe(
      map((): HealthState => 'healthy'),
      catchError(() => of<HealthState>('unavailable')),
      startWith<HealthState>('checking'),
    ),
    { initialValue: 'checking' },
  );

  protected readonly greetings = toSignal(
    this.greetingService.getAll().pipe(catchError(() => of(null))),
    { initialValue: undefined },
  );
}
