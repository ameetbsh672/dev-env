import { ChangeDetectionStrategy, Component } from '@angular/core';

/** Placeholder until the first feature replaces it. */
@Component({
  selector: 'app-home-page',
  template: '<p class="mt-10 text-slate-500">Nothing here yet.</p>',
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class HomePage {}
