import { ChangeDetectionStrategy, Component, inject } from '@angular/core';
import { toSignal } from '@angular/core/rxjs-interop';
import { catchError, of } from 'rxjs';
import { GreetingService } from '../services/greeting.service';

@Component({
  selector: 'app-home-page',
  templateUrl: './home-page.html',
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class HomePage {
  protected readonly greetings = toSignal(
    inject(GreetingService).getAll().pipe(catchError(() => of(null))),
    { initialValue: undefined },
  );
}
